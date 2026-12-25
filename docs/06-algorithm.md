# ulook 1.0.12 — 6. Algorithm

Index: [README.md](README.md). State: decided; the checks of
[07-verification.md](07-verification.md) have passed. This document describes what
the script does, not how it is written.

## 6.1 Layout of the script

One Bash file (D31), in fixed sections, one function per job, each name
defined once.

### Coding standard (D64)

| Area | Standard |
|---|---|
| Sections | fixed order (table below); each opens with a one-line heading |
| Functions | one job each, short, defined once; no code outside functions except the tables and the call of the main function |
| Names and values | every path, package name, address and limit stands once, in the tables section; no literal is repeated in the code |
| Messages | every text shown to the user stands in the messages section |
| Safety | strict mode; every variable quoted; every failure either handled or ending the run; cleanup on every exit |
| Efficiency | a value is read once and reused; no needless process is started; no work is done twice; nothing unused remains in the file |
| Syntax | the file passes Bash's syntax check and static analysis without a warning; both are part of the automatic tests (07-verification 7.5) |
| Comments | one line per section and per function, saying what it is for; the header and the section for exceptions carry a short list besides. Inside a function, a comment only where the reason is not obvious from the code. No long comments, no retelling of what the code says, no history |
| Layout | two-space indentation; one statement per line; lines of moderate length |
| Personal data | none: no names of persons, no addresses, no machine or user names, no paths of a real home folder |

### Sections

| Section | Content |
|---|---|
| 1. Header | purpose, licence, usage |
| 2. Tables | the only names held by the script: paths, Ubuntu package names and the patterns that find package names in Ubuntu's dependency lists, known extension names, blocked names, the name under which Ubuntu's package lists mark its desktop (D95), archive addresses, the address of the project's repository, space limits, the names of the files, settings lists, keys, icons and the style rule to read (D72, D73, D75), and the number of the oldest supported Debian release (D69) |
| 3. Messages | every text shown to the user, in one place |
| 4. Helpers | logging, the form of the output (headings, lines of label and status), what was found on this system, errors, cleanup on exit, simulated apt, the consent question |
| 5. Checks | preconditions |
| 6. Release | choice of the Ubuntu release |
| 7. Fetch | private apt, download, verification, unpacking |
| 8. Build | assembling the look's folder in a staging folder |
| 9. Generate | the generated files of 05-structure, 5.7 |
| 10. Exceptions | the code that exists only for an exception to a rule (D80): Debian's logo, the terminal's colours, the terminal's shortcut, the AppArmor rules. The section opens with the list of all exceptions in plain words, each with the functions that carry it; the rule and the decision behind each are in 11-exceptions (D110) |
| 11. Verify | checks on the staging folder |
| 12. Activate | switching the staging folder in, writing the outside paths |
| 13. Commands | install, update, reset, uninstall, help |
| 14. Main | reading the command, calling it, summary, restart |

## 6.2 Preconditions

Checked first. A failed check ends the run before any change. Which
checks apply depends on the command: uninstall must work on any
machine on which the look was once installed, whatever has become of
that machine since. Its one condition besides the first two is a
working package manager, when Debian packages are to be removed:
without it their record would be lost with the look (D98).

| Check | Install, `--update`, `--reset` | `--uninstall` | On failure |
|---|---|---|---|
| Run with administrator rights | yes | yes | start again through `sudo` (D108); stop without it |
| No other run of the script is going (D60) | yes | yes | stop |
| Debian's package manager is not busy and reports no broken state. When another program holds it, the script waits up to a minute for it; a package that is half installed is looked at three times, each time after waiting, before the state counts as broken (D113) | yes | only when the record names packages of Debian (D98) | stop |
| The system is Debian itself, not a system derived from it (D38) | yes | no | stop |
| GNOME Shell is installed and is Debian's own package (D22) | yes | no | stop |
| The Debian release is not older than the oldest supported one (D12, D69). A release without a number (the next release, sid) counts as newer | yes | no | stop, naming the oldest supported release |
| The processor type is the supported one (D33) | yes | no | stop |
| A Wayland session of GNOME exists (D33) | yes | no | stop |
| The login screen is GNOME's display manager (D38) | yes | no | stop |
| Enough free space below `/usr/local` and `/var/cache`; when one file system holds both, enough for both together | yes | no | stop |
| No path the script creates exists already as a foreign one: neither in its manifest nor, for a folder, carrying its marker file (D57) | yes | no: the foreign path is left and named | stop; the path is named, with what the user has to do |
| Network reachable | install: needed. `--update`, `--reset`: go on from the cache (6.9) | no | install: stop, nothing changed |

`--help` checks nothing.

## 6.3 Tools from Debian

Read from Debian's package lists (07-verification, F17).

| Tool | Used for | On a default Debian with GNOME |
|---|---|---|
| `apt-get`, `dpkg-deb` | download and verification; unpacking. apt verifies signatures with the verifier it depends on, which the script neither names nor calls | present |
| `dconf` | compiling the defaults | present |
| `glib-compile-schemas`, `gsettings` | compiling and reading settings lists | present |
| `gresource` | reading Ubuntu's theme resources: the Shell style sheet's variants (D79), the Shell's icons (D96), the terminal's colours (D75) | present, in the package of `gsettings` |
| `gdbus` | reading and writing the installing user's record of the last session, through the accounts service (D62) | present, in the package of `gsettings` |
| `jq` | reading and writing the Shell mode | present |
| `diff`, `cmp` | comparing the newly built look with the installed one (D84) | present, essential |
| `loginctl` | the kind of the calling user's graphical session, for "This system" (D83); a missing answer is shown as no session | present, with the system's service manager |
| `apt-cache`, `dpkg-query` | reading package lists; versions of installed packages | present |
| `flock` | one run at a time (D60) | present, essential |
| `apparmor_parser` | checking and loading the rule files (D86); without it none is written | present with AppArmor |
| `ubuntu-keyring` | signature check | not present: downloaded from Debian and read from the cache, not installed (D48) |
| `distro-info-data` | list of Ubuntu releases (D28) | not present: the same |

No other download tool is used: neither `curl` nor `wget` is present on
both Debian releases. A tool of this table that is missing ends the run
with a message that names it; the script does not install tools.

## 6.4 Install

Each step ends the run on failure. Before the consent of step 4 only
the cache is written; before step 10 nothing outside the cache and
the staging folder has changed.

| # | Step | Detail |
|---|---|---|
| 1 | Preconditions | 6.2. On a first install the disclaimer is shown before them, as a short note and warning (D45) |
| 2 | Keyring and release list | download the two Debian packages of 6.3 from Debian's own sources into the cache and unpack them there; nothing is installed. When they cannot be downloaded, an installed look goes on with the copies of the last run; without a look the script asks to refresh Debian's lists (D48, D58) |
| 3 | Choose the release and plan | 6.6, with the private apt of 6.7; work out which packages will be downloaded, their size, which library packages Debian lacks (for D95 the code of the extension packages that are already in the cache is read), and whether the release's default terminal is installed (D65); simulate their installation and end the run if it would remove, replace or upgrade anything (D58). Up to here only the cache has been written |
| 4 | Consent | what will be downloaded from Ubuntu (release, packages, size) and which packages will be installed from Debian; on a first install, that the Ubuntu session becomes the default session of the installing user (D62); that the machine restarts at the end when the look changes (D91); then the question "Continue? [y/N]" (6.14). On "no" the run ends and nothing has changed |
| 5 | Fetch | download the packages of the table and, for the extensions, the packages reached through Ubuntu's own dependency list. When the code of an extension package just downloaded names a library that was not in the plan (D95), its Debian package is simulated, shown and asked for; on "no" the run ends and nothing has changed |
| 6 | Unpack | each package into its own folder in the cache, files only; install scripts are not extracted |
| 7 | Build | copy into a staging folder only the kinds of files of 05-structure 5.2; of the extension folders only the known names, and of the settings lists of the extension packages only those that a placed extension names. Refuse any compiled program or library file (rule 3.2); scripts inside the extension folders are part of the extensions |
| 8 | Generate | session entry, font configuration, Shell mode, variants of the Shell style sheet (D79), the Shell's own icons (D96), wallpaper lists, default values, settings profile; compile settings lists and defaults (05-structure 5.4 to 5.6) |
| 9 | Verify | 6.8 |
| 10 | Packages from Debian | install the library packages named in step 4 and, where the user said "yes", the terminal (D65), as simulated in step 3; write every newly installed package, dependencies included, to the record in the staging folder and to the disk, before the first is installed (D98). If a later step fails, these packages are removed again as in 6.5.4; any that cannot be removed stay in the record |
| 11 | Activate | rename the staging folder to the look's folder; enter each outside path in the manifest and then write it: the drop-in, the script copy, the AppArmor rule files; the session entry last. The unpacked packages and the package files no longer used are then removed from the cache. On a first install the installing user's record of the last session is then set to the Ubuntu session, and what it held is written to the state file (6.5.6) |
| 12 | Summary | version of the script; release chosen, with the release notice when its support has ended (08-notices 8.3); parts placed; parts left out, each with its reason; Debian packages installed; pointer to the list of what is not delivered; that the look is used by choosing Ubuntu on the login screen and, when the install set it, for which user it is the default session; when nothing changed, that no restart is needed |
| 13 | Restart | when the run changed the system: 6.5.5 |

## 6.5 Commands

What each command does is fixed in 04-decisions 4.2. This section says
how.

| Command | How |
|---|---|
| install, first run | steps 1 to 13 of 6.4 |
| install, repeated | the same as `--update` |
| `--update` | looks for a newer script (6.5.3); then steps 1 to 13 of 6.4, which repair (6.5.1) and update. Step 4 asks only when something is to be downloaded from Ubuntu or installed from Debian |
| `--reset` | does everything `--update` does; shows the settings to be cleared and asks (6.14) in the step that shows what will be done; resets (6.5.2) in the last step; then restarts when something changed (6.5.5) |
| `--uninstall` | asks (6.14); removes (6.5.4); when a look was installed, restarts (6.5.5) |
| `--help` | shows the script's version, the usage, the seven steps of 6.15, what was found on this system and the short disclaimer. Reads only; needs no administrator rights |

What each command shows, and in which order, is fixed in 6.15.

### 6.5.1 Repair (install, `--update`, `--reset`)

The look is never patched in place. It is rebuilt from verified
packages on every run, so a damaged, missing or changed file cannot
survive a run.

| # | Repaired | How |
|---|---|---|
| 1 | Downloaded Ubuntu packages | each is verified against the signed package list; a missing or damaged one is downloaded again |
| 2 | Ubuntu's files | the look's folder is built anew in a staging folder and switched in |
| 3 | Generated files and default values | made anew from Ubuntu's files |
| 4 | Paths outside the look's folder | session entry, drop-in, script copy and AppArmor rule files are written anew |
| 5 | Debian packages the look needs | a missing one is installed again, after the question of 6.14 |

The script does not repair Debian. When apt or dpkg report a broken
state of their own, the script stops and says so (rule 1).

What a run found and put right is named (D84):

| Found | How | Shown as |
|---|---|---|
| A package of the download cache that is gone, does not match Ubuntu's signed list, or has a newer version at Ubuntu | the check of row 1, before the question | missing, damaged, or the two versions; then downloaded and verified |
| A Debian package the look needs and Debian lacks | the plan of 6.4 step 3 | needed, not installed; then installed |
| A path of the manifest outside the look's folder that is gone | read before the question | missing |
| A file of the look that is gone, changed, or not the script's | the newly built look is compared with the installed one, file by file, before it is switched in; the session entry, the drop-in, the AppArmor rule files and the script copy are compared with what will be written | missing or changed, written again; not the script's, removed. When Ubuntu's package versions changed, the files are counted and not named, because the update replaces them |

At most twenty paths are named; the rest are counted. The number of
repaired paths stands in the result.

### 6.5.2 Reset (`--reset`)

After the repair and update, for the user who runs the command:

| # | Step |
|---|---|
| 1 | What came with the look is read from the look's own files: each key that Ubuntu's defaults give a value, and the folder of each settings list the look ships (D89). The session's settings database is read; its values of these keys and below these folders are to be cleared. They are shown with the question (6.14) |
| 2 | Each of them is reset through the settings service, so that it also takes effect in a running session. Each shows Ubuntu's default again: wallpaper, theme, the four extensions and their settings included |
| 3 | When the running service does not answer, because the disk is still busy with the files just written, the change is asked for again, three times in all; then the run ends and says so. The database is not written behind a running service, which would put its own values back. Without a running service the database is written anew without these values, as the user, and put in place of the old one in one move |
| 4 | The list of custom shortcuts is not cleared when it holds shortcuts the user added: they stay, and the look's own is put back when it is missing. The question says so (D94) |

Every other setting of the session stays as it is: the keyboard
layouts, the software centre's records, the choice of light or dark
style. The script names no setting to clear and none to keep. No
file of the user's is touched. Debian's settings are not read or
written (D68).

### 6.5.3 Rules common to the commands

| Case | Behaviour |
|---|---|
| A newer script exists (D40) | checked first, in step 1, at install, `--update` and `--reset`. The script says so, shows the link and asks. On "yes" it downloads the newer script, puts it in place of the installed copy, and the newer script takes the run over from the beginning, with the same command. No look has been touched until then. On "no" it goes on |
| The script started is older than the installed copy | it changes nothing and says that the installed copy is to be used |
| The downloaded script is not complete, or not of the announced version | it is not installed, and the run ends with an error |
| `--update` without an installed look | acts as an install |
| `--reset` without an installed look | ends and says that nothing is installed |
| `--uninstall` without an installed look | with nothing there, ends and says that nothing is installed (D114). Otherwise removes what an interrupted run may have left, a newer script that was installed before any look included, and says so. A look that an interrupted switch left in the `.old` folder is put back first and then removed as an installed one |
| `--reset` started without a calling user (not through `sudo`) | ends and says that the user must start it through `sudo` |
| The look is rebuilt while a user is in the Ubuntu session | when the rebuilt look differs, the run ends with the restart of 6.5.5; when it is the same, nothing in the running session changes |
| More than one command, or an unknown one | usage is shown; nothing is done |

| Exit status | Meaning |
|---|---|
| 0 | done, or nothing to do |
| 1 | ended on an error; nothing half-done is left |
| 2 | wrong usage |
| 3 | consent was not given |
| 129, 130, 143 | ended by a closed terminal, Ctrl-C or a request to stop; Debian packages the run had just installed are removed again, nothing half-done is left |

The log is readable by the administrator only and holds no value of a
user's settings.

### 6.5.4 Uninstall (`--uninstall`)

| # | Removed | How |
|---|---|---|
| 1 | Session entry | first, so that no session is offered while the rest is removed |
| 2 | Every path of the manifest | AppArmor rule files, drop-in, script copy |
| 3 | The look's folder, cache and log | with Ubuntu's wallpapers, themes, fonts and extensions in them |
| 4 | Debian packages the script installed | from the script's record; simulated first. When Debian's package manager is in use or broken, `--uninstall` ends before the question and nothing has changed, so that the record is not lost. A package that was present before the install, or whose removal would remove a package the script did not install, stays and is named; the others go |
| 5 | Settings of the Ubuntu session | for the user who runs the command: the session's settings database is emptied through the settings service, when it runs, and deleted: the service holds the values in memory and would write them back with the next change. Debian's settings were never changed (D61, D68) |
| 6 | Default session of the installing user | when that user's record still names the Ubuntu session, what it held before the install is put back; an empty record starts Debian's session (6.5.6) |

Never touched: the user's files, the user's own installations, the
user's other settings, the records of other users on the login screen
(D62).

### 6.5.5 Restart (D78, D102, D104)

A run that changed the look in use ends with a restart of the machine.
The script says so before the question (D91).

| Run | Counts as a change |
|---|---|
| install, first run | always |
| install, repeated; `--update` | when a Debian package was installed, or the look built in the staging folder, the session entry, the drop-in or an AppArmor rule file differs from the installed one. The script's copy, the download cache and the script's records do not count (D91) |
| `--update` after "no" to the updates | when the repair from the cache changed a file |
| `--reset` | as `--update`, and when a setting was cleared |
| `--uninstall` | when a look was installed; not when only the leftovers of an interrupted run were removed |

| Case | Behaviour |
|---|---|
| Something changed | the script says that the changes take effect after a restart and counts down 60 seconds on the terminal |
| Enter during the countdown | the machine restarts at once |
| Ctrl-C during the countdown | no restart; the script names the command that restarts. It is read as a key, not as a signal, so that it also works when the script was started with that signal ignored; the terminal's own setting is put back afterwards |
| The time is up | the machine restarts |
| Keys typed before the countdown | do not count as the answer |
| No terminal, or the terminal goes away | no restart; the script names the command |
| The restart cannot be started | the script says so and names the command |
| The look did not change, and no earlier change waits | no countdown; the summary says that no restart is needed |
| The look did not change, but the machine has not restarted since an earlier change (D102) | the run says so before the question and at the end, and counts down as above |

The change is noted in an empty file under `/run` right before it is
made, so that a run cut off in the middle leaves the note (D104). That folder is emptied by every start of the
machine, so the note lasts exactly as long as the restart is due.

The exit status is not changed by the restart or its cancelling.

### 6.5.6 Default session (D62)

The login screen keeps, for each user, a record of the session chosen
last and starts that session at the next login. The script reads and
writes it through the accounts service, never as a file.

| Run | The record of the installing user | The records of other users |
|---|---|---|
| install, first run | set to the Ubuntu session, after the session entry is written; what it held is noted in the state file | not touched |
| install, repeated; `--update`; `--reset` | not touched: a session chosen later stays chosen | not touched |
| `--uninstall` | when it still names the Ubuntu session, what it held before the install is put back; otherwise not touched | not touched |

| Case | Behaviour |
|---|---|
| The install is not started through `sudo` by a user | no record is written; the session is chosen on the login screen |
| The record already names a session of the Ubuntu session's name | nothing is written and nothing is noted |
| The accounts service does not answer or refuses | the install goes on and says that the session is chosen on the login screen; `--uninstall` goes on and names the user whose record it could not put back |
| A user is added after the install | has no record, and the login screen starts Debian's session |
| After `--uninstall` a record still names the Ubuntu session (another user's, or one without a note) | it is left; the login screen starts Debian's session (07-verification, finding 76) |
| The accounts service answers late, because the disk is busy after a rebuild | the script waits for the answer up to five minutes (07-verification, finding 84) |
| `--uninstall` is run by another user than the one who installed | the record of the user who installed is put back |

## 6.6 Choosing the release

| # | Step |
|---|---|
| 1 | Read the major version of Debian's GNOME Shell package |
| 2 | Read the list of Ubuntu releases with their release dates (D28). Keep those whose release date is not in the future |
| 3 | From the newest to the oldest: read the GNOME Shell version of that release from its signed package list. The major version of a released series does not change, so it is noted in the cache, and later runs read only the lists of the series that fits |
| 4 | Equal major version: this release is chosen; stop |
| 5 | Lower major version: no release matches; stop. First install: nothing is installed (D11). Existing installation: it stays (D43) |
| 6 | A release whose support has ended is still chosen (it is an official release); the summary says so. Its packages may have moved to Ubuntu's archive for ended releases; both archive addresses stand in the table |

## 6.7 Private apt

apt is run with its own configuration file and its own folders for
sources, keys, lists, state and cache, all below `/var/cache/ulook/`.

| Property | How |
|---|---|
| Reads nothing of the system's apt configuration except a proxy | every configuration folder and file is set to a private path; the proxy settings are copied (D107) |
| Trusts only Ubuntu's archive key | key file from Debian's `ubuntu-keyring` package, read from the cache (D48) |
| Verifies | apt checks the signed list; the script checks every package file against the strongest checksum that list carries (some releases carry only one kind); an unverified file ends the run |
| Uses | `update` and `download` only. Never `install` |
| One processor type | the private apt asks Ubuntu's archive for the 64-bit PC's lists, the only supported type (D33) |
| Leaves the system's apt unchanged | C16 compares its state before and after |

## 6.8 Verification before activation

| Check | On failure |
|---|---|
| Session entry, session definition and drop-in are present and name the same session | stop |
| Shell mode is valid, names an existing stylesheet, names only placed extensions, and names no resource file other than one identical to Ubuntu's (D21; 05-structure 5.5). A mode that names a missing resource keeps the session from starting and, on Debian 13, blocks the login screen until it is restarted (07-verification 7.7, finding 6) | stop |
| Each extension states support for this GNOME Shell major version | that extension is left out and named; if none remains, stop |
| Settings lists compile | stop |
| Defaults compile; every key exists on this Debian | key dropped and named |
| No compiled program or library file in the staging folder: no file begins with the mark of one | stop |
| The session's font configuration is present | stop |
| Every path fitted in a default value exists (D21) | key dropped and named |

## 6.9 Failure and repeat

| Case | Behaviour |
|---|---|
| Any step before activation fails | staging folder removed, except for the record of packages that could not be removed again (D98); an earlier installation stays as it was |
| A staging folder of an interrupted run is found | it carries the script's marker file, so it is the script's own and is removed (D57). The Debian packages it records and no look does are read first and kept (D98): the new look's record takes them over, `--uninstall` removes them |
| Activation is interrupted | the session entry is written last, so no entry points at a half-written folder; the next run completes or removes the rest from the manifest |
| A run is interrupted between the two renames of the switch | the earlier look lies in the `.old` folder and no look's folder exists; the next run puts it back first. The marker file is the last thing removed from a folder, so a half-removed folder is still known as the script's own (07-verification 7.7, fault 16) |
| The script is run again | the same operation as `--update`, including the repair (6.5.1) |
| The script is started while another run of it is still going | the second run ends at once and says why; one run at a time (D60) |
| A needed Debian package cannot be found or downloaded | the script says so and asks whether it may refresh Debian's package lists (for the keyring and the release list only when no copy of an earlier run is there); on "yes" it refreshes them and goes on, on "no" it ends and nothing has changed (D58; 6.14) |
| Installing a needed Debian package would upgrade, replace or remove another | the script ends before any change and says that Debian must be brought up to date first (D58) |
| No network, or Ubuntu's archive cannot be reached | install stops before any change. Update and reset repair from the cache when it is complete and verified, and say that newer packages could not be looked for. Uninstall and help work |

## 6.10 The unknown

| Case | Behaviour |
|---|---|
| Ubuntu's mode names an extension the script does not know | not taken; named in the summary (D42) |
| A package is missing, or its content does not have the expected shape | the part is left out and named; if the session cannot be built without it, nothing is switched in and the earlier installation stays (D42) |
| Verification of 6.8 fails after a change at Ubuntu | the same; the summary says that a newer script is needed |
| Debian's GNOME is newer than any official Ubuntu release | first install: nothing is installed (D11). Existing installation: it stays in place and is reported as out of date (D43) |

## 6.11 What the script never does

| Never | Rule |
|---|---|
| writes to `/usr` outside `/usr/local`, or to `/etc`, except the AppArmor rule files of D86 | 1 |
| edits, replaces or removes a file of Debian's | 1 |
| adds an apt source or registers a package in dpkg | 1 |
| runs a script taken from an Ubuntu package | 1 |
| contacts an address other than Ubuntu's package archive, Debian's own sources and the project's repository (D40, D49) | 2 |
| downloads, replaces or runs a newer version of itself without consent | D40 |
| runs by itself: no hook, no timer | D39 |
| installs snap, Flatpak or anything for a Canonical service | 2 |
| reads or writes Debian's own settings database of a user | D68 |
| changes the Ubuntu session's settings of a user, except in `--reset` and `--uninstall` | D18 |
| repairs, upgrades or changes Debian's own packages | 1, D58 |
| refreshes the system's package lists without consent | D58 |
| removes a Debian package it did not install itself | D59 |
| changes the login screen's record of a user's last session, except that of the installing user in a first install and in `--uninstall` | D62 |
| overwrites a file or folder it did not write | D57 |
| brings a package, feature or service that conflicts with Debian or with another one, runs twice, or uses resources to excess | D63 |
| asks for anything but consent (yes or no), or leaves a process running | 5 |
| installs, replaces or removes anything, or downloads Ubuntu's packages, without consent | 1.9, D45 |

## 6.12 Upgrades of Debian

What the README tells the user (D44). The script does nothing by
itself (D39).

| Case | Recommended |
|---|---|
| Ordinary upgrades within a Debian release | nothing |
| Upgrades that change GNOME's major version (sid, the next release) | `--update` afterwards |
| Upgrade to a new Debian release | `--uninstall` before the upgrade; a new install after it, with the newest script |

## 6.13 Upkeep of the script

Not part of the script; recorded here because the design depends on it
(D41).

| When | What |
|---|---|
| Every new official Ubuntu release | install and all commands on a clean machine of each supported Debian release |
| Every new official Debian release | the same |
| A test fails | the script is changed, its version number raised, the version number in the project's repository updated |
| No test fails | nothing is changed |

## 6.14 Consent

Fixed by D45 to D47, D58 and D65.

| Point | Shown first | Question | On "no" |
|---|---|---|---|
| Install | disclaimer; Ubuntu release in use, with the release notice where its support has ended; packages to download and their size; Debian packages to install; where the look, the download cache and the record of the run are written; on a first install, the user for whom the Ubuntu session becomes the default session (D62) | Continue? | nothing has changed |
| Install and `--update`, when the release's default terminal is not installed and was not declined before (D65, D92) | the terminal's name; that it is Debian's own package; that a "no" is remembered | Install this terminal? | the run goes on without it |
| Install and `--update`, when the code of the extensions just downloaded uses a library that no extension package names and the machine lacks (D95) | the Debian packages to install | Continue? | the run ends; nothing has changed |
| `--update`, newer Ubuntu packages or missing Debian packages | each package with installed and new version; download size; Debian packages to install | Apply these updates? | the installed look stays; the repair from the cache is still done. When the cache lacks one of the installed packages, or the look is of another Ubuntu release than the one chosen now (D112), the look is left as it is, the script says so and the run ends |
| `--update`, newer script | installed and new version; link to the project's repository | Download and install it, and go on with it? | the installed script stays |
| Any command, when a needed Debian package cannot be found (D58) | the package; that the lists are refreshed from Debian's own sources and that nothing is upgraded | Refresh Debian's package lists? | the run ends; nothing has changed |
| `--reset` (D47) | the settings of the Ubuntu session to be cleared, with their present values, or that there are none; that Ubuntu's defaults come back for them; that every other setting, Debian's settings and the user's own files stay as they are (D68, D89) | Clear these settings? | nothing has changed |
| `--uninstall` (D47) | every path to be removed; the Debian packages to be removed and those that stay; that the settings of the Ubuntu session are deleted and Debian's stay as they are (D61, D68); the user whose default session is put back (D62); the restart (D91) | Remove the look? | nothing has changed |

| Rule | Behaviour |
|---|---|
| Default | "no": Enter alone changes nothing |
| No terminal | no question; the answer counts as "no"; the script reports what it would have asked |
| No way round | there is no option that answers in advance; the script always asks (D46) |
| Restart | not a question: the countdown of 6.5.5 restarts when the time is up (D78) |
| Never asked | anything other than consent; the script asks for no data |
| Before a question | the script only reads, into its cache: package lists, the two Debian packages of D48, one version number |
| Disclaimer | the short form of 08-notices 8.2, with the project's address (D110) |

## 6.15 What a run shows

Fixed by D83, D84 and D100. Every command shows the same parts in the same
order; headings are underlined; each piece of work is one line of
label and status. On a terminal the line stands there from the
beginning of the work, with "working..." in place of the status (D100).

| # | Part | Install, first run | Repeated install, `--update` | `--reset` | `--uninstall` |
|---|---|---|---|---|---|
| – | Command and version | yes | yes | yes | yes |
| – | This system | yes | yes | yes | yes |
| – | Note and warning (08-notices 8.2, short form) | yes | – | – | – |
| 1 | Checking the system | each precondition of 6.2; the script's own version; whether a newer script exists | the same | the same | whether a look is installed |
| 2 | Choosing the Ubuntu release | each Ubuntu release that is looked at, with its GNOME Shell; the release and its reason; the release notice where its support has ended | the same | the same | the release of the installed look |
| 3 | State of the installed look | not installed | when and from which release it was installed; download cache; packages from Debian; paths outside the look's folder; extensions placed; each missing, damaged or out-of-date item by name | the same | every path, package and settings database that is there |
| 4 | What will be done | packages to download with version, their size; Debian packages to install; where the look is written; the default session; the question | what is downloaded and installed, or that nothing is; the question when there is something | the same; then the settings to be cleared and the question | what is removed and what stays; the question |
| 5 | Downloading and verifying | each downloaded package with version and size; the packages taken from the cache | the same | the same | nothing to do |
| 6 | Building the look | Ubuntu's packages unpacked, Ubuntu's files, session entry, fonts, Debian's logo, extensions, settings lists, Shell mode and style sheets, wallpaper lists, compiled settings, AppArmor rules (D86), the checks of 6.8 | the same | the same | nothing to do |
| 7 | Applying | packages from Debian; the look switched in; the paths outside it written; AppArmor rules loaded; cache tidied; on a first install the default session | the comparison of 6.5.1 first; then the same | the same; then the settings cleared | each path and package removed or kept |
| – | Result | 6.4 step 12, with the numbers of downloaded, updated and repaired items | the same | the same | that the look was removed |

| Part | Read from |
|---|---|
| Distribution | the system's own release file |
| Kernel, processor type | the running system and Debian's package manager |
| Desktop | the version of Debian's GNOME Shell package |
| Graphical session | the login service, for the calling user |
| Login screen | the file that names the display manager |
| The look | the state file of the installed look |

Nothing of this is written in the script: every value is read at the
run. A piece of work that fails is shown with the status "failed",
followed by the message that says why; the run ends as in 6.9.
`--help` shows the usage, the seven headings, this system and the
short disclaimer, and writes nothing, the record of the run included.

