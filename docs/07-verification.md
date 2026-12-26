# ulook 1.0.13 — 7. Verification

Index: [README.md](README.md).

No assumption is relied on before it is confirmed. A fact is confirmed
either by reading it in a package from the official archives (7.1) or by
a check on a clean installation in a virtual machine (7.2). Nothing is
taken from a machine that is not clean.

## 7.1 Facts read from packages

Read from the package lists and packages of Ubuntu 25.04 and 26.10 and
of Debian 13 and the next Debian release. Checksums of the downloaded
packages were compared with the package lists. Nothing was run.

| F | Fact | Read in |
|---|---|---|
| F1 | GNOME Shell: Debian 13 has 48, the next Debian release 51; Ubuntu 25.04 has 48, 26.10 has 51. Ubuntu's 25.04 and 25.10 are official releases whose support has ended | package lists; Ubuntu's release list |
| F2 | Every Ubuntu package of 03-parts 3.1 is `Architecture: all` | Ubuntu's package lists |
| F3 | The package list of 26.10 gives SHA512 checksums and no SHA256 | Ubuntu's package list |
| F4 | 25.04 ships the four extensions as four packages; 26.10 ships eight extensions in one package | Ubuntu's package lists; the 26.10 package |
| F5 | Ubuntu's Shell mode names a stylesheet, a theme resource, an icon resource and a list of extensions: four in 25.04, eight in 26.10 | `gnome-shell-common` |
| F6 | Debian's Shell loads the mode's theme resource only from its own folder below `/usr/share`, without a fallback and without catching a failure. Same code in both Debian releases | `gnome-shell` of both Debian releases |
| F7 | Debian's Shell looks for the mode's stylesheet first in its loaded resources, then in `gnome-shell/theme/` of every system data folder | the same |
| F8 | Debian's Shell loads session modes from every system data folder and copies only the keys it knows; it does not know the key for an icon resource | the same |
| F9 | Yaru ships its Shell style as a plain stylesheet file under the name the mode asks for. The dark variant is a separate folder | `yaru-theme-gnome-shell` 26.10 |
| F10 | Ubuntu's session entry starts `gnome-session` with the session's name; 25.04 also sets the Shell mode as a variable there. The session drop-in requires the Shell service for that mode | `ubuntu-session` of both releases |
| F11 | Ubuntu's wallpaper lists and wallpaper values name files below `/usr/share/backgrounds` | wallpaper packages; `ubuntu-settings` |
| F12 | Ubuntu's defaults file has sections without a desktop name, sections for the Ubuntu session, for the login screen and for other desktops | `ubuntu-settings` 26.10 |
| F13 | The web search extension opens the default browser. For three fixed browser names it uses the browser's own search; for every other browser, including Debian's, it opens a Google address carrying Ubuntu's client tag. It has no setting | `gnome-shell-ubuntu-extensions` 26.10 |
| F14 | Debian has `ubuntu-keyring`, and packages of Yaru, of Ubuntu's fonts and of the same or related extensions, in versions other than Ubuntu's. Debian has no package of Ubuntu's wallpapers, session or settings | Debian's package lists |
| F15 | `ubuntu-settings` also holds system files (memory limits for services, network set-up) | `ubuntu-settings` 26.10 |
| F16 | Besides the mode file, `ubuntu-session` and `ubuntu-settings` hold nothing else needed for the session | the packages |
| F17 | A default GNOME installation of both Debian releases (everything the GNOME desktop task depends on or recommends, computed from the package lists) has `jq`, `dconf-cli`, `gjs`, `python3`, `gpgv` and GLib's tools. It lacks `ubuntu-keyring` and `distro-info-data`. Neither `curl` nor `wget` is present in both | Debian's package lists |
| F18 | The same installation lacks three library packages that Ubuntu's extensions use: `gir1.2-gnomeautoar-0.1` and `gir1.2-gnomedesktop-3.0` (desktop icons need both) and `gir1.2-dbusmenu-glib-0.4` (quick lists of the dock). All three are in Debian. The extension packages of 26.10 name all three, those of 25.04 only the first two (F31). Every other library the four extensions import is present, apart from the one for snap | Debian's package lists; the extensions' code |
| F19 | Of Ubuntu's pinned applications, a default Debian GNOME has the file manager, the word processor and the help viewer; it has the web browser only under another name; it lacks the mail program and the music player | Debian's package lists; `ubuntu-settings` |
| F20 | The four extensions keep their settings lists in the system's settings folder, not in their own folders. The dock's settings list has the same name as that of Dash to Dock. The dock's default values are in a defaults file of its own | Ubuntu's extension packages of both releases |
| F21 | Each extension states the GNOME Shell versions it supports in its own description file | the same |
| F22 | Debian's `distro-info-data` lists every Ubuntu release with its release date and end-of-support date. The version in the current official Debian release already lists Ubuntu's newest release. The version in the next Debian release also lists Ubuntu's version in development, with a release date in the future | `distro-info-data` of both Debian releases |
| F23 | How the session reaches Ubuntu's Shell mode. Newest release: Ubuntu's session drop-in requires the Shell service for the instance `ubuntu` and a services target; the next Debian release has both, and its Shell service template is the same file as Ubuntu's and starts the Shell with the instance name as its mode. Older release: Ubuntu's drop-in requires the Shell target and the settings services, all present in the current official Debian release, and the mode is set by a variable in Ubuntu's session entry | `ubuntu-session` and `gnome-shell-common` of both Ubuntu releases; `gnome-shell-common`, `gnome-session-common` and `gnome-session` of both Debian releases |
| F24 | Ubuntu's four extensions hold no compiled file. One of them (desktop icons) holds two scripts marked as executable, which it starts itself | `gnome-shell-ubuntu-extensions` 26.10 |
| F25 | What the packages taken depend on, besides each other: Debian's own GNOME programs and libraries (present); for the GTK theme, the package of GNOME's extra themes and, in the older release, two GTK 2 engines; for the icons, an older icon set as a suggestion only; for the extensions, the libraries of F18 and one library for snap (not taken, rule 2) | Ubuntu's package lists of both releases |
| F26 | Terminal colours, newer release. The terminal's source holds a colour palette named after Ubuntu, so Debian's package of the terminal has it too. Ubuntu's package makes that palette the default through a defaults file of its own, inside the terminal's package, and changes some of its colours in the program's source. `ubuntu-settings` sets no terminal colour | packaging files of the terminal in Ubuntu 26.10 and in the next Debian release; `ubuntu-settings` |
| F27 | Terminal colours, older release. `ubuntu-settings` sets only the dark variant of the terminal's window. The background colour comes from Yaru's GTK 3 theme, through style names that an Ubuntu-only change adds to the terminal program. Debian's package of that terminal does not have this change | packaging files of the terminal in Ubuntu 25.04 and in Debian 13; `yaru-theme-gtk` |
| F28 | Accent colours. Yaru's Shell stylesheet holds no accent colour of its own: it asks the Shell for the accent, in both releases. Yaru's shades of the accent colours are written in the source of Ubuntu's patched Shell and `libadwaita`, in no data file. The same patches switch the GTK 3 theme and the icons to Yaru's colour variants, and add a brown accent. `yaru-theme-gtk` and `yaru-theme-icon` hold a variant for each of Yaru's colours; `yaru-theme-gnome-shell` holds only light and dark | Yaru packages of both releases; packaging files of `gnome-shell`, `libadwaita-1` and `gsettings-desktop-schemas` in Ubuntu 26.10 |
| F29 | Variants of the Shell style sheet. Debian's Shell asks for the mode's style sheet under three names: with `-high-contrast` added when high contrast is on, with `-dark` or `-light` added according to the mode's colour scheme and the chosen style, then the plain name. Each is looked for as F7 says, and the choice is made again when the style changes. Same code in the Shell of all three Debian releases. Ubuntu's mode asks for the light scheme. Yaru's theme resource, which Ubuntu's mode names and Debian's Shell cannot load (F6), holds the dark and the high-contrast variant under exactly these names; as plain files the package ships them only in a second folder, under the plain name. The two are identical byte for byte, in both releases | `gnome-shell` of the three Debian releases; `yaru-theme-gnome-shell` and `gnome-shell-common` of 25.04; `yaru-theme-gnome-shell` of 26.10 |
| F30 | GLib lays the files of a folder over the entries of a compiled resource when the variable `G_RESOURCE_OVERLAYS` names the entries' path and the folder. Debian's Shell reads its own icons from a resource of its own, under the same paths and names as Yaru's icon resource, which holds 56 icons in 25.04 and 70 in 26.10 | GLib's documentation; `yaru-theme-gnome-shell` of both releases; seen on the three Debian releases |
| F31 | The library of the dock's quick lists is part of the installation image of Ubuntu 25.04 and 26.10. In 25.04 no package names it in `Depends` or `Recommends` except the library's own family, and `update-manager` only suggests it; it comes through the list of packages that make up Ubuntu's desktop, which the package lists show in the field `Task` | manifests of the two installation images; Ubuntu's package lists |

## 7.2 Checks on clean installations

Run on clean virtual machines of Debian 13, the next release and sid
(7.4); "Passed" means on all three unless the row says otherwise. Each
check names the decision or structure it protects. How each was run
and what was seen is in the project's record of the runs (7.7).

| C | Check | Protects | Result |
|---|---|---|---|
| C1 | The login screen lists a session entry placed in `/usr/local/share/wayland-sessions/` | 5.2 | Passed |
| C2 | A session started from that entry carries the entry's variables in every program, including the Shell and the user's services. Which data folders Debian's own session has by default. Folders that the system's own login scripts add to the list are still in it in the Ubuntu session | 5.4 | Passed. Debian's login scripts put `/usr/share/gnome` in front of the look's folder; it holds nothing of the look (finding 1) |
| C3 | `gnome-session` finds a session definition in the look's folder | 5.3 | Passed |
| C4 | The user's service manager reads the drop-in below `/usr/local/lib/systemd/user`, and the Shell starts in Ubuntu's mode, on the oldest and the newest supported Debian | 5.3, F10 | Passed |
| C5 | With the generated mode the Shell starts, loads Yaru's stylesheet from the look's folder, and logs no errors. How complete the style looks | 5.5, D21 | Passed |
| C6 | With Ubuntu's mode file unchanged the Shell does not start (confirms F6 and the need for D21) | D21 | Passed: the Shell stops on the missing resource |
| C7 | The four extensions load from the look's folder, find their settings lists there, and log no errors. The library packages of F18 are enough | D4, D6 | Passed |
| C8 | With Debian's own packages of the same themes and extensions also installed, the Ubuntu session uses the look's copies and Debian's session is unchanged | D3, D13 | Passed |
| C9 | A settings profile given as an absolute path, with a file database line, is honoured by every program of the session. A missing database breaks nothing | D30 | Passed |
| C10 | Every applied value shows as the default in the Ubuntu session; a value the user has set there still wins; Debian's session shows Debian's defaults and its settings database is identical before and after | D18, D30, D68 | Passed |
| C11 | GTK theme, icons, pointer and sounds are found through the data folders alone. Whether the GTK 3 theme lacks anything without the packages named in F25 | 5.3 | Passed |
| C12 | The session's fonts are found through its own font configuration; Debian's session sees none of them | D76 | Passed |
| C13 | Wallpaper lists with fitted paths show Ubuntu's wallpapers in Settings beside Debian's and GNOME's; the default wallpaper shows on the desktop and the lock screen | D9, D21 | Passed |
| C14 | After logout the session's variables are gone, also when the user's service manager keeps running; Debian's session is unchanged afterwards | D2 | Passed |
| C15 | After a Debian upgrade that changes the GNOME Shell major version, with the look left as it was: Debian's own session starts; the Ubuntu session starts or returns to the login screen without an error screen; `--update` brings it back; `--uninstall` works in the stale state | rule 1.8, D24, D43, D77 | Passed on Debian 13, the one release whose upgrade changes the major version: the Ubuntu session waits for `--update` (D77) |
| C16 | Private apt reads nothing from the system's apt configuration and writes nothing outside the cache; the system's apt reports the same state before and after | D29 | Passed |
| C17 | Every package of 03-parts 3.1 is in the main component; updates of a release are found; where the packages of an ended release are served; the keyring of the oldest supported Debian verifies the newest Ubuntu release | D29, 6.6 | Passed. The archive of ended releases was not exercised: the release for Debian 13 is still served by the main archive (finding 10) |
| C18 | Answered by F22 for today. Still to watch: how long after a new Ubuntu release the current official Debian release lists it | D28 | Open: to watch at the next Ubuntu release |
| C19 | `--uninstall`, also when run from inside the Ubuntu session: nothing of the look remains; the Debian packages the script installed are gone, and those that were there before are not; the login screen offers Debian's session again by itself; Debian's session shows Debian's default settings and look, also for a user who had chosen Ubuntu's wallpaper or theme; a picture of the user's own is still set; no file of the user's has changed | D59, D61 | Passed |
| C20 | Download size, disk use and run time | 6.2 | Measured: download about 250 to 270 MB; look's folder 411 to 437 MB; cache about 700 MB during a run, 260 to 300 MB after it (since version 1.0.4); first install 2 to 8 minutes; `--update` with nothing new about 10 seconds |
| C21 | Whether Ubuntu's keyboard shortcut for the terminal can be had from Ubuntu's files | 03-parts 3.5 | Answered: no file sets it as a default on Debian. Delivered as an exception (D81, C39) |
| C22 | 25.04 ships two session entries; which of them the login screen shows | 5.4 | Answered: the entry whose name is the session's is placed; the login screen shows one "Ubuntu" |
| C23 | Answered by F17: every tool is present by default except the two packages of D48; downloads use apt, so no other download tool is needed. To confirm on a real installation | D31 | Passed |
| C24 | `--reset` run with administrator rights changes the settings of the user who called it, with and without a running session of that user, and of no other user | D14, 6.5.2 | Passed |
| C25 | With a file of the look's folder damaged, a default value changed, a cached package damaged, the session entry deleted and a needed Debian package removed: one run of `--update` restores all of them | D34 | Passed |
| C26 | Without a network and with a complete cache, `--update` rebuilds the look | D34 | Passed |
| C27 | On a Debian older than the oldest supported one, and on another processor type than the 64-bit PC, the script stops before it changes anything and says why | D12, D33, D38 | Passed for the Debian release; the processor type at level 1 only |
| C28 | The keyring and the release list can be downloaded as Debian packages with the system's apt, unpacked in the cache and used from there, without being installed; a newer version in Debian is picked up at the next run | D48 | Passed |
| C29 | The questions: Enter alone means "no"; without a terminal nothing is asked and nothing is changed; no option answers in advance; after "no" the system is unchanged | D45, D46, D47 | Passed |
| C30 | apt's own downloader fetches a single file over an encrypted connection from the project's repository: the version number, and the newer script | D40, D49 | Passed: with an older script installed, the newer one is offered with its version and the repository's link; on "no" the installed script stays and the run goes on; on "yes" the script is downloaded, replaces the installed copy and is identical to the repository's; the downloaded file stays in the cache. Since version 1.0.6 the newer script goes on by itself: tried on the three releases, with an update, a first install and `--reset` |
| C31 | With a foreign file or folder at one of the script's paths, every command ends before any change and names the path; a staging folder left by an interrupted run is cleaned up | D57 | Passed |
| C32 | With package lists that lack a needed package: the script asks, refreshes the lists only on "yes" and then goes on; on "no" nothing has changed. On a system that is not fully upgraded: it upgrades nothing, ends before any change and says what the user has to do. A second run started during a run ends at once; a run killed halfway leaves no lock | D58, D60 | Passed |
| C33 | The common rules of 06-algorithm 6.5.3: each command without an installed look; an older script started beside a newer installed copy; `--reset` without a calling user; the exit status of every outcome; the log holds no user's values | 6.5.3 | Passed |
| C34 | `--uninstall` completes on a machine that has changed since the install: GNOME removed, another login screen, no network, a foreign file at one of the script's paths, a run of install interrupted at every step | 6.2, D57 | Passed |
| C35 | Conflicts, duplicates and resources (D63). In the Ubuntu session nothing runs twice and nothing blocks another part: one dock, one set of tray icons, one desktop-icons program, one tiling function; no two parts answer the same shortcut or setting. With Debian's own packages of the same themes, fonts and extensions installed as well, nothing is loaded twice and neither session is disturbed. Memory, processor load and start-up time of the Ubuntu session are measured beside Debian's own session on the same machine | D63 | Passed. In the Ubuntu session 18 to 20 key bindings are set a second time, without effect (finding 2); Shell memory 350 to 440 MiB against 285 to 360 MiB in Debian's session |
| C36 | Which file of Ubuntu's names the release's default terminal, in both releases, so that the script can read it without holding a name; that Debian has a package of that terminal; with the terminal removed, the script asks, installs it only on "yes", and uninstall removes it again. With the default read from Ubuntu's terminal package, Debian's terminal opens in Ubuntu's palette in the Ubuntu session and in its own colours in Debian's session | D65, D67 | Passed; the palette comes through D72 |
| C37 | Default session (D62). After a first install started by a user through `sudo`, the login screen starts the Ubuntu session for that user without a choice in the session menu, and the state file holds what the record held. The record of a second user is unchanged, and a user added afterwards starts in Debian's session. After the installing user has chosen Debian's session, a repeated install, `--update` and `--reset` leave the record as it is. `--uninstall` puts back what the record held when it still names the Ubuntu session, also when another user runs it, and leaves it when the user has chosen another session; afterwards the login screen starts Debian's session. With the accounts service stopped or absent, install and `--uninstall` complete and say what was not done | D62; 6.5.6 | Passed |
| C38 | Dark style of the desktop (D79). In the Ubuntu session with the dark style chosen, the quick settings menu, the calendar and the notifications are dark; with the light style they are light; the change happens while the session runs, without a new login. With high contrast switched on the Shell loads Yaru's high-contrast style sheet. The journal names no missing file of the style sheet. Debian's session is unchanged | D79; F29 | Passed |
| C39 | Terminal shortcut (D81). After an install or `--update` the look's defaults hold one entry in the list of user shortcuts, with Ubuntu's keys and name and the command of the terminal. In the Ubuntu session the keys open the terminal. Debian's session has no such entry | D81 | Passed |
| C40 | Output (D83). Install, repeated install, `--update`, `--reset` and `--uninstall` show the command, this system, the same seven headings in the same order and a result; a step with nothing to do says so; every value of "This system" is the one the machine has; a first install shows the note and warning before the first step and no other run does. `--help` shows usage, the seven headings, this system and the note, without administrator rights and without writing | D83 | Passed on the three releases |
| C41 | Diagnosis (D84). With a file of the look deleted, one changed, one added, the session entry deleted, one package of the download cache deleted and one damaged: the next run names each of the six before and after the question, downloads the two packages again, shows four differences as put right and counts them in the result. The run after it finds nothing, changes nothing and does not restart. After a new script alone, only the script copy is named and the machine does not restart (D91) | D84 | Passed on the three releases |
| C42 | Reset (D89). With values in the Ubuntu session's database of the calling user, some of settings that came with the look and some of others (keyboard layouts, the software centre's time stamps, the style): `--reset` shows and clears the first and leaves the others whole; with the user's settings service running and without it; Debian's own database and the log hold nothing of it | D89, 6.5.2 | Passed on the three releases |
| C43 | AppArmor (D86). After install the rule files stand in the additions folders and a program confined by a profile that uses the shared rules reads a file of the look, which it could not before; with AppArmor absent nothing is written; a damaged or deleted rule file is named and written again; after `--uninstall` the files and the folders the script made are gone and the read is refused again; Debian's own AppArmor files are unchanged | D86 | Passed on the three releases |
| C44 | Icons of the Shell (D96). In the Ubuntu session the quick settings show Yaru's icons, in the light and the dark style; Debian's session has no overlay and shows GNOME's; the session starts without an error | D96, 5.4 | Passed on the three releases |
| C45 | Quick lists (D71, D95). After an install or `--update` the library is there, and the dock reports nothing missing. An application that offers a quick list shows its entries in the menu of its dock icon. `--uninstall` removes the library again | D71, D95 | Passed on the three releases |
| C46 | A run cut off while Debian's packages are being installed (D98): power cut in a first install and in an update, process killed. The names are still recorded; with a broken package manager the script ends and keeps them; after its repair an install or an update takes them over, and `--uninstall` leaves none of them | D98 | Passed: a first install cut off on the three releases, an update on sid, a killed process on Debian 13 |
| C47 | No silent waiting (D100). Every run is timed on a terminal: whenever nothing new appears for two seconds or more, the last line names the work that is going on | D100 | Passed on the three releases: first install, `--update`, `--uninstall`; `--reset` on sid |
| C48 | A restart that is still due (D102). After a change and a cancelled countdown, a repeated install, `--update`, `--reset` and `--uninstall` offer the restart again, a second `--uninstall` and a `--reset` without a look included; after a real restart a run without a change offers nothing | D102 | Passed on the three releases |
| C49 | A run cut off after the change (D104). Killed at the moment the look is switched in, the first setting is cleared or the session entry is removed, the next run offers the restart | D104 | Passed on the three releases |
| C50 | Packages on hold and a proxy (D106, D107). With GNOME Shell and a library of the look on hold, `--update` runs and asks nothing, and `--uninstall` leaves the library; with a proxy set for Debian's package manager, Ubuntu's archive is asked through it, and a plain user cannot read its password | D106, D107 | Passed on the three releases |
| C51 | Started by a plain user, by name (D108): the password is asked for once, a wrong one changes nothing, `--help` asks for none; an update from 1.0.8 leaves no copy at the old place | D108 | Passed on the three releases; `sudo ulook` is found on Debian 13 only |
| C52 | A look of another release (D112) and a busy package manager (D113). With the look of Debian 13 on the next release, a "no" to the updates leaves it untouched, a "yes" brings the new one, and without a network nothing changes; a run started while apt installs packages waits and goes on | D112, D113 | Passed: the look on the next release, the busy package manager on Debian 13 |
| C53 | Yaru's colour schemes for text editors (D115): found by the library of Debian's text editor with the Ubuntu session's data folders and not with those of Debian's session; the text editor shows a file in Yaru's colours when the scheme is chosen; an update from 1.0.12 adds these files and changes no other | D115 | Passed on the three releases; the text editor itself on Debian 13 and the next release |

## 7.3 Where the checks run

On a separate machine set aside for this purpose, with clean
installations of the Debian releases under test. Never on a machine
used for development or daily work.

## 7.4 Test matrix

| Machine | Runs |
|---|---|
| Clean current official Debian, GNOME | all checks; install, login, update, reset, uninstall |
| Clean sid, GNOME | the same |
| Clean next Debian release, GNOME | the same |
| Variants on one of them | no network; Debian's own Yaru and extension packages installed; a second user; a user with changed settings; a non-English language |

## 7.5 Test levels

State: Decided (D51).

| Level | Where | What | Passed when |
|---|---|---|---|
| 1 | anywhere; no Debian and no network needed | syntax check and static analysis of the script; each function run against sample input written for the tests (a session entry, a Shell mode, defaults files, a release list, package lists in every known shape); every command with "yes", "no" and no terminal, the answers given through a terminal the test provides; a run answered with "no" leaves nothing behind | every test passes, without exception |
| 2 | clean virtual machines: the matrix of 7.4 | checks C8 to C53 with the script; install, login, update, reset, uninstall; the variants | every check is recorded as a fact |
| 3 | one real machine in daily use, last | install, login, daily use, update, uninstall | Debian's own session is the same before and after |

The sample input holds no file of Ubuntu's (rule 3.3). Screenshots for
the README are taken at level 2 (D52).

## 7.6 State

| Level | State |
|---|---|
| 1 | passed: 256 tests, syntax check and static analysis |
| 2 | passed on Debian 13, the next release and sid, except C18. With the final script: the cycle of uninstall, install, `--update`, damage, repair, repeated run, `--reset`, uninstall and install ends with 0 at every step, and files, packages, package sources, Debian's settings database and the home folder are identical before the install and after the uninstall |
| Comparison with real Ubuntu 25.04 and 26.10 | the files of the extensions, themes, fonts and wallpapers are identical, except the slide show of the wallpapers, whose paths are fitted since version 1.0.4 (D21), the icons that carry Debian's logo (D73) and the Shell's two style sheets of D79, which Debian has besides; the generic font names give the same fonts; of about 1350 settings values that both systems have, 13 differ, each explained (record, seventh run). Repeated with the published script against the kept records of the two Ubuntu installations (record, twenty-fourth run) |
| 3 | one real machine, Debian 13: install, `--update` three times, daily use in the Ubuntu session, `--reset`, `--uninstall`. The Ubuntu session started by itself and the read-only checks passed. After `--reset` the session was at its first state. After `--uninstall` Debian's own session started by itself with its look and settings as before; its settings database was unchanged, by checksum, through all of it; nothing of the look is left outside the user's home folder |

Open:

| Item | Waits for |
|---|---|
| C18 | the next Ubuntu release. Rehearsed on sid with Ubuntu 27.04, still in development, shown to the test copy of the script as released: the look was built from it and ran without a change to the script |
| Level 3, the rest | the user of that machine |

## 7.7 Results

The record of every run, with the findings numbered 1 to 121, is a
working file of the project and is not published. References in the
documents to "07-verification 7.7, finding N", to "record, finding N"
or to a numbered run mean that record.
