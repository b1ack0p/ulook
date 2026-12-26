# ulook 1.0.13 — 5. Structure

Index: [README.md](README.md). The structure is decided (D21, D30, D32, D76).
The checks named in the tables have passed
([07-verification.md](07-verification.md), 7.2).

## 5.1 Idea

GNOME programs find themes, icons, sounds, extensions, session files
and settings lists by searching a list of data folders. The Ubuntu
session is started with one more folder at the front of that list. That
folder holds Ubuntu's files. Debian's own session is started without
it and therefore reads none of them.

```
login screen
 ├─ Debian's session ── data folders: Debian's
 └─ Ubuntu session ──── data folders: the look's folder, then Debian's
                        settings:     user's own, then Ubuntu's defaults
```

## 5.2 Paths

| Path | Content | Kind |
|---|---|---|
| `/usr/local/share/ulook/` | the look's folder: everything below | folder |
| `…/share/` | the data folder put in front for the Ubuntu session | Ubuntu's files |
| `…/share/themes/`, `icons/`, `sounds/` | Yaru | Ubuntu's files, except the icon of the dock's applications button and the icons named after the distributor, which are Debian's logo (D73) |
| `…/share/*gtksourceview-*/` | Yaru's colour schemes for text editors, one folder for each version of the library that reads them (D115) | Ubuntu's files |
| `…/share/backgrounds/` | wallpapers | Ubuntu's files; in the slide shows the paths are fitted (D21) |
| `…/share/gnome-background-properties/` | wallpaper lists | generated (D21) |
| `…/share/gnome-shell/theme/` | Yaru's Shell style | Ubuntu's files |
| `…/share/gnome-shell/extensions/` | the four extensions | Ubuntu's files |
| `…/share/gnome-shell/modes/` | Shell mode | generated (D21) |
| `…/share/gnome-session/sessions/` | session definition | Ubuntu's file |
| `…/share/glib-2.0/schemas/` | settings lists that the placed extensions name, and their compiled form | Ubuntu's files; compiled by GNOME's tool |
| `…/fonts/` | Ubuntu's fonts, in the folders they have below `/usr/share/fonts` | Ubuntu's files |
| `…/fontconfig/fonts.conf` | font configuration of the session (D76) | generated |
| `…/fontconfig/conf.d/` | the configuration files that Ubuntu's font packages switch on | Ubuntu's files, paths fitted |
| `…/dconf/profile` | settings profile of the session | generated |
| `…/resources/` | the Shell's own icons from Ubuntu's icon resource (D96) | Ubuntu's files |
| `…/dconf/own` | a second profile that names the session's settings database alone, without the defaults; used by `--reset` and `--uninstall` to read and clear the user's own values | generated |
| `…/dconf/defaults.d/`, `…/dconf/defaults` | Ubuntu's default values as text, and their compiled form | generated |
| `…/apparmor/` | the AppArmor rule files as built and checked (D86); empty without AppArmor | generated |
| `…/state` | release in use, Shell major version, date; for each Ubuntu package its name, version, file, size and checksum; the Debian packages the script itself installed, dependencies included; the user whose default session the install set and what that user's record held before (D62); the terminal that was declined (D92); carried over when the folder is rebuilt (D59) | generated |
| `…/manifest` | every path written outside the look's folder; a path is entered before it is written (D57) | generated |
| marker file | written first into every folder the script creates (look's folder, staging folder, cache); tells the script's own folders from foreign ones (D57) | generated |
| `/usr/local/share/ulook.new/` | staging folder: the look is built and verified here, then renamed to the look's folder; absent between runs, except after a run that was cut off, or that could not remove Debian packages again: then it holds their record (D98) | folder |
| `/usr/local/share/ulook.old/` | the earlier look's folder during the switch of a rebuild; removed in the same run | folder |
| `/usr/local/share/wayland-sessions/<name>.desktop` | session entry; written last, removed first | generated (D21) |
| `/usr/local/lib/systemd/user/gnome-session@<name>.target.d/` | Ubuntu's session drop-in | Ubuntu's file |
| `/usr/local/bin/ulook` | copy of the script (D32). Found by every user's command path; the script asks for administrator rights itself (D108). Versions up to 1.0.8 kept it in `/usr/local/sbin`; that copy is removed | file |
| `/var/cache/ulook/` | apt's private folders; the downloaded Ubuntu packages; the two Debian packages of D48, unpacked; the last newer script that was downloaded (D40); the GNOME Shell version of each Ubuntu series already looked at. Unpacked packages only while the script runs | cache |
| `/var/log/ulook.log` | record of the last run; readable by the administrator only; holds no user's settings | log |
| `/run/ulook.restart` | there while a change of the look waits for a restart (D102); an empty file, gone with the restart; stays after `--uninstall` until then | mark |
| `/run/lock/ulook.lock` | lock of the running script (D60); an empty file that stays after a run; gone with `--uninstall` or the next start of the machine | lock |
| `/etc/apparmor.d/abstractions/<part>.d/ulook` | AppArmor rule files (D86), one for each shared rule file that exists: `gtk`, `fonts`, `freedesktop.org`, `dconf`. The same rules in each: read access to the look's folder, and access to the Ubuntu session's settings database as Debian's rules give it for Debian's (a profile may use any one of the shared files). Copies of `…/apparmor/<part>`; absent without AppArmor | generated |

`<name>` is taken from Ubuntu's own session entry.

Nothing is written to `/usr` outside `/usr/local`, to `/etc`, or to any
user's home folder. The one exception in `/etc` are the AppArmor rule
files above (D86): new files in folders AppArmor reads additions from;
no file of Debian's is changed. The one thing touched in a home folder is the
settings database of the Ubuntu session (D68): the system's settings
service creates it at the first login to that session, in the user's
configuration folder, beside Debian's own. At `--reset` the script clears in it the settings that came with
the look (D89); at `--uninstall` it deletes it; both for the user who
runs the command. Debian's own settings database is never read or written.

## 5.3 How each part is found

| Part | Found through | Check |
|---|---|---|
| Session entry | the login screen reads session entries below `/usr/local/share` | C1 |
| Session definition | data folders | C3 |
| Session drop-in | the user's service manager reads `/usr/local/lib/systemd/user` | C4 |
| Shell mode | Debian's Shell loads modes from every data folder (F8) | C5 |
| Shell style | Debian's Shell looks for the mode's stylesheet in every data folder (F7) | C5 |
| Icons of the Shell itself | GLib's overlay of resources, named in the session entry (D96) | C44 |
| Extensions | data folders | C7 |
| Settings lists of the extensions | data folders, compiled in place | C7, C8 |
| GTK theme, icons, pointer, sounds | data folders | C11 |
| Colour schemes for text editors | data folders | C53 |
| Wallpapers and their lists | data folders | C13 |
| Fonts | font configuration named in the session entry (D76) | C12 |
| Default values | settings profile named in the session entry (D30) | C9, C10 |

## 5.4 The session entry

Generated from Ubuntu's own entry. Everything is kept except the
command line, which becomes: the variables below, then Ubuntu's own
command line unchanged (including any variable Ubuntu sets there).

| Variable | Value | Purpose |
|---|---|---|
| `XDG_DATA_DIRS` | the look's `share/` folder, then the standard list (`/usr/local/share`, `/usr/share`), written out in full: a session entry cannot read a variable | Ubuntu's files are found first. Debian's login scripts put `/usr/share/gnome` in front of this list in every session (07-verification 7.7, finding 1); it holds nothing of the look. Folders that the login scripts add for application stores the user installed: C2 |
| `DCONF_PROFILE` | absolute path of the look's settings profile | the session uses its own settings database, and Ubuntu's values are its defaults (D68) |
| `FONTCONFIG_FILE` | absolute path of the look's font configuration | the session's programs read Debian's font configuration and, after it, the look's fonts and Ubuntu's font configuration files; no other session sees them (D76) |

A fourth variable, `G_RESOURCE_OVERLAYS`, stands before these when
Ubuntu's icon resource was unpacked (5.5). Its value is the folder that
the resource's entries have in common, as named inside the resource,
and the look's folder that holds them. GLib then reads the look's file
in place of the entry with the same name (D96, F30). The variable
stands in the session entry and not in a drop-in of the Shell's
service, because on Debian 13 both sessions run the same service. GLib
reports the overlay once in every program that reads such a resource;
this one line goes to the journal, or to the terminal the program was
started from.

The name shown on the login screen, the desktop names and every other
line stay Ubuntu's.

Where Ubuntu ships more than one session entry for the same session
(the older release does), the one whose name is the session's is
written (C22).

## 5.5 The Shell mode

Generated from Ubuntu's mode file. Changes, and nothing else:

| Key | Change | Reason |
|---|---|---|
| Keys naming a resource file | removed, unless the file that Debian's Shell would load under that name is identical to Ubuntu's | F6: Debian's Shell loads it only from its own folder and does not start without it. Debian's own theme package can put a file of another version there (07-verification 7.7, finding 23) |
| List of enabled extensions | reduced to the extensions that were placed | D6, D7 |

Beside the mode's style sheet stand its variants (D79). For every
resource file that Ubuntu's mode names and Debian's Shell cannot reach,
the entries of the resource that carry the style sheet's name with an
addition (`<name>-<variant>.css` in the style sheet's folder) are
written as files into that folder, unchanged. A file that is already
there stays. Debian's Shell then finds the dark and the high-contrast
variant by itself, and changes between them while the session runs
(F29).

A resource file of the mode that Debian's Shell cannot reach and that
holds no style sheet is the icon resource. Its entries are written as
files, unchanged and under the paths they have inside the resource,
into `resources/` in the look's folder (D96).

## 5.6 Default values

Source: every defaults file (`*.gschema.override`) in Ubuntu's settings
package and in the extension packages, as shipped by Ubuntu, and the
defaults file in Ubuntu's package of the release's default terminal
(D67). The one other defaults file in the packages taken, that of the
Shell's own package, is not read: it is GNOME's, and Debian's Shell
package installs the same file.

| Step | Rule |
|---|---|
| Sections kept | sections without a desktop name, and sections for the desktop name of the Ubuntu session (read from the session entry). The second kind wins for the same key |
| Sections dropped | sections for the login screen and for other desktops |
| Keys dropped | keys of rule 2; keys of security and privacy (D19); pinned applications that are not installed on the machine (D20) |
| Paths in values | a path below `/usr/share` that exists in the look's folder is fitted to it (D21); one that exists nowhere drops the key |
| Profile lists | a settings list without a path of its own, whose name ends in `.Profile` and whose parent list has a path and the keys `profile-uuids` and `default-profile-uuid`, gets the path of a first profile below the parent's `Profiles` folder. The profile's name is the checksum of the project's name, so it is the same on every run. The two keys of the parent are set to that profile (D72). Any other list without a path is dropped and named |
| Terminal colours from the theme | when Debian has the settings lists of GNOME Terminal: the background and text colour of the rule `terminal-window .terminal-screen` in the style sheet of the default GTK theme (unpacked from the theme's resource file when needed) become defaults of the terminal's default profile, whose name is read from the terminal's own settings list; `use-theme-colors` is set to false there (D75) |
| Terminal shortcut | when Debian's settings daemon has the list of user shortcuts and no key of its own for the terminal: the keys and the name of the key `terminal` in Ubuntu's settings list of the daemon, and the command of the terminal, become one entry of that list, below the list's path under the project's name (D81) |
| Check | settings list and key must exist on this Debian; otherwise the key is dropped and named |
| Result | text files in `dconf/defaults.d/`, compiled to `dconf/defaults` with GNOME's own tool |

The settings profile has two lines: the user's database of the Ubuntu
session, named after the project, then the look's defaults. A value
the user has set in the Ubuntu session always wins. Debian's session
has no such profile and keeps using its own database (D68).

## 5.7 Files the script generates

Complete list (rule 3.8). Each is made at run time from Ubuntu's files
and holds no value of the script's own.

| File | Made from |
|---|---|
| Session entry | Ubuntu's session entry |
| Shell mode | Ubuntu's Shell mode |
| Wallpaper lists and slide shows | Ubuntu's wallpaper lists and the slide shows they name |
| Font configuration files of Ubuntu's font packages | Ubuntu's files, with the paths of the fonts fitted to the look's folder (D21, D76) |
| Default values | Ubuntu's defaults files; the name of the first profile of a profile list and of the shortcut's entry is the script's; the terminal's colours are read from Ubuntu's theme and the terminal's shortcut from Ubuntu's settings list of the daemon (5.6) |
| Settings profile | fixed two-line form |
| Font configuration | fixed form: Debian's configuration, the look's font folder, the look's configuration folder |
| Compiled settings lists and compiled defaults | output of GNOME's tools |
| State, manifest, log | the run itself |

## 5.8 Known limits of this structure

| Limit | Reason | Handling |
|---|---|---|
| The user's home folder is shared by every session | one home folder per user | accepted (D23); README |
| Settings are not carried between Debian's session and the Ubuntu session: keyboard layout, pinned applications and every other personal setting start from Ubuntu's defaults in the Ubuntu session | separate settings databases, needed because Ubuntu's extensions write settings that would change Debian's session (07-verification 7.7, finding 3) | decided (D68); README |
| The Ubuntu session's settings database of a user other than the one who runs `--uninstall` stays in that user's home folder | the script touches the home folder of the calling user only | named before the question of `--uninstall`; README |
| After a Debian upgrade the look can be out of date until `--update` is run, and longer when no official Ubuntu release matches yet | no hook into apt (D24, D39); the look is kept rather than removed (D43) | Debian's session must start and no error screen may appear; the Ubuntu session may wait for `--update` (D77): C15 |
| Session variables stay in the user's service manager after logout while it keeps running | service manager is shared | passed: the next Debian session carries none of them (C14) |
