# ulook 1.0.12 — 1. Rules

Index: [README.md](README.md).

## 1.1 Goal

The user interface and the way it feels to use (UI, UX) come from
Ubuntu. Everything else — system, security, hardware handling, programs,
packages — stays Debian's.

In one line: on top of Debian with GNOME, the real and exact UI and UX
of the newest official Ubuntu release that fits. No particular release
is meant, and none is named (rule 4.2).

The look is the real one. It is not an imitation, not a modification,
not an adaptation and not a look made to resemble Ubuntu's: every theme,
icon, font, picture, sound, extension and settings value is Ubuntu's own
file or Ubuntu's own value, taken from Ubuntu's official packages and
used as shipped. None of it is written in the script, and nothing is
made for this project to stand in for it (rule 3).

Two limits of this are stated wherever the project describes itself
(rule 6), because rule 1 leaves no other way:

| Limit | Where recorded |
|---|---|
| A few configuration files of Ubuntu's name paths the script may not write to. For these the script writes a copy with the path fitted and nothing else changed | D21; complete list in 05-structure 5.7 |
| The part of Ubuntu's look that exists only inside Ubuntu's own patched programs cannot come, since no program is taken from Ubuntu. It is listed as missing, and nothing is put in its place | 03-parts 3.5 |

## 1.2 Levels

The rules belong together and are not a ladder of six steps. There are
two levels.

| Level | Rules | How they meet |
|---|---|---|
| Limits | 1, 2 | never give way. They do not meet each other |
| Principles | 3, 4, 5 | serve the goal together, inside the limits. Where two of them pull apart, the case is decided and recorded in [04-decisions.md](04-decisions.md) |
| Always | 6 | not weighed against the others: whatever they cost is named |

The numbers of rules 3 to 5 are for reference only and carry no order.

Exceptions (D80). The limits take none. A principle may give way in a
single case, when that breaks neither Debian nor an important rule or
decision and brings a part of Ubuntu's look that cannot come otherwise.
Every exception is a recorded decision and is listed, with the rule it
departs from, in [11-exceptions.md](11-exceptions.md), in the README
and in the script's own section for exceptions.

## 1.3 Limits

### Rule 1 — Do not break Debian

Reference: Debian's own advice, "Don't break Debian",
<https://wiki.debian.org/DontBreakDebian>. The link is stated in the
project's README as well.

1. Nothing of Debian's is edited, replaced or removed.
2. No Ubuntu repository is added to apt's sources. No Ubuntu package is
   registered in dpkg.
3. Inside `/usr`, files are written only below `/usr/local`.
4. Packages installed from Debian come from Debian's own sources. Every
   apt action is simulated first and refused if it would remove,
   replace or upgrade anything. The system's package lists are
   refreshed only with the user's consent (D58).
5. The install scripts inside Ubuntu's packages are never run. The
   packages are only unpacked.
6. All or nothing: everything is prepared and checked first, and the
   entry on the login screen is written last. A run that stops halfway
   leaves no broken session.
7. Every file the script writes and every Debian package it installs
   is recorded, and `--uninstall` removes them all. A package that was
   there before, or that something else has come to need, is not the
   script's and stays.
8. When Debian is upgraded later, Debian's own session and the system
   are not affected by the look. The Ubuntu session may lose parts,
   and after an upgrade that changes GNOME's major version it may not
   start until `--update` is run: the login screen comes back, without
   an error screen (D77).
9. Nothing is installed, replaced or removed without the user's
   consent, and no code from the network is installed or run without
   it (D40, D45).
10. What the script brings coexists with Debian and with itself: no
    conflict, no part blocking another, no duplicate, no excessive
    use of system resources (D63).

### Rule 2 — No snap, no Flatpak, no Canonical service

Never installed, never used, never contacted.

1. The script installs none of them and nothing that exists to talk to
   them: snapd and its libraries, application stores, Ubuntu Pro, crash
   and usage reports, Ubuntu's update notifier.
2. Parts of Ubuntu's files that belong to them are left out: extensions
   for snap and for Canonical services, pinned snap applications,
   settings that point at Canonical's servers.
3. The only Ubuntu address the script contacts is the package archive,
   to download the look.
   The complete list of addresses the script contacts is short and is
   stated in the README: Ubuntu's package archive, Debian's own
   sources, and the project's repository: for one version number and,
   on consent, for a newer script (D40, D49).
4. What the user has installed is not touched.

## 1.4 Principles

### Rule 3 — From Ubuntu only: real, unchanged, read at run time

The script carries Ubuntu's look; it does not contain it and does not
make it.

Source:

1. Every part of the look comes from Ubuntu's official packages, taken
   from Ubuntu's official archive with a verified signature, and from
   nowhere else: not from Debian's or GNOME's packages of the same
   themes, fonts or extensions.
2. Only data is taken: themes, icons, fonts, images, sounds, settings
   values, session files, and Ubuntu's own extensions (which are
   scripts). Never a compiled program or a library.
3. The project's repository holds no file of Ubuntu's.

Nothing hardcoded:

4. No feature of Ubuntu's UI or UX stands in the script. No colour,
   font, size, name of a theme, icon set, wallpaper or palette, no
   layout and no default value is written in its code, tables or
   messages.
5. Every such value is read at run time from the files of the Ubuntu
   release in use. The script holds only where to look: the names of
   the packages and of the files to read.

Nothing authored:

6. Files are used as they are. No patch, no build, no extension, no
   stylesheet and no setting is written for this project to produce,
   complete or imitate a part of Ubuntu's look.
   Exception: the terminal's colours. Their values are read from
   Ubuntu's files and given to Debian's terminal as default values
   (D72, D75).
   Exception: the terminal's shortcut. Its keys and name are read from
   Ubuntu's files and given to Debian's settings daemon as a default
   entry in its list of user shortcuts (D81).
7. A part that Ubuntu's files cannot supply on Debian is missing and is
   named (rule 6). Nothing is put in its place.
   Exception: the logos. Where the look's icons carry Ubuntu's logo,
   Debian's own logo stands in its place (D8, D73).
8. The files the script writes itself are configuration only, made
   from Ubuntu's files at run time. Each is named in
   [05-structure.md](05-structure.md); the one kind of change allowed
   in them is recorded in D21.

### Rule 4 — Future-proof

The same script must serve later official releases of Debian and of
Ubuntu without a change.

1. The script reads the GNOME Shell version of the Debian it runs on
   and takes the newest officially released Ubuntu with the same major
   version. Never a version still in development. If none matches, it
   installs nothing (D11; for a look that is already installed, D43).
2. The script names no release and no version, of Ubuntu or of Debian:
   no release name, no code name, no version number, anywhere in its
   code, tables, comments or fixed messages. The task is always "the
   newest official Ubuntu release that matches this Debian", never a
   named one. Where the script tells the user which release is in use,
   it prints the value it read at run time.
   Two numbers are not meant by this. The script's own version
   number: the script carries it, so that the user can tell which
   script is in use. And the number of the oldest supported Debian
   release (D12): it stands once, in the script's tables, and no later
   release changes it.
3. Nothing of the look is written in the script (rule 3.4, 3.5), so a
   change of Ubuntu's look in a later release needs no change of the
   script.
4. The script follows Ubuntu's files instead of assuming their shape:
   which stylesheet, which wallpaper, which values and which session
   command are read from the release in use.
5. Every part is checked against the Debian it runs on before it is
   used. A part that does not fit is left out and named.
6. What Ubuntu adds in a later release is not taken until it has been
   reviewed: extensions are taken by known name, not as "everything
   except a blocked list" (rule 2 is a limit). Font and wallpaper
   packages hold data only; they are found by their kind of name in
   Ubuntu's own dependency list, so that no such name stands in the
   script, and are shown with their size before the question.
7. Package names and known names stand in one table at the top of the
   script.
8. This is an aim, not a promise. When Ubuntu changes how its packages
   are built, the script needs an update, and rule 6 applies.

### Rule 5 — Simple

Among the ways that do the job, the simplest is chosen. Simple wins
over complete: a part of Ubuntu's look that cannot be had simply is
left out.

1. One script file. One folder for Ubuntu's files. One record of what
   was written.
2. Few commands: install, `--update`, `--reset`, `--uninstall`,
   `--help`. No options.
3. The only questions asked are requests for consent, answered with yes
   or no, before anything is installed, replaced or removed. The
   script first shows what it is about to do. Nothing else is asked.
4. Nothing keeps running in the background. Nothing is hooked into apt.

## 1.5 Always

### Rule 6 — Honest

What cannot come is left out and named.

1. Part of Ubuntu's look exists only inside its patched programs. That
   part is missing, and both the script's summary and the README say
   so.
2. "In scope" and "delivered" are kept apart: a part of the UI that
   cannot be delivered is listed as missing, not declared out of scope.
3. An exception to a rule is named as one, with the rule, wherever the
   project describes itself (D80).
