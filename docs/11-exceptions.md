# ulook 1.0.10 — 11. Exceptions

Index: [README.md](README.md). State: Decided (D80).

Every place where the project departs from one of its own rules, with
the rule, the reason and the decision. The rules are in
[01-rules.md](01-rules.md); the decisions in
[04-decisions.md](04-decisions.md).

## 11.1 When an exception is allowed

| Point | Rule |
|---|---|
| Limits | rule 1 (do not break Debian) and rule 2 (no snap, no Flatpak, no Canonical service) take no exception |
| Principles | an exception to rule 3, 4 or 5 is allowed when it breaks neither Debian nor an important rule or decision, and when it brings a part of Ubuntu's look that cannot come otherwise |
| Reach | what an exception writes stays inside the look's folder and the Ubuntu session. Debian's own session never sees it. The one exception are the AppArmor rule files (11.4), which the system reads for every session |
| Values | an exception does not bring a value of the script's own where Ubuntu's files hold one: keys, colours and names are still read from Ubuntu's files at run time |
| Record | each exception is a decision, is listed here and in the README, and its code stands in the script's section for exceptions (06-algorithm 6.1) |
| Honesty | an exception is named as one wherever the project describes itself (rule 6) |

## 11.2 Exceptions to the rules

| # | Rule | What the rule says | Exception | Why | Decision |
|---|---|---|---|---|---|
| 1 | 3.6 | Ubuntu's files are used as they are | Copies with a path fitted: the session entry, the Shell mode, the wallpaper lists and the slide shows they name, the values that name a file, and the font configuration files of Ubuntu's font packages. Ubuntu's files name paths below `/usr/share`, where the script may not write. In the Shell mode, the keys that name a resource file Debian's Shell cannot load and the extensions that were not placed are removed as well. Nothing else in these files is changed | rule 1 comes first: nothing is written outside `/usr/local` | D21, D76 |
| 2 | 3.6 | no setting is written for this project to complete the look | The terminal's colours. Ubuntu colours its terminal inside its own terminal program or through names only that program knows. The colours are read from Ubuntu's files and written as default values of the first profile of Debian's terminal | without it the terminal, a part every user sees, keeps Debian's colours | D72, D75 |
| 3 | 3.6 | the same | The terminal's shortcut. In Ubuntu the keys that open the terminal are a default inside the settings daemon, and Debian's daemon has no such key. The keys and the shortcut's name are read from Ubuntu's settings list of the daemon, the command from the application entry in Ubuntu's terminal package, and they are written as one default entry in the list of user shortcuts that Debian's daemon has. When Ubuntu's terminal is not on the machine, the command is that of Debian's default terminal | a shortcut that users of Ubuntu expect; it lives only in the Ubuntu session | D81 |
| 4 | 3.7 | a part that Ubuntu's files cannot supply is missing; nothing is put in its place | Debian's logo. Where the look's icons carry Ubuntu's logo (the dock's applications button, the icons named after the distributor), the logo that Debian's own `desktop-base` package ships stands in its place. These are the only files of the look that are not Ubuntu's | the system is Debian, and its logo is Debian's | D8, D73 |
| 5 | 4.2 | the script names no release and no version | The number of the oldest supported Debian release stands once, in the script's tables | the script must refuse an older Debian, and no later release changes the number | D12, D69 |
| 6 | 4.4 | the script follows Ubuntu's files instead of assuming their shape | The four extensions are taken by known name, not as "everything Ubuntu ships" | rule 2 comes first: a later release may add extensions for snap or for a Canonical service | D6 |

## 11.3 Where the goal gave way

The goal is the exact look of Ubuntu. In these places a rule or a
decision comes first, and the look differs from a real Ubuntu on
purpose. Each is listed in the README as left out or as delivered in
part.

| # | What differs | Gave way to | Decision |
|---|---|---|---|
| 1 | The login screen keeps Debian's look | rules 1, 3 and 5: its style lives in programs and in system files | D26 |
| 2 | Logos, boot splash and boot menu are Debian's | the system is Debian | D8 |
| 3 | Ubuntu's web search extension is left out | rule 2 | D7 |
| 4 | Extensions and pinned applications for snap and Canonical services are left out | rule 2 | D6, D20 |
| 5 | Any security or privacy value that Ubuntu's files may hold is not taken; those of 25.04 and 26.10 hold none | everything but the look stays Debian's | D19 |
| 6 | The wallpaper list also offers Debian's and GNOME's wallpapers | the session reads Debian's data folders after the look's | D74 |

## 11.4 Exceptions to a decision or to a stated limit

| # | Statement | Exception | Decision |
|---|---|---|---|
| 1 | Logos and artwork stay Debian's (D8) | Ubuntu's wallpapers are taken, and the default wallpaper of the Ubuntu session is Ubuntu's | D9 |
| 2 | The default answer to every question is "no" (D46) | The countdown before the restart is not a question of consent: when the time is up, the machine restarts. Ctrl-C cancels it. It is announced before the question | D78, D91 |
| 3 | The script never changes what the login screen remembers for a user (README, section 23) | A first install makes the Ubuntu session the default session of the user who installs, and `--uninstall` puts back what was there | D62 |
| 4 | Nothing is written to `/etc` (05-structure 5.2) | AppArmor rule files in the additions folders of AppArmor's shared rule files, so that confined programs can read the look's folder and the Ubuntu session's settings. AppArmor reads rules from `/etc` only. The files are new ones in folders made for additions; no file of Debian's is changed, the rules only add access: reading the look's folder, and the use of the Ubuntu session's settings database as Debian's own rules give it for Debian's, writing in the runtime folder included. AppArmor's tool checks them first, and `--uninstall` removes them | D86 |

## 11.5 Close to an exception, and not one

| Case | Why it is not an exception |
|---|---|
| The package of Ubuntu's default terminal holds a program | rule 3.2 forbids taking a program, not reading data from its package: two kinds of data files are unpacked from it, its defaults file and its application entries, and nothing else (D67, D81) |
| The dark and high-contrast variants of the Shell's style sheet are taken out of a resource file | each is Ubuntu's own file, unchanged, under the name it has inside the resource (D79) |
| Yaru's icons for the Shell are taken out of a resource file and laid over GNOME's | each is Ubuntu's own file, unchanged, under its own path; no file of Debian's is changed, and only the Ubuntu session names the overlay (D96) |
| The package of a library is found through the extensions' code | the code and the package lists are Ubuntu's, the package is Debian's own; the script holds neither the library's nor the package's name (D95) |
| The script's own version number | rule 4.2 does not mean it: the script carries it so that the user can tell which script is in use |
| Debian packages are installed | they are Debian's own, from Debian's sources, after consent, and are needed to run the look, not part of it (03-parts 3.4) |

## 11.6 Not in force

| Case | State |
|---|---|
| Ubuntu's own release list in place of Debian's package `distro-info-data`, as an exception to rule 2 | only if check C18 fails (04-decisions 4.3) |

## 11.7 Considered and refused

| Case | Reason |
|---|---|
| An extension of the project's own that switches GTK 3 applications to Yaru's dark variant | code to maintain for every GNOME version (rules 4 and 5); the gain is small on a default installation |
| A watcher of the project's own, started with the session, that sets the GTK 3 theme and the icon set after the chosen style and accent colour, with the names read from Ubuntu's files | it imitates a behaviour of Ubuntu's changed Settings and Shell: against rule 3, points 6 to 8. Owner's decision of 2026-12-15; the part stays missing and named |
| Ubuntu's font order for single languages and its sub-pixel smoothing, by reading the look's font configuration in one order with Debian's | the session would hold its own copy of the list of Debian's font files and no longer follow Debian (D76); a trial without that gave wrong fonts for two languages (07-verification, finding 59) |
| The sound at the login screen | Ubuntu plays it at the login screen, before a session is chosen, through a program package; the login screen is one for both sessions and is not touched (rule 1; D26). The sound after login is switched off in Ubuntu's own package, so playing it in the Ubuntu session would add a behaviour Ubuntu does not have (rule 3) |
