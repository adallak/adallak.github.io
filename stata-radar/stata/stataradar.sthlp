{smcl}
{* *! version 0.2.7 22dec2026}{...}
{viewerjumpto "Syntax" "stataradar##syntax"}{...}
{viewerjumpto "Description" "stataradar##description"}{...}
{viewerjumpto "Options" "stataradar##options"}{...}
{viewerjumpto "Examples" "stataradar##examples"}{...}
{viewerjumpto "Stored results" "stataradar##results"}{...}
{title:Title}

{pstd}
{bf:stataradar} {hline 2} AI, automation and developer tools for Stata
{p_end}

{marker syntax}{...}
{title:Syntax}

{p 8 12 2}
{cmd:stataradar}
{p_end}

{p 8 12 2}
{cmd:stataradar list} [{cmd:,} {opt category(category)}]
{p_end}

{p 8 12 2}
{cmd:stataradar search} {it:"phrase"} [{cmd:,} {opt category(category)}]
{p_end}

{p 8 12 2}
{cmd:stataradar describe} {it:id}
{p_end}

{p 8 12 2}
{cmd:stataradar open} {it:id} [{cmd:,} {opt noopen}]
{p_end}

{p 8 12 2}
{cmd:stataradar web} [{cmd:,} {opt noopen}]
{p_end}

{p 8 12 2}
{cmd:stataradar new} [{cmd:,} {opt days(#)} {opt category(category)}]
{p_end}

{p 8 12 2}
{cmd:stataradar updated} [{cmd:,} {opt days(#)} {opt category(category)}]
{p_end}

{p 8 12 2}
{cmd:stataradar use} [{cmd:history} | {cmd:releases}]{cmd:,}
{cmd:clear} | {cmd:toframe(}{it:framename}[{cmd:, replace}]{cmd:)}
{p_end}

{p 8 12 2}
{cmd:stataradar status}
{p_end}

{p 8 12 2}
{cmd:stataradar version}
{p_end}

{p 8 12 2}
{cmd:stataradar update query} [{cmd:,} {opt from(location)}]
{p_end}

{p 8 12 2}
{cmd:stataradar update} [{cmd:,} {opt force} {opt from(location)}]
{p_end}

{p 8 12 2}
{cmd:stataradar history} {it:id}
{p_end}

{p 8 12 2}
{cmd:stataradar releases} [{it:id}] [{cmd:,} {opt days(#)} {opt category(category)}]
{p_end}

{p 8 12 2}
{cmd:stataradar changes} [{cmd:,} {opt days(#)} {opt since(date)} {opt event(type)} {opt category(category)}]
{p_end}

{marker description}{...}
{title:Description}

{pstd}
{cmd:stataradar} displays the number of entries in each category of the
local catalog. Click a category to list its entries. Click a project ID
to display details. Stata 16 or later is required.
{p_end}

{pstd}
{cmd:stataradar search} finds a phrase in the name, category, purpose,
tags, owner, or ID. Searches ignore case.
{p_end}

{pstd}
{cmd:stataradar new} lists entries by discovery date.
{cmd:stataradar updated} lists entries by the last known repository push
or revision. This date may reflect a documentation change.
Both commands exclude entries missing the relevant date.
{p_end}

{pstd}
{cmd:stataradar open} opens the project website.
{cmd:stataradar web} opens the local dashboard.
{p_end}

{pstd}
{cmd:stataradar use} loads the catalog by default. Specify {cmd:history}
for dated events or {cmd:releases} for documented software releases.
The available release records are a partial history from GitHub and PyPI.
Use {cmd:id} to link the datasets. Dates in history and releases use
Stata daily date format.
{p_end}

{pstd}
{cmd:stataradar status} reports the package version, catalog date,
local installation date, entry count, and source. Dates use DD-MM-YYYY.
The internal identifier in {cmd:r(registry)} distinguishes same-day updates.
The status command does not contact the server. {cmd:stataradar version} reports the
installed software version.
{p_end}

{pstd}
{cmd:stataradar update query} reads only the remote manifest. It compares
catalog versions without installing anything. {cmd:stataradar update}
installs a newer catalog, dashboard, and available history and releases
under PERSONAL. Files are validated before switching copies. The ado
package and data in memory are unchanged. The legacy {cmd:refresh}
command remains an alias for {cmd:update, force}.
{p_end}

{pstd}
{cmd:stataradar history} lists events in chronological order for a project.
{cmd:stataradar releases} lists all known releases, most recent first.
A missing release record does not imply that no release exists.
{p_end}

{pstd}
{cmd:stataradar changes} lists recorded events by event date, including
discoveries, creation, publication, revision, and release events.
{cmd:stataradar updated} continues to show upstream project activity.
{p_end}

{marker options}{...}
{title:Options}

{phang}
{cmd:toframe(}{it:framename}[{cmd:, replace}]{cmd:)} loads data into a new
frame without changing the current frame. Specify {cmd:replace} inside
the parentheses to overwrite an existing destination, including any
unsaved changes there. The current frame cannot be the destination.
{p_end}

{phang}
{cmd:clear} replaces the data in the current frame. Save your work first.
Specify either {cmd:clear} or {cmd:toframe()}.
{p_end}

{phang}
{opt category(category)} selects a category by its full name, ignoring case.
{p_end}

{phang}
{opt days(#)} specifies the number of days to include, counting today.
The default is {cmd:days(30)} for new, updated, and changes. Releases includes all dates by default.
{p_end}

{phang}
{opt noopen} returns the URL without launching a browser.
{p_end}

{phang}
{opt force} reinstalls an equal catalog version. Older versions
are never installed. This option cannot be combined with {cmd:query}.
{p_end}

{phang}
{opt since(date)} includes events on or after a day-month-year date.
{cmd:since(last)} compares event IDs across the two most recent valid
cached installations, including newly found historical releases.
It requires two cached histories. Do not combine {cmd:since()} and {cmd:days()}.
{p_end}

{phang}
{opt event(type)} selects a recorded type such as discovered, created,
published, revised, released, corrected, archived, restored, renamed,
transferred, pushed, or reclassified.
{p_end}

{phang}
{opt from(location)} specifies a trusted registry directory or URL
containing manifest.txt, radar.dta, and radar.html. The default is
https://adallak.github.io/stata-radar/registry.
Until publication, specify the local catalog directory.
{p_end}

{marker examples}{...}
{title:Examples}

{phang2}{stata stataradar}{p_end}
{phang2}{stata stataradar status}{p_end}
{phang2}{stata stataradar version}{p_end}

{pstd}Check for and install catalog updates from the project root{p_end}
{phang2}{cmd:stataradar update query, from("registry")}{p_end}
{phang2}{cmd:stataradar update, from("registry")}{p_end}
{phang2}{cmd:stataradar update, from("registry") force}{p_end}
{phang2}{stata stataradar changes, days(30)}{p_end}

{pstd}Explore the catalog{p_end}
{phang2}{stata stataradar list, category(Editors & IDEs)}{p_end}
{phang2}{stata stataradar search "OpenDTA"}{p_end}
{phang2}{stata stataradar history SR031}{p_end}
{phang2}{stata stataradar releases SR012}{p_end}
{phang2}{stata stataradar changes, since(01dec2026) event(discovered)}{p_end}
{phang2}{stata stataradar changes, since(last)}{p_end}
{phang2}{stata stataradar describe SR031}{p_end}
{phang2}{stata stataradar updated, days(14)}{p_end}

{pstd}Load separate frames and inspect the release dates{p_end}
{phang2}{stata stataradar use, toframe(radar)}{p_end}
{phang2}{stata stataradar use history, toframe(events)}{p_end}
{phang2}{stata stataradar use releases, toframe(versions)}{p_end}
{phang2}{stata frame versions: list id release_version release_date}{p_end}

{pstd}Overwrite the events frame{p_end}
{phang2}{cmd:stataradar use history, toframe(events, replace)}{p_end}

{marker results}{...}
{title:Stored results}

{pstd}
{cmd:stataradar} stores the following in {cmd:r()}.
{p_end}

{phang}
{cmd:r(N)} contains the number of matching entries for catalog queries.
{p_end}

{phang}
{cmd:r(url)} contains the project URL after {cmd:describe} or {cmd:open},
or the dashboard URL after {cmd:web}.
{p_end}

{phang}
{cmd:r(version)} contains the installed version after {cmd:version} or
{cmd:status}. {cmd:r(registry)} and {cmd:r(N)} contain the registry
version and entry count after {cmd:status} or a successful installation.
{cmd:update} returns {cmd:r(remote)}, {cmd:r(available)} for a newer version still available, and {cmd:r(installed)} for an installation performed.
{cmd:status} also returns {cmd:r(source)}, {cmd:r(checked)}, and {cmd:r(updated)}.
{p_end}

{phang}
{cmd:toframe()} returns the destination name in {cmd:r(frame)} and the observation count in {cmd:r(N)}.
{p_end}
