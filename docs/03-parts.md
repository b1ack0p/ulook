# ulook 1.0.13 — 3. Parts

Index: [README.md](README.md).

Package names were read from the package lists of Ubuntu 25.04 and
26.10 and of Debian 13 and the next Debian release; file contents were
read from the packages themselves (see [07-verification.md](07-verification.md)).
The tables name packages, not versions: versions change with every
release and are read at run time (rule 4).

The packages taken from Ubuntu are data packages (`Architecture: all`),
with one exception: the package of the release's default terminal holds
a program, and only data files are read from it (11-exceptions 11.5). They are downloaded, verified and unpacked. They are never installed
with apt or dpkg, and their install scripts are never run (rule 1).

## 3.1 Taken from Ubuntu

| Ubuntu package | What is taken | What it gives |
|---|---|---|
| `ubuntu-session` | session entry, session definition, session drop-in | the "Ubuntu" session on the login screen |
| `gnome-shell-common` | one file: the Shell mode | which extensions and which Shell style the session uses; which resource holds the style's variants (D79) |
| `ubuntu-settings` | its defaults files: Ubuntu's default values | theme, icon and font names, accent colour, window buttons, shortcuts, touchpad, power button, pinned applications, default wallpaper |
| Ubuntu's package of the release's default terminal | its defaults file and its application entries | Ubuntu's colour palette as the terminal's default (D67); the command of the terminal's shortcut (D81) |
| `gnome-settings-daemon-common` | one file: the daemon's settings list of keys | the keys and the name of the terminal's shortcut (D81) |
| `yaru-theme-gtk` | everything but its scripts that change the settings of an earlier Ubuntu | Yaru look of GTK 3 applications, every accent colour, light and dark; Yaru's colour schemes for text editors (D115) |
| `yaru-theme-icon` | whole package | Yaru icons and mouse pointer |
| `yaru-theme-sound` | whole package | Yaru system sounds |
| `yaru-theme-gnome-shell` | whole package | Yaru style of top bar, menus, quick settings, notifications, lock screen |
| `fonts-ubuntu` | whole package | the Ubuntu Sans and Ubuntu Sans Mono font families |
| The font packages that Ubuntu's desktop package names and Debian has not installed (today `fonts-noto-core`, `fonts-noto-cjk`) | fonts and the font configuration files they switch on | the same fonts behind the generic names as on Ubuntu (D76) |
| `ubuntu-wallpapers` and the per-release wallpaper package it depends on | whole packages | Ubuntu's wallpapers and their entries in the wallpaper list |
| Ubuntu Dock | the extension and its settings list | dock on the left with trash and drives; desktop instead of overview at login |
| AppIndicator | the extension and its settings list | tray icons in the top bar |
| Desktop Icons NG | the extension and its settings list | icons on the desktop |
| Tiling Assistant | the extension and its settings list | window tiling, quarter tiles, tiling suggestions |

Where the four extensions live differs by release, which is why the
script finds them by following Ubuntu's files (rule 4):

| Release | Packaging |
|---|---|
| 25.04 | four packages: `gnome-shell-extension-ubuntu-dock`, `-appindicator`, `-desktop-icons-ng`, `-ubuntu-tiling-assistant`; `gnome-shell-ubuntu-extensions` is an empty package that depends on them, but it lies outside the main component and is not used |
| 26.10 | one package, `gnome-shell-ubuntu-extensions`, holding eight extension folders |

In both releases the main component names the extension packages in
one place: the `Depends` field of Ubuntu's desktop package
(`ubuntu-desktop-minimal`). The script reads that field from the
package list, downloads every package in it whose name marks a Shell
extension, and takes from them the folders with the known names. The
desktop package itself is not downloaded (07-verification 7.7,
finding 7).

Extension folders taken, by known name:

| Folder | Extension |
|---|---|
| `ubuntu-dock@ubuntu.com` | Ubuntu Dock |
| `ubuntu-appindicators@ubuntu.com` | AppIndicator |
| `ding@rastersoft.com` | Desktop Icons NG |
| `tiling-assistant@ubuntu.com` | Tiling Assistant |

## 3.2 Inside those packages, but left out

| Part | Found in | Reason |
|---|---|---|
| `snapd-prompting@canonical.com` | `gnome-shell-ubuntu-extensions` (26.10) | snap (rule 2) |
| `snapd-search-provider@canonical.com` | `gnome-shell-ubuntu-extensions` (26.10) | snap (rule 2) |
| `myna-shell@canonical.com` | `gnome-shell-ubuntu-extensions` (26.10) | Canonical service (rule 2) |
| `web-search-provider@ubuntu.com` | `gnome-shell-ubuntu-extensions` (26.10) | on Debian it sends every search to Google with Ubuntu's partner tag, and it has no setting (D7) |
| Pinned snap applications, Ubuntu's installer, applications Debian does not have | `ubuntu-settings` | snap; no such program. Nothing is put in their place (D20) |
| Key servers, search providers carrying Canonical's tag, update notifier values | `ubuntu-settings` | rule 2 |
| Any value for the screen lock, security or privacy | `ubuntu-settings` | Debian's values stay (D19). The files of 25.04 and 26.10 hold none today; the rule guards against a later one |
| Sections for the login screen; Ubuntu's login logo | `ubuntu-settings` | login screen is not touched (D26); logo: Debian's (D8) |
| Sections for other desktops | `ubuntu-settings` | not the Ubuntu session |
| A key that exists only in Ubuntu's patched Shell (`start-in-overview`) | `ubuntu-settings` | Debian's Shell has no such key; the dock's own setting does the same job |
| System files: memory limits for services, network set-up, first-run files | `ubuntu-settings` | not UI or UX |
| Every other file of the package | `gnome-shell-common` | belongs to Ubuntu's own GNOME Shell program |
| File for another login manager | `ubuntu-session` | not used on Debian with GNOME |

## 3.3 Not taken from Ubuntu at all

| Ubuntu package | Reason | Used instead |
|---|---|---|
| `gnome-shell`, `mutter`, `gdm3`, `gnome-session-bin`, `gnome-settings-daemon` | programs | Debian's |
| `gnome-control-center`, `nautilus`, terminal, every application | programs | Debian's |
| `libadwaita`, GTK, `fontconfig` | libraries | Debian's |
| `snapd`, `gir1.2-snapd-2`, application store | snap | nothing |
| Ubuntu Pro client, `apport`, `whoopsie`, `ubuntu-report`, `update-notifier`, `update-manager` | Canonical services | nothing |
| Boot splash theme, boot menu theme, Ubuntu's documentation | logos and artwork | Debian's |
| `ubuntu-desktop`, `ubuntu-desktop-minimal` | they only pull in Ubuntu's programs | nothing |

## 3.4 From Debian

Not part of the look. Needed only to run it. Always from Debian's own
sources, verified by apt (rule 1).

| Debian package | Needed for | How it is used | State |
|---|---|---|---|
| `ubuntu-keyring` | verifying the signature of Ubuntu's package lists | downloaded and read from the cache; not installed (D48) | Decided |
| `distro-info-data` | the list of Ubuntu releases with their release and end-of-support dates (D28) | downloaded and read from the cache; not installed (D48) | Decided |
| Library packages that Ubuntu's extensions import (`gir1.2-*`), read from the `Depends` and `Recommends` fields of Ubuntu's extension packages and, for a library that none of them names, from the extensions' code (D95), except those of rule 2. A default Debian GNOME lacks three: `gir1.2-gnomeautoar-0.1`, `gir1.2-gnomedesktop-3.0`, `gir1.2-dbusmenu-glib-0.4` (F18) | running the extensions | installed, after a simulated run and after consent (D45) | Decided |
| The terminal that the Ubuntu release in use has as its default, when it is not installed (D65) | the terminal of the Ubuntu session | installed from Debian's own package, only when the user answers "yes" | Decided |

These are the only packages the script installs. It records which of
them it installed itself; `--uninstall` removes those again, unless
something else has come to need them (D59).

Other dependencies of Ubuntu's packages (F25) are not followed: GTK 2
engines are programs for an older toolkit that is out of scope, and
GNOME's extra themes are not Ubuntu's look. The GTK 3 theme lacks
nothing without them (C11).

Debian's own packages of the same themes, fonts and extensions are not
used and not touched: `yaru-theme-*`, `fonts-ubuntu`,
`gnome-shell-extension-dashtodock`, `gnome-shell-extension-appindicator`,
`gnome-shell-extension-desktop-icons-ng`,
`gnome-shell-extension-tiling-assistant`.

## 3.5 Features: delivered, partly delivered, not delivered

The three lists are kept in one place: sections 7, 8 and 9 of the
project's `README.md`, where each feature is marked UI, UX or both
(D82). They are not repeated here. What the README leaves out is the
technical reason behind some rows:

| Feature | Reason, with the fact behind it |
|---|---|
| Yaru's icons in the Shell's own parts come | Debian's Shell does not know the mode's key for an icon resource (F8), but GLib lays files over the entries of a resource when the session names their folder (D96, F30) |
| Dark and high-contrast style of the Shell come | the variants are placed beside the style sheet (D79, F29) |
| GTK 3 applications and icons do not follow the dark style or a changed accent colour; no brown accent; GNOME's shades | Ubuntu's patched Shell and `libadwaita` switch them and hold Yaru's shades (F28) |
| Terminal colours, newer release: first profile only | the palette is the terminal's own; Ubuntu makes it the default in its package (F26, D72) |
| Terminal colours, older release: no shade for an unfocused window | the theme reaches the terminal only through names that Ubuntu adds to its terminal program (F27, D75) |
| Terminal shortcut is listed among the custom shortcuts | Debian's settings daemon has no key for it (D81) |
| Pinned applications: three on a default installation | F19, D20 |
| Quick lists of the dock come on Debian 13 | no extension package of that Ubuntu release names their library, although Ubuntu's desktop has it; the script finds it through the dock's code (D71, D95, F31) |
| Sound at the login screen | played by a program package, `gnome-session-canberra`, at the login screen, which is not touched (D26); Ubuntu ships the sound after login switched off |
| Font smoothing defaults and the font order for single languages | set by links and files in `/etc` of packages that are not taken; the session reads Debian's font configuration first (D76; record, findings 57, 59, 60) |
| Login screen, Ubuntu's pages in Settings, backspace in the file manager, fractional scaling switch | live in Ubuntu's own programs |
| Progress of a file copy on the dock's icon | Ubuntu's file manager sends it to the dock; the dock itself shows the progress of any application that sends it |
| Application grid, turning circle, lock and lid settings, sound switches | changes of Ubuntu to the source of `gnome-shell`, `libadwaita`, `gnome-settings-daemon` and `gnome-control-center` |
| Links on bug numbers in the terminal, newer release | defaults of Ubuntu's terminal package, as the palette (F26, D72) |
