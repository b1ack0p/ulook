# ulook 1.0.13 — 4. Decisions

Index: [README.md](README.md).

Every decision is stated once, in one or two sentences, grouped by
subject. The numbers are those under which the decisions were made;
they are kept because the other documents refer to them. How a decision
is carried out is described in [05-structure.md](05-structure.md) and
[06-algorithm.md](06-algorithm.md).

All decisions are made (D1 to D116). None is open. D27 was replaced by
D76 and D85 by D89; they are no longer listed.

## 4.1 Decisions

### Goal and scope

| D | Decision | Rule |
|---|---|---|
| D1 | UI and UX come from Ubuntu. Everything else stays Debian's | goal |
| D8 | Logos and artwork stay Debian's: boot splash, boot menu, logo and system name in Settings | goal |
| D9 | Wallpapers are the exception to D8: Ubuntu's wallpapers are listed beside Debian's and GNOME's, and the default wallpaper of the Ubuntu release in use is the background of the Ubuntu session | goal |
| D19 | Security and privacy values keep Debian's defaults | goal |
| D25 | Borderline scope items: power behaviour in scope; preferences of single applications in scope where the application is installed; default applications out of scope; lock screen look from Ubuntu and delays from Debian; first-run welcome out of scope | goal |
| D26 | The login screen is not touched. It is in scope and listed as not delivered | 1, 3, 5, 6 |
| D74 | The wallpaper list of the Ubuntu session offers Debian's, GNOME's and Ubuntu's wallpapers together; the default wallpaper is Ubuntu's | 3 |

### Where the look comes from

| D | Decision | Rule |
|---|---|---|
| D3 | The look comes from Ubuntu's official packages only, not from Debian's or GNOME's packages of the same themes, fonts or extensions | 3 |
| D6 | Extensions: Ubuntu's own four (dock, tray icons, desktop icons, tiling), taken by known name | 2, 3, 4 |
| D7 | Ubuntu's web search extension is left out | 2 |
| D20 | Pinned applications: Ubuntu's list, in Ubuntu's order, without snap applications and without applications that are not installed. No substitutes | 2, 4, 5 |
| D42 | An extension the script does not know is not taken and is named. A package structure the script cannot verify is not installed: the earlier installation stays, and the script says that a newer script is needed | 2, 4, 6 |
| D66 | No feature of Ubuntu's UI or UX is hardcoded in the script, and nothing is written to produce or imitate one. Every value is read at run time from Ubuntu's official packages and files (rule 3) | 3 |
| D71 | The dock's quick lists come on every supported Debian release. No package name is written into the script for their library (D95). Replaces the first form of this decision, by which they stayed missing on Debian 13 | 3 |
| D95 | A library that a taken extension imports, that is not on the machine and that no extension package names is looked up among the packages that Ubuntu counts to its desktop, by the library's name. When Debian has the package, it is installed from Debian like the other libraries, after consent: the code can be read only after the download, so at a first install this is a question of its own; otherwise the extension runs without it | 3 |

### Exceptions

| D | Decision | Rule |
|---|---|---|
| D80 | Exceptions. Where Debian is not broken and no important rule or decision is, a principle (rule 3, 4 or 5) may give way in a single case to bring a part of Ubuntu's look. Rules 1 and 2 take no exception. Each exception is a decision of its own. All of them are shown apart: in a document of their own (11-exceptions), in a section of the README, and in a section of the script that holds their code | 6 |
| D21 | Exception to "files are used as they are": where a file of Ubuntu's names a path the script may not write to, the script writes a copy with that path fitted and nothing else changed (Shell mode, session entry, wallpaper lists with the slide shows they name, and wallpaper values) | 1 over 3 |
| D67 | Terminal colours follow from D66: the value that makes Ubuntu's palette the terminal's default is read from the defaults file in Ubuntu's own package of that terminal. Only that file is taken from the package | 3 |
| D72 | Newer release: Ubuntu's terminal palette, whose name is read from the defaults file of Ubuntu's terminal package, is the value of a first profile that the look's defaults name as the terminal's default. Profiles added later do not get it. No file of Debian's is copied (05-structure 5.6) | 3 |
| D75 | Older release: the terminal's background and text colour are read from the rule that Ubuntu's theme holds for the terminal and given to the default profile of Debian's terminal. The script holds no colour. When the rule or the terminal is not found, nothing is written (05-structure 5.6) | 3 |
| D81 | The keyboard shortcut that opens the terminal comes as an exception to rule 3.6. Keys and name are read from Ubuntu's settings list of the settings daemon and written as one default entry in the list of user shortcuts of Debian's daemon. The command is that of Ubuntu's default terminal when Debian has it, otherwise that of Debian's default terminal. The shortcut exists in the Ubuntu session only (05-structure 5.6) | 3 |
| D86 | Programs that Debian confines with AppArmor may read the look. Debian's profiles allow themes, icons, fonts and settings only in the standard folders, so a confined program in the Ubuntu session could not read the look's folder and was drawn without a theme (first seen: a browser's bars were transparent). The script writes one small rule file into the additions folder of each of AppArmor's shared rule files for desktop programs (themes, fonts, desktop data, settings); the rules give read access to the look's folder and access to the Ubuntu session's settings database, as Debian's own rules give for Debian's. The permission is general: no program or profile is named, and every profile that uses the shared rules gets it. AppArmor's own tool checks the rules before they are placed; without AppArmor nothing is written. `--uninstall` removes them and has AppArmor read its profiles anew, past its cache. Exception to the statement that nothing is written to `/etc` (11-exceptions 11.4) | 1 |
| D73 | Debian's logo stands where the look's icons carry Ubuntu's (D8): the dock's applications button and the icons that Yaru names after the distributor. The files are those of Debian's own `desktop-base`; when they are absent, Ubuntu's icons stay. These are the only files of the look that are not Ubuntu's | 3 |
| D79 | The dark and the high-contrast style of the desktop's own parts come as in Ubuntu. The script takes the variants of the Shell style sheet out of Ubuntu's theme resource, which Debian's Shell cannot load, and places them, unchanged, beside the style sheet, where Debian's Shell finds them (F6, F29; 05-structure 5.5) | 3 |
| D96 | The Shell's own icons (top bar, quick settings) are Yaru's, as in Ubuntu. The script takes them, unchanged, out of Ubuntu's icon resource, which Debian's Shell cannot load, and the session entry has GLib lay them over GNOME's (F8, F30; 05-structure 5.4, 5.5). Only the Ubuntu session is affected | 3 |

### Structure: one separate session

| D | Decision | Rule |
|---|---|---|
| D2 | The look lives in a separate "Ubuntu" session on the login screen. Debian's own session stays as it is | 1 |
| D5 | Ubuntu's packages are unpacked below `/usr/local`. They never pass through apt's sources or dpkg | 1 |
| D30 | Ubuntu's default values reach the session through a settings profile and a defaults database in the look's folder. Nothing is written to the system's settings folders | 1, 5 |
| D68 | The Ubuntu session has a settings database of its own. Debian's session and the Ubuntu session do not see each other's settings; a setting made in one is not carried to the other | 1 |
| D23 | The user's home folder is shared by every session. The settings are not (D68) | 5, 6 |
| D76 | Fonts belong to the Ubuntu session alone. The session entry names a font configuration of the look, which reads Debian's configuration first and then the look's fonts; nothing is linked into the system's font folders. Taken: `fonts-ubuntu` and the font packages that Ubuntu's desktop package names and Debian has not installed (05-structure 5.4) | 3, 5 |
| D62 | The Ubuntu session is the default session of the user who installs. Only a first install writes that user's record on the login screen, and `--uninstall` puts back what it held. A session the user chooses later stays chosen. The records of other users are never touched; a user added later starts in Debian's session (06-algorithm 6.5.6) | 1 |
| D32 | A copy of the script is kept below `/usr/local`, so that every command is at hand without a network | 1 |

### Releases and supported systems

| D | Decision | Rule |
|---|---|---|
| D10 | Ubuntu release used: the newest official release with the same GNOME Shell major version as the Debian in use. Never a version still in development | 4 |
| D11 | If no official Ubuntu release matches, nothing is installed and the script says why | 1, 4, 6 |
| D43 | When no official Ubuntu release matches an already installed look, the look stays in place and is reported as out of date | 1, 6 |
| D12 | Supported Debian: Debian 13 and every later release, sid included. Debian 13 is the oldest; nothing older is supported | 4 |
| D69 | The script holds one release number: that of the oldest supported Debian (D12). It stands once, in the tables, and is the only exception to "the script names no release and no version" | 4 |
| D22 | GNOME Shell must be Debian's own package. If not, the script installs nothing | 1 |
| D33 | Session type: Wayland. Processor type: the 64-bit PC (amd64) only | 5 |
| D38 | Supported and unsupported machines and systems are stated in full. The script checks what it can and installs nothing where a check fails | 1, 6 |
| D77 | After an upgrade of Debian that changes GNOME's major version, the Ubuntu session need not start before `--update` is run. What must hold is that Debian's own session and the system are not affected and that no error screen appears. Nothing is hooked into apt for this (D24, D39) | 1 |
| D44 | Upgrade of Debian to a new release: the README recommends `--uninstall` before the upgrade and a new install after it | 1, 5, 6 |
| D41 | The script is tested at every new official release of Ubuntu and of Debian, and changed only when a test fails or a new part is to be taken | 4 |

### Commands, consent and restart

| D | Decision | Rule |
|---|---|---|
| D14 | Commands: install, `--update`, `--reset`, `--uninstall`, `--help`. No options. What each does is fixed in 4.2 | 1, 5 |
| D34 | Install, `--update` and `--reset` repair: the look is rebuilt from verified packages on every run. The script does not repair Debian's own packages | 1, 5 |
| D18 | No command touches the user's files. Of the user's settings only those of the Ubuntu session are touched (D68), and only by `--reset` (those that came with the look, D89) and `--uninstall` | 1, 5 |
| D89 | `--reset` returns what the script brought to the state of the first install, and touches nothing else. Of the settings these are: each key that Ubuntu's defaults give a value, and every key below the folder of a settings list the look ships (the extensions'). Which they are is read from the look's own files at the reset; the script names no setting to clear and none to keep. Every other setting of the Ubuntu session stays: keyboard layouts, the software centre's records, the choice of light or dark style, the order of the applications. Owner's decision of 2026-12-15; replaces D85, whose reset cleared everything but one named folder and so took the keyboard layouts with it | 1, 3, 5 |
| D94 | At `--reset` the shortcuts the user added stay in the list of custom shortcuts, although Ubuntu's defaults give that list a value (D81). The look's own shortcut returns to its first state and comes back when the user had removed it. Narrows D89 | 1, 5 |
| D59 | `--uninstall` removes everything the script installed. It touches neither the user's files nor anything the user installed | 1 |
| D61 | After `--uninstall` the machine is back at Debian's default settings and look. Debian's settings were never changed (D68), so nothing has to be set back | 1 |
| D39 | Ubuntu's files are brought up to date by hand, with `--update`. Version 1.0 has no hook and no timer | 1, 5 |
| D40 | When a newer version of the script exists, the script says so, shows the link to the project's repository and asks. On "yes" it downloads and installs the newer script, which goes on at once with the same command; its own questions follow as in every run | 1, 6 |
| D108 | The script works with `sudo` and without it. Started without administrator rights, every command except `--help` starts itself again through `sudo`, which asks for the password once, at the beginning; without the password nothing is done. The copy lies in `/usr/local/bin`, where every user finds it: from forky on `sudo` does not look for commands below `/usr/local`, and rule 1 leaves both its settings and `/usr/bin` alone | 1, 4, 5 |
| D49 | A newer script is downloaded from the project's repository only, over an encrypted connection. It is installed only when it is complete and of the announced version | 1 |
| D45 | Before it installs, updates, resets or removes anything, the script shows what it is about to do and asks for consent with yes or no. At a first install the disclaimer is shown before the first step, as a short note and warning | 5, 6 |
| D46 | The default answer is "no". Without a terminal the script does not ask and the answer counts as "no". No option answers in advance: the script always asks | 1 |
| D47 | `--reset` and `--uninstall` ask in the same way | 5 |
| D83 | Output. Every command shows the same things in the same order and in the same form: the command and the script's version; what was found on this system (distribution, kernel, processor type, desktop and its version, kind of the graphical session, login screen, whether the look is installed and from which Ubuntu release); then seven steps, each under an underlined heading (checking the system, choosing the Ubuntu release, state of the installed look, what will be done, downloading and verifying, building the look, applying); then the result. A step that has nothing to do in a command says so and is not left out. Each piece of work is one line with its status, and the packages are named with version and size. The Ubuntu release is stated with its reason: it is the newest official release built on the GNOME Shell of this Debian. `--help` shows the usage, the seven steps, this system and the note and warning; it reads only (06-algorithm 6.15) | 5, 6 |
| D100 | No silent waiting. On a terminal the line of a piece of work appears when the work begins, with "working..." as its status, and the result takes its place. Every step that can take more than a moment has a line, each Ubuntu release that is looked at included. The log and an output that is not a terminal hold the finished line only | 5, 6 |
| D84 | Diagnosis. A repeated install, `--update` and `--reset` name what is missing, damaged, out of date or not the script's, and say that it was put right: packages in the download cache, Debian packages the look needs, the paths outside the look's folder, and the files of the look. The files are found by comparing the newly built look with the installed one, file by file, before it is switched in. The repair itself stays the rebuild of D34 (06-algorithm 6.5.1) | 1, 5 |
| D78 | A run that changed the system ends with a restart, after a countdown of 60 seconds: Enter restarts at once, Ctrl-C cancels, and when the time is up the machine restarts. What is announced and what counts as a change: D91; without a terminal nothing is restarted. The countdown is not a question of consent, so the default of D46 does not hold for it. | 5 |
| D91 | The restart is announced before the question, so that a "yes" is given with the knowledge of it. It follows only when the look in use changed: a file of the look, the session entry, the drop-in or a rule file differs, a Debian package was installed, or a setting was cleared. A new copy of the script, a package put back into the download cache or a new date in the script's records alone does not restart the machine (06-algorithm 6.5.5) | 5, 6 |
| D102 | A change of the look that still waits for a restart is remembered until the machine has restarted. Until then every command that ends normally announces the restart and offers it again with the countdown, also when it changed nothing itself, `--reset` and `--uninstall` included. After a restart nothing is offered without a new change (06-algorithm 6.5.5) | 5, 6 |
| D104 | The note of a due restart is written right before the change it stands for: before the look is switched in, before the first setting is cleared and before the first path is removed. A run that is cut off after that leaves the note. A Debian package that a cut-off run had installed counts as a change of the next run; one that it had only noted and not come to install leaves the record (06-algorithm 6.5.5) | 5, 6 |
| D60 | One run of the script at a time | 1 |

### Debian's packages and safety

| D | Decision | Rule |
|---|---|---|
| D4 | Debian supplies only what is needed to run the look: the keyring, the list of Ubuntu releases, the libraries Ubuntu's extensions import, the tools of the script, and, on request, the terminal of D65 | goal, 3 |
| D58 | From Debian the script installs only the packages the look needs, with their dependencies, after asking the user. It does not carry out Debian's general update. If a needed package cannot be found, the script asks and, on "yes", refreshes the package lists and goes on | 1, 5 |
| D106 | A package that the user has put on hold counts as installed. `--uninstall` leaves it in place and says so | 1 |
| D107 | A proxy that is set for Debian's package manager is used for Ubuntu's archive as well; no other setting is taken over. The file that holds it is readable by the administrator only, since the address can hold a password | 1, 5 |
| D98 | The names of the Debian packages a run is about to install are on the disk before the first of them is installed. When the run is cut off (loss of power, a killed process), the next run finds them: an install or an update takes them over into the look's record, and `--uninstall` shows and removes them. Until then the record is kept, also when that run ends early. Nothing is removed without the question | 1 |
| D65 | Terminal: when the terminal that the Ubuntu release in use has as its default is not installed, the script says so and asks. On "yes" it installs Debian's own package of that terminal; on "no" it goes on without it. The script installs no other program | 1, 5 |
| D92 | A "no" to the terminal of D65, given on a terminal, is remembered until the look is uninstalled: the same terminal is not offered again. The user can install it at any time with Debian's package manager, and the next run uses it | 5 |
| D28 | The list of Ubuntu releases and their dates is read from Debian's package `distro-info-data` | 2 |
| D48 | The keyring and the release list are downloaded as Debian packages and read from the cache, without being installed. When Debian does not give them, an installed look goes on with the copies of the last run | 1 |
| D29 | Ubuntu's packages are found, verified and downloaded with apt itself, run with a configuration and folders of its own | 1, 4, 5 |
| D57 | A path that already exists and was not written by the script is never overwritten: the script stops and names the path | 1 |
| D63 | What the script brings must coexist with Debian and with itself: no conflict, no part blocking another, no duplicate, no excessive use of system resources | 1 |
| D13 | Other themes or looks on the system are not checked and cause no warning | 1, 5 |
| D24 | Nothing is hooked into apt | 5 |

### Script, documents and project

| D | Decision | Rule |
|---|---|---|
| D31 | The script is one Bash file using tools that Debian provides | 5 |
| D64 | The script is written to the coding standard of 06-algorithm 6.1: sectioned, clean and efficient code, correct syntax, short comments, no personal data | 5 |
| D16 | Documents, script, comments and messages are in plain, formal English and hold no personal data | – |
| D82 | Wording. The script's header and help text and the README name what comes from Ubuntu as its UI and UX (look and behaviour). The README defines the two terms once and marks each feature in its lists of what comes, what comes in part and what does not as UI, UX or both. The form of the script's messages during a run is fixed by D83 | 6 |
| D35 | The project carries a disclaimer and a release notice. The notice states plainly that on Debian 13 the look comes from Ubuntu 25.04, which is old and no longer supported | 6 |
| D36 | The README is in plain English, simple and clear, in numbered sections, with lists and tables. It holds no personal data of any kind | 6 |
| D70 | The README states the login-screen fault of Debian 13 in a section of its own: what happens, why, when, and the way out | 6 |
| D52 | The README shows screenshots of the Ubuntu session, taken on a clean virtual machine, without personal data | 6 |
| D51 | Tests in three levels, each passed before the next: automatic tests; clean virtual machines of every supported Debian release; last, a real machine | 1, 4 |
| D37 | The first checks (C1 to C7) are run by hand on a separate, clean machine before the script is written | – |
| D15 | This is version 1.0 of a new project. It carries nothing over from any earlier work and refers to none | – |
| D17 | Rules are held in two levels: limits and principles | – |
| D50 | Licence: MIT. Ubuntu's files are not distributed by the project and keep their own licences | – |
| D54 | The copyright line of the licence names the project's contributors as a group, not a person | – |
| D53 | The project stayed on the local machine, without version control, until it was verified. It was published last, on 2026-12-12, as version 1.0, with a new history | – |
| D87 | Version 1.0.1, of 2026-12-14, adds D86 and a first change of `--reset` (later replaced by D89) to version 1.0. It is published as a commit of its own on top of version 1.0, with its own tag and release | – |
| D88 | Version 1.0.2, of 2026-12-15, changes documents only: the README gives the commands that set the theme and the icon set by hand after the chosen style and accent colour, and Ubuntu's default beside every setting; a watcher that would do the first by itself is refused (11-exceptions 11.7) | – |
| D90 | Version 1.0.3, of 2026-12-15, brings D89 | – |
| D93 | Version 1.0.4 brings D91, D92 and D94 and corrects the faults found by the audit of 2026-12-23 | – |
| D97 | Version 1.0.5 brings D95, D96, D98 and the new form of D71, and corrects the lists of what comes and what does not after a comparison with Ubuntu 25.04 and 26.10 | – |
| D99 | Version 1.0.6 brings the new form of D40: before it, the script ended after it had replaced itself, and the user had to start it again | – |
| D101 | Version 1.0.7 brings D100 | – |
| D103 | Version 1.0.8 brings D102 | – |
| D105 | Version 1.0.9 brings D104 and D106 to D108 | – |
| D109 | Version 1.0.10 changes no behaviour: repeated code is written once, comments are shortened to the coding standard (D64) | 5 |
| D110 | The script names no other file of the project: no document, no rule number, no decision number. Its comments explain themselves, and where it points the user to more it gives the project's address. References between the documents and the README stay | 5, 6 |
| D111 | Version 1.0.11 brings D110 | – |
| D112 | After a "no" to the updates, the look is repaired from the cache only when it is of the release the run has chosen. After an upgrade of Debian that brought another GNOME Shell it is not: the look is left as it is, the script says so and the run ends | 1, 6 |
| D114 | `--uninstall` asks nothing when nothing of the script's is there: it says that nothing is installed and ends | 5, 6 |
| D113 | Version 1.0.12 brings D112 and D114, and waits for another program that is installing packages, as 06-algorithm 6.2 says, instead of taking its work for a broken state | – |
| D115 | Yaru's colour schemes for text editors are taken. They are part of a package that is downloaded anyway, and Debian's text editor finds them in the look's folder. As on Ubuntu, they can be chosen and are not the default | 3, 6 |
| D116 | Version 1.0.13 brings D115 | – |
| D55 | The repository is public. Its address is <https://github.com/b1ack0p/ulook> and stands in the script's tables. (First decided as an account named after the project; changed at publication) | – |
| D56 | The project and its command are named `ulook` | – |

## 4.2 Commands

Fixed by D14.

| Command | Repairs | Updates | Result | User's files |
|---|---|---|---|---|
| install (first run) | – | – | the look is installed | not touched |
| install (repeated) | yes | yes | the same as `--update` | not touched |
| `--update` | yes | yes | the look is whole and current | not touched |
| `--reset` | yes | yes | the look as it was when first installed: every change made to what the script installed, the wallpaper included, is undone; every setting that did not come with the look stays (D89) | not touched |
| `--uninstall` | – | – | everything the script installed is removed; Debian's default settings and look are back | not touched |
| `--help` | – | – | usage is shown | not touched |

Install, `--update`, `--reset` and `--uninstall` end with the restart
of D78 when they changed the system.

## 4.3 Decisions that wait for a check

Each is decided. If its check fails, the alternative is taken.

| Decision | Check | Alternative |
|---|---|---|
| D28 | C18 | Ubuntu's own release list, as a stated exception to rule 2 |
| D29 | C16 | signature and checksums verified by the script itself |
| D43 | C15 | the session entry is removed until a release matches |
| D48 | C28 | the two packages are installed, after a question of their own |
| D49 | C30 | the script shows the link only, and the user downloads the newer script |
| D62 | C37 | the record is not written, and the user chooses the session on the login screen |
| D79 | C38 | the variants are not placed; the desktop's menus stay light in the dark style, and the README names it |
| D96 | C44 | the icons are not placed; the Shell's own icons stay GNOME's, and the README names it |

## 4.4 Where one rule gave way to another

The complete list of exceptions, with the rule each departs from, is
in [11-exceptions.md](11-exceptions.md): exceptions to the rules
(11.2), places where the goal gave way (11.3) and exceptions to a
decision (11.4).
