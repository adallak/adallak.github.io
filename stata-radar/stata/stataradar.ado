*! version 0.2.7 22dec2026
program define stataradar, rclass
    version 16
    local release "0.2.7"
    gettoken cmd 0 : 0, parse(" ,")
    if "`cmd'"=="version" {
        syntax
        di as txt "Installed version: " as res "`release'"
        return local version "`release'"
        exit
    }
    local personal "`c(sysdir_personal)'"
    if substr("`personal'",1,2)=="~/" {
        local home : environment HOME
        local personal = "`home'" + substr("`personal'",2,.)
    }
    mata: st_local("cache",pathjoin(st_local("personal"),"stataradar"))
    local seq 0
    local slot 0
    local checked "Never"
    local revision "2026.12.22.3"
    local origin "Bundled"
    foreach i in 1 2 {
        if !fileexists("`cache'/`i'.ready") continue
        capture quietly RadarSlot "`cache'/`i'"
        if _rc continue
        local valid`i' = r(seq)
        if r(seq)>`seq' {
            local seq = r(seq)
            local slot `i'
            local checked "`r(checked)'"
            local revision "`r(revision)'"
            local origin "Local cache"
        }
    }
    if inlist("`cmd'","update","refresh") {
        syntax [name(name=action)] [, FROM(string) FORCE]
        if !inlist("`action'","","query") error 198
        if "`cmd'"=="refresh" local force force
        if "`action'"=="query" & "`force'"!="" error 198
        if `"`from'"'=="" local from "https://adallak.github.io/stata-radar/registry"
        RadarManifest "`from'" "`revision'"
        local manifest "`r(manifest)'"
        local remote "`r(remote)'"
        local cmp = r(cmp)
        if "`action'"=="query" | `cmp'<0 | (`cmp'==0 & "`force'"=="") {
            RadarDate "`revision'"
            di as txt "Installed catalog: " as res "`r(label)'"
            RadarDate "`remote'"
            di as txt "Available catalog: " as res "`r(label)'"
            if `cmp'>0 {
                if substr("`remote'",1,10)==substr("`revision'",1,10) di as txt "A same-day catalog update is available."
                else di as txt "A catalog update is available."
            }
            if `cmp'==0 di as txt "Catalog is up to date."
            if `cmp'<0 di as txt "Local catalog is newer. No changes made."
            return local registry "`revision'"
            return local remote "`remote'"
            return scalar available = `cmp'>0
            return scalar installed = 0
            exit
        }
        capture mkdir "`personal'"
        capture mkdir "`cache'"
        tempname work
        frame create `work'
        local next = cond(`slot'==1,2,1)
        capture noisily frame `work': RadarFetch "`from'" "`cache'/`next'" `seq' "`manifest'"
        if _rc {
            local rc = _rc
            di as err "update failed; previous catalog retained"
            exit `rc'
        }
        local count = r(N)
        if `slot' & fileexists("`cache'/`slot'.history.dta") & fileexists("`cache'/`next'.history.dta") {
            tempname prior
            frame create `prior'
            frame `prior': quietly use event_id using "`cache'/`slot'.history.dta", clear
            frame `work' {
                quietly use "`cache'/`next'.history.dta", clear
                tempvar match
                quietly frlink 1:1 event_id, frame(`prior') generate(`match')
                quietly count if missing(`match')
                local added = r(N)
            }
            di as txt "New events:        " as res "`added'"
            if `added' di as txt "    {stata stataradar changes, since(last)}"
            return scalar events = `added'
        }
        return scalar installed = 1
        return scalar available = 0
        return scalar N = `count'
        return local registry "`remote'"
        return local remote "`remote'"
        exit
    }
    if `slot' {
        local data "`cache'/`slot'.dta"
        local page "`cache'/`slot'.html"
    }
    else {
        quietly findfile stataradar_data.dta
        local data `"`r(fn)'"'
        quietly findfile stataradar.html
        local page `"`r(fn)'"'
    }
    if "`cmd'"=="use" {
        syntax [name(name=kind)] [, CLEAR TOFrame(string)]
        if !inlist("`kind'","","history","releases") {
            di as err "expected history or releases"
            exit 198
        }
        if ("`clear'"=="")==("`toframe'"=="") {
            di as err "specify either clear or toframe()"
            exit 198
        }
        if "`kind'"!="" {
            if `slot' & fileexists("`cache'/`slot'.`kind'.dta") {
                local data "`cache'/`slot'.`kind'.dta"
            }
            else {
                if `slot' di as txt "note: using bundled `kind' data"
                quietly findfile stataradar_`kind'.dta
                local data `"`r(fn)'"'
            }
        }
        if "`clear'"!="" {
            use "`data'", clear
            if "`kind'"!="" format *_date %tdDD-NN-CCYY
            exit
        }
        local 0 "`toframe'"
        syntax name(name=dest) [, REPLACE]
        if "`dest'"=="`c(frame)'" {
            di as err "cannot replace the current frame"
            exit 198
        }
        tempname staged
        frame create `staged'
        frame `staged': quietly use "`data'", clear
        if "`kind'"!="" frame `staged': format *_date %tdDD-NN-CCYY
        frame `staged': quietly count
        local n = r(N)
        frame copy `staged' `dest', `replace'
        return scalar N = `n'
        return local frame "`dest'"
        exit
    }
    if "`cmd'"=="web" {
        syntax [, NOOPEN]
        mata: st_local("url",pathresolve(pwd(),st_local("page")))
        local url = subinstr("`url'",char(92),"/",.)
        if substr("`url'",1,1)!="/" local url "/`url'"
        local url = "file://" + subinstr("`url'"," ","%20",.)
        if "`noopen'"=="" view browse `url'
        return local url "`url'"
        exit
    }
    tempname catalog
    frame create `catalog'
    frame `catalog': quietly use "`data'", clear
    if inlist("`cmd'","changes","history","releases") {
        if "`cmd'"=="history" {
            syntax name(name=key id="project ID")
        }
        else if "`cmd'"=="releases" {
            syntax [name(name=key)] [, DAYS(integer -1) CATegory(string)]
            if `days'==0 | `days'<-1 error 198
        }
        else {
            syntax [, DAYS(integer -1) SINCE(string) CATegory(string) EVENT(name)]
            if "`since'"!="" & `days'!=-1 error 198
            if "`since'"=="" & `days'==-1 local days 30
            if `days'==0 | `days'<-1 error 198
        }
        if "`key'"!="" {
            frame `catalog': quietly count if id==upper("`key'")
            if !r(N) {
                di as err "project `key' not found"
                exit 111
            }
        }
        local kind = cond("`cmd'"=="releases","releases","history")
        if `slot' & fileexists("`cache'/`slot'.`kind'.dta") {
            local path "`cache'/`slot'.`kind'.dta"
        }
        else {
            if `slot' di as txt "note: using bundled `kind' data"
            quietly findfile stataradar_`kind'.dta
            local path "`r(fn)'"
        }
        if lower("`since'")=="last" {
            local other = 3-`slot'
            if !`slot' | "`valid`other''"=="" | !fileexists("`cache'/`other'.history.dta") | !fileexists("`cache'/`slot'.history.dta") {
                di as err "two valid cached histories are required for since(last)"
                exit 498
            }
            tempname previous
            frame create `previous'
            frame `previous': quietly use event_id using "`cache'/`other'.history.dta", clear
        }
        tempname events
        frame create `events'
        frame `events' {
            quietly use "`path'", clear
            tempvar link prior
            quietly frlink m:1 id, frame(`catalog') generate(`link')
            quietly frget name category, from(`link')
            if "`key'"!="" quietly keep if id==upper("`key'")
            if "`category'"!="" quietly keep if ustrlower(category)==ustrlower("`category'")
            if "`event'"!="" quietly keep if event_type==lower("`event'")
            local date = cond("`cmd'"=="releases","release_date","event_date")
            local today = daily(c(current_date),"DMY")
            if "`previous'"!="" {
                quietly frlink 1:1 event_id, frame(`previous') generate(`prior')
                quietly keep if missing(`prior')
            }
            else if "`since'"!="" {
                local start = daily("`since'","DMY")
                if missing(`start') error 198
                quietly keep if inrange(event_date,`start',`today')
            }
            else if "`days'"!="" {
                if `days'>0 quietly keep if inrange(`date',`today'-`days'+1,`today')
            }
            format `date' %tdDD-NN-CCYY
            if !_N di as txt "No matching records."
            else if "`cmd'"=="releases" {
                gsort -release_date id release_version
                quietly generate str24 project = abbrev(name,24)
                rename release_version version
                list release_date id version project, noobs sep(0) abbreviate(14)
            }
            else {
                if "`cmd'"=="history" sort event_date event_id
                else gsort -event_date id event_type
                quietly generate str80 event = event_type
                quietly replace event = "released " + substr(event_id,strlen(id)+11,.) if event_type=="released"
                capture confirm variable field
                if !_rc quietly replace event = event+" ("+field+")" if field!="" & event_type!="released"
                quietly generate str23 project = abbrev(name,23)
                list event_date id event project, noobs sep(0) abbreviate(13)
            }
            return scalar N = _N
        }
        exit
    }
    if "`cmd'"=="status" {
        syntax
        frame `catalog': quietly count
        local n = r(N)
        local col = strlen("Number of entries:") + 2
        local updated = string(daily(substr("`revision'",1,10),"YMD"),"%tdDD-NN-CCYY")
        di _n as txt "Installed version:" _col(`col') as res "`release'"
        RadarDate "`revision'"
        di as txt "Catalog date:" _col(`col') as res "`r(label)'"
        di as txt "Last installed:" _col(`col') as res "`checked'"
        di as txt "Number of entries:" _col(`col') as res "`n'"
        di as txt "Catalog source:" _col(`col') as res "`origin'"
        return scalar N = `n'
        return local version "`release'"
        return local registry "`revision'"
        return local updated "`updated'"
        return local checked "`checked'"
        return local source "`origin'"
        exit
    }
    frame `catalog': RadarQuery `cmd' `0'
    return add
end

program define RadarDate, rclass
    version 16
    args revision
    local date = string(daily(substr("`revision'",1,10),"YMD"),"%tdDD-NN-CCYY")
    return local label "`date'"
end

program define RadarSlot, rclass
    version 16
    args base
    tempname fh
    file open `fh' using "`base'.ready", read text
    file read `fh' line
    file close `fh'
    if !regexm(`"`macval(line)'"',"^[0-9]+ [0-9]+ [0-9.]+ [0-9]+ [0-9]+ [0-9]+( [0-9]+ [0-9]+)?$") error 610
    tokenize "`line'"
    checksum "`base'.dta"
    if r(checksum)!=`5' error 610
    checksum "`base'.html"
    if r(checksum)!=`6' error 610
    if "`7'"!="" {
        checksum "`base'.history.dta"
        if r(checksum)!=`7' error 610
        checksum "`base'.releases.dta"
        if r(checksum)!=`8' error 610
    }
    return scalar seq = `1'
    return local checked = string(`2',"%tdDD-NN-CCYY")
    return local revision "`3'"
end

program define RadarManifest, rclass
    version 16
    args from current
    tempfile meta
    quietly copy "`from'/manifest.txt" "`meta'", replace
    tempname fh
    file open `fh' using "`meta'", read text
    file read `fh' line
    file close `fh'
    if !regexm(`"`macval(line)'"',"^[0-9]+[.][0-9]+[.][0-9]+[.][0-9]+ [1-9][0-9]* [0-9]+ [0-9]+( [0-9]+ [0-9]+)?$") {
        di as err "invalid catalog manifest"
        exit 610
    }
    tokenize "`line'"
    if !regexm("`1'","^[0-9][0-9][0-9][0-9][.][0-9][0-9][.][0-9][0-9][.][0-9]+$") error 610
    local day = daily(substr("`1'",1,10),"YMD")
    if missing(`day') | missing(real(substr("`1'",12,.))) error 610
    local cmp = sign(`day'-daily(substr("`current'",1,10),"YMD"))
    if !`cmp' local cmp = sign(real(substr("`1'",12,.))-real(substr("`current'",12,.)))
    return scalar cmp = `cmp'
    return local remote "`1'"
    return local manifest "`line'"
end

program define RadarFetch, rclass
    version 16
    args from base seq line
    local cframe "`c(frame)'"
    tempfile data page
    tempname fh
    tokenize "`line'"
    quietly copy "`from'/radar.dta" "`data'", replace
    quietly checksum "`data'"
    if r(checksum)!=`3' error 610
    quietly copy "`from'/radar.html" "`page'", replace
    quietly checksum "`page'"
    if r(checksum)!=`4' error 610
    quietly use "`data'", clear
    if _N!=`2' error 610
    foreach v in id name category purpose source tags owner repo_created published last_updated first_seen record_type review_status {
        confirm string variable `v'
        assert !ustrregexm(`v',"[{}]") & !strpos(`v',char(96)) & !strpos(`v',char(36))
    }
    isid id
    isid source
    assert regexm(id,"^SR[0-9]+( [0-9]+ [0-9]+)?$") & trim(name)!=""
    assert regexm(category,"^[A-Za-z0-9 &-]+$")
    assert regexm(source,"^https://[A-Za-z0-9._/?=%#&:+~-]+$")
    assert daily(first_seen,"YMD")<.
    assert last_updated=="" | daily(last_updated,"YMD")<.
    if "`5'"!="" {
        tempfile history releases
        tempname aux
        frame create `aux'
        local i 4
        foreach kind in history releases {
            local ++i
            quietly copy "`from'/`kind'.dta" "``kind''", replace
            quietly checksum "``kind''"
            if r(checksum)!=``i'' error 610
            frame `aux' {
                quietly use "``kind''", clear
                confirm string variable id source
                if "`kind'"=="history" {
                    confirm string variable event_id event_type
                    confirm numeric variable event_date detected_date
                    isid event_id
                }
                else {
                    confirm string variable release_version
                    confirm numeric variable release_date
                    isid id release_version
                }
                tempvar link
                quietly frlink m:1 id, frame(`cframe') generate(`link')
                assert !missing(`link')
            }
        }
    }
    // Commit to the inactive slot only after validation. Write its marker last.
    if fileexists("`base'.ready") erase "`base'.ready"
    quietly copy "`data'" "`base'.dta", replace
    quietly copy "`page'" "`base'.html", replace
    foreach kind in history releases {
        if "`5'"!="" {
            quietly copy "``kind''" "`base'.`kind'.dta", replace
        }
        else if fileexists("`base'.`kind'.dta") erase "`base'.`kind'.dta"
    }
    local today = daily(c(current_date),"DMY")
    local seq = `seq'+1
    file open `fh' using "`base'.ready", write text
    file write `fh' "`seq' `today' `line'" _n
    file close `fh'
    quietly RadarSlot "`base'"
    RadarDate "`1'"
    di as txt "Catalog date:      " as res "`r(label)'"
    di as txt "Number of entries: " as res "`2'"
    return scalar N = `2'
    return local registry "`1'"
    return local remote "`1'"
    return scalar installed = 1
    return scalar available = 0
end

program define RadarQuery, rclass
    version 16
    gettoken cmd 0 : 0, parse(" ,")
    if "`cmd'"=="search" {
        syntax anything(name=query id="search text") [, CATegory(string)]
        local query : list retokenize query
        if substr(`"`query'"',1,1)==char(34) {
            gettoken query rest : query
            if `"`rest'"'!="" error 198
        }
        if trim(`"`query'"')=="" error 198
    }
    else if inlist("`cmd'","open","describe") {
        syntax name(name=key id="project ID") [, NOOPEN]
    }
    else if inlist("`cmd'","new","updated") {
        syntax [, DAYS(integer 30) CATegory(string)]
        if `days'<1 error 198
    }
    else if "`cmd'"=="list" {
        syntax [, CATegory(string)]
    }
    else if "`cmd'"!="" {
        di as err "unknown subcommand; see {help stataradar}"
        exit 198
    }
    if `"`category'"'!="" {
        quietly keep if ustrlower(category)==ustrlower(`"`category'"')
        if !_N {
            di as err "unknown category; type {stata stataradar} for categories"
            exit 198
        }
    }
    if "`cmd'"=="search" {
        quietly keep if ustrpos(ustrlower(name+" "+category+" "+purpose+" "+tags+" "+owner+" "+id),ustrlower(`"`query'"'))
    }
    if inlist("`cmd'","new","updated") {
        local field = cond("`cmd'"=="new","first_seen","last_updated")
        local today = daily(c(current_date),"DMY")
        quietly keep if inrange(daily(`field',"YMD"),`today'-`days'+1,`today')
        gsort -`field' id
    }
    if "`key'"!="" {
        quietly keep if id==upper("`key'")
        if !_N {
            di as err "project `key' not found"
            exit 111
        }
        foreach date in repo_created published last_updated first_seen {
            quietly replace `date' = string(daily(`date',"YMD"),"%tdDD-NN-CCYY") if strlen(`date')==10
        }
        local url = source[1]
        if "`cmd'"=="open" {
            if "`noopen'"=="" view browse `url'
        }
        else {
            di as res id[1] "   " name[1]
            foreach v in category tags purpose owner repo_created published last_updated first_seen record_type review_status {
                if `v'[1]!="" di as txt "`v'" _col(18) as res `v'[1]
            }
            di as txt "{stata stataradar open `key':Open project}  " source[1]
        }
        return local url "`url'"
    }
    else if "`cmd'"=="" {
        di _n as txt "AI, automation and developer tools for Stata" _n
        local rule "{hline 21}{c +}{hline 10}"
        di as txt "{ralign 20:Category} {c |}   Entries" _n "`rule'"
        quietly levelsof category, local(cats)
        foreach cat of local cats {
            quietly count if category=="`cat'"
            di as txt "{ralign 20:{stata stataradar list, category(`cat'):`cat'}} {c |}" ///
                as res %10.0fc r(N)
        }
        di as txt "`rule'" _n "{ralign 20:Total} {c |}" as res %10.0fc _N
        di _n as txt "    {stata stataradar list}     {stata stataradar new}     {stata stataradar changes}"
        di as txt "    {stata stataradar web}      {help stataradar:help stataradar}"
    }
    else if !_N di as txt "No matching entries."
    else {
        local heading = cond("`cmd'"=="new","First seen","Updated")
        di _n as txt "   ID {c |} Project" _col(45) "Category" _col(67) %10s "`heading'"
        di as txt "{hline 6}{c +}{hline 69}"
        if "`field'"=="" local field last_updated
        quietly replace `field' = string(daily(`field',"YMD"),"%tdDD-NN-CCYY") if `field'!=""
        forvalues i=1/`=_N' {
            local key = id[`i']
            di as txt "{stata stataradar describe `key':`key'} {c |} " as res abbrev(name[`i'],35) _col(45) as txt category[`i'] _col(67) `field'[`i']
        }
    }
    return scalar N = _N
end
