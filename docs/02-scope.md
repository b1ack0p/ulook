# ulook 1.0.10 — 2. Scope

Index: [README.md](README.md).

## 2.1 Definition

| Term | Meaning |
|---|---|
| UI | what the user sees and hears |
| UX | how the desktop answers the user's hands |

## 2.2 Test

An item is in scope when both answers are "yes".

1. Would a person sitting in front of Ubuntu and in front of this
   machine notice the difference with eyes, ears or hands?
2. Does the item change only how the desktop looks and behaves, and not
   what the system does (security, data, network, hardware, installed
   programs)?

## 2.3 In scope: UI

| Area | Content |
|---|---|
| Application theme | look of windows, buttons, menus |
| Icons and pointer | application, folder and symbol icons; mouse pointer |
| Fonts | interface, title and monospace fonts, their sizes, antialiasing |
| Colours | accent colour, light and dark style |
| Shell style | top bar, menus, quick settings, notifications, lock screen |
| Desktop layout | dock, tray icons, desktop icons |
| Wallpapers | default picture and the list to choose from |
| Sounds | alert and event sounds |
| Login screen | login box and its style (in scope; see 2.7) |

## 2.4 In scope: UX

| Area | Content |
|---|---|
| Window behaviour | button order, tiling, edge snapping, title bar actions |
| Keyboard shortcuts | switching applications and windows, show desktop |
| Pointer and touchpad | tap to click, click method |
| Workspaces | dynamic, on the primary display only |
| Start behaviour | desktop instead of overview, hot corner off |
| File manager habits | icon size, folders first |
| Pinned applications | which icons are pinned in the dock |

## 2.5 Out of scope: stays Debian's

| Area | Reason |
|---|---|
| Logos and artwork: boot splash, boot menu, logo and system name in Settings | identity of the system; decided |
| Screen lock delays, privacy, location, key servers | security |
| Which programs are installed | packages |
| Language, region, keyboard layout, input methods | system |
| Network, updates, drivers, service settings | system |
| Snap, Flatpak, application store, Ubuntu Pro, reporting | rule 2 |

Wallpapers are the one exception to "artwork": see decision D9.

## 2.6 Borderline items

The test does not settle these. Each was decided separately (decision
D25).

| Item | Why borderline | Decision |
|---|---|---|
| Power behaviour (power button asks, no sleep on mains power) | felt by the user, but changes how hardware behaves | in scope: a desktop preference shown in Settings, unrelated to security |
| Preferences of single applications (music player, image viewer, terminal) | look, but owned by an application | in scope, applied only where Debian has that application installed; otherwise skipped |
| Default applications (what opens a file type, which terminal) | UX, but bound to the installed programs | out of scope: programs are Debian's |
| Lock screen | look is UI, lock delay is security | split: look and picture from Ubuntu, delays from Debian |
| First-run welcome | UX | out of scope: one of Ubuntu's own programs, and most of its pages are Canonical services |

## 2.7 In scope but not delivered

Rule 6 keeps these apart from 2.5. The full list with reasons is in
[03-parts.md](03-parts.md), section 3.5.

| Item | Reason in short |
|---|---|
| Ubuntu's style of the login screen | lives in Ubuntu's patched programs |
| Ubuntu's pages in Settings | lives in Ubuntu's patched Settings |
| Dark style and accent colour applied to GTK 3 applications and icons | lives in Ubuntu's patched Settings, Shell and interface library, which write the theme and icon set after the chosen style and colour; the desktop's own parts do follow the dark style (D79) |

## 2.8 Supported machines and systems

State: Decided (D12, D33, D38). The
README states this section in full (10-readme-plan, section 3).

### Supported

| Item | Supported | Note |
|---|---|---|
| Operating system | Debian itself | checked by the script; see "Not supported" |
| Debian releases | Debian 13 and every later release; sid | D12. Debian 13 is the oldest supported release. Checked on Debian 13 and on the next release (07-verification 7.7) |
| Desktop | GNOME, installed from Debian's packages | D22 |
| Login screen | GNOME's display manager (`gdm3`) | the Ubuntu session is offered there |
| Session type | Wayland | D33 |
| Machines | desktop and laptop computers, and virtual machines, that run the above | – |
| Processor type | 64-bit PC (amd64) | D33 |
| Users | every user of the machine | the Ubuntu session is offered to all and is the default session of the user who installs (D62); `--reset` acts for the user who runs it |
| Languages | every language | Ubuntu's files are used as shipped |
| Needed | a terminal, to answer the script's questions; administrator rights; a network connection for install and update; free disk space (the script asks for 550 MB below `/usr/local` and 900 MB below `/var/cache`, together when one file system holds both, less what the cache already holds; measured: about 450 MB for the look and, once a run has ended, about 260 to 300 MB for the download cache, which takes about 700 MB while the look is built) | – |

### Not supported

The script installs nothing on these and says why.

| Item | Reason |
|---|---|
| Systems derived from Debian (Ubuntu itself and its family, and other distributions built on Debian) | their packages differ from Debian's; rule 1 can be kept only where the packages are known |
| Debian releases older than Debian 13 | D12 |
| Processor types other than the 64-bit PC | D33; not tested |
| Other desktops (KDE Plasma, Xfce, Cinnamon, MATE and others) | the look is made of GNOME's parts |
| GNOME not from Debian's packages | D22 |
| X11 sessions | D33 |
| Other login screens | not tested |
| Machines without a graphical desktop (servers, containers) | nothing to show |
| A Debian whose GNOME version matches no official Ubuntu release | D11; can happen on sid and on the next release. A look that is already installed is kept (D43) |

### Ubuntu release used

| Item | Value | State |
|---|---|---|
| Release | the newest official release with the same GNOME Shell major version | Decided (D10) |
| Named in the script | never (rule 4.2) | Decided |
