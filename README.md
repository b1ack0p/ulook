# ulook

## 1. What it is

ulook is one script. It puts the UI and UX (the look and the behaviour)
of the official Ubuntu release on Debian with the GNOME desktop, in a
separate session named "Ubuntu" on the login screen. Debian's own
session stays exactly as it is, and the login screen offers both. The
look is made of Ubuntu's own files, downloaded from Ubuntu's official
archive and used unchanged. Nothing of Debian is modified: the script
keeps to Debian's own advice, "Don't break Debian"
(<https://wiki.debian.org/DontBreakDebian>; section 5).

| Term | Meaning                            | Examples                                                                     |
|------|------------------------------------|------------------------------------------------------------------------------|
| UI   | what you see and hear              | theme, icons, pointer, fonts, colours, wallpapers, sounds                    |
| UX   | how the desktop answers your hands | window buttons, tiling, shortcuts, touchpad, workspaces, pinned applications |

Sections 7, 8 and 9 list what comes from Ubuntu, what comes in part
and what does not; the column "Kind" says for each feature whether it
is UI, UX or both. Everything that is neither (the system, its
security, its programs) stays Debian's.

## 2. Disclaimer

ulook is an independent, unofficial project. It is not affiliated with,
endorsed by or supported by Canonical, Ubuntu, the Debian project or the
GNOME project. Ubuntu and Canonical are trademarks of Canonical Ltd.;
Debian is a trademark of Software in the Public Interest, Inc.; GNOME is
a trademark of the GNOME Foundation.

The script changes how a Debian desktop looks and behaves. It is
provided as it is, without warranty of any kind. Use it at your own
risk. Read what it does before running it, and keep a backup of anything
you cannot afford to lose.

The result is not Ubuntu. It is Debian with Ubuntu's look in a separate
session. Debian's programs, security and updates are unchanged; Ubuntu's
own programs, services and support are not part of it. Parts of Ubuntu's
look that exist only in Ubuntu's own programs are missing; they are
listed in sections 8 and 9.

The project distributes no file of Ubuntu's. The script downloads
Ubuntu's packages from Ubuntu's official archive to the machine it runs
on; those files remain under their own licences.

Neither Debian nor Ubuntu can help with problems caused by this script.
Report them to this project only.

On Debian 13 there is one known issue with the login screen. It is
described in section 27.

## 3. Supported machines and systems

### Supported

| Item             | Supported                                                              | Note                                                                                                                       |
|------------------|------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------|
| Operating system | Debian itself                                                          | checked by the script                                                                                                      |
| Debian releases  | Debian 13 and every later release; sid                                 | Debian 13 is the oldest supported release                                                                                  |
| Desktop          | GNOME, installed from Debian's packages                                |                                                                                                                            |
| Login screen     | GNOME's login screen (`gdm3`)                                          | the Ubuntu session is offered there                                                                                        |
| Session type     | Wayland                                                                |                                                                                                                            |
| Machines         | desktop and laptop computers, and virtual machines, that run the above |                                                                                                                            |
| Processor type   | 64-bit PC (amd64)                                                      |                                                                                                                            |
| Users            | every user of the machine                                              | the session is offered to all and is the default session of the user who installs; `--reset` acts for the user who runs it |
| Languages        | every language                                                         | Ubuntu's files are used as shipped                                                                                         |

Checked on clean installations of Debian 13, of the next Debian release
(in preparation) and of sid.

### Not supported

The script installs nothing on these and says why.

| Item                                                                                                | Reason                                                                                                            |
|-----------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------|
| Systems derived from Debian (Ubuntu itself and its family, and other distributions built on Debian) | their packages differ from Debian's; "nothing of Debian is changed" can be kept only where the packages are known |
| Debian releases older than Debian 13                                                                | their GNOME is too old for the method used                                                                        |
| Processor types other than the 64-bit PC                                                            | not tested                                                                                                        |
| Other desktops (KDE Plasma, Xfce, Cinnamon, MATE and others)                                        | the look is made of GNOME's parts                                                                                 |
| GNOME that is not from Debian's packages                                                            | its files are not known                                                                                           |
| X11 sessions                                                                                        | Ubuntu's session is a Wayland session                                                                             |
| Other login screens                                                                                 | not tested                                                                                                        |
| Machines without a graphical desktop (servers, containers)                                          | nothing to show                                                                                                   |
| A Debian whose GNOME version matches no official Ubuntu release                                     | can happen on sid and on the next release for a time; a look that is already installed is kept                    |

## 4. Requirements

| Needed                                     | Detail                                                                                                                                                                                                                                                                                                                                                                |
|--------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Debian itself, release 13 or later         | see section 3                                                                                                                                                                                                                                                                                                                                                         |
| GNOME desktop from Debian's packages       | a default Debian installation with GNOME has it                                                                                                                                                                                                                                                                                                                       |
| GNOME's login screen and a Wayland session | the same                                                                                                                                                                                                                                                                                                                                                              |
| Administrator rights                       | every command except `--help` asks for the password, through `sudo`                                                                                                                                                                                                                                                                                                   |
| A terminal                                 | the script asks questions and waits for "yes" or "no"                                                                                                                                                                                                                                                                                                                 |
| A network connection                       | for install and update; uninstall works without                                                                                                                                                                                                                                                                                                                       |
| Free disk space                            | the script asks for 550 MB free below `/usr/local` and 900 MB free below `/var/cache`, together when both are on one disk partition, less what its cache already holds, and checks this before it starts. The look takes about 450 MB, and twice that for a moment while it is rebuilt; the download cache takes about 700 MB during a run and 260 to 300 MB after it |
| Tools                                      | `apt-get`, `apt-cache`, `dpkg-deb`, `dpkg-query`, `dconf`, `gsettings`, `gresource`, `gdbus`, `glib-compile-schemas`, `jq`, `flock`: all present on a default Debian with GNOME. If one is missing, the script names it and stops; it installs no tools                                                                                                               |

## 5. Don't break Debian: the limits set by Debian and GNOME

The look is not a full Ubuntu. Two things set its limits: the rule that
Debian must not be changed, and the fact that GNOME stays Debian's own.

### Limits set by Debian

The script follows Debian's advice known as "Don't break Debian"
(<https://wiki.debian.org/DontBreakDebian>): do not mix in packages of
another distribution.

| Limit                                                                                                                            | What it costs                                                                                                                     |
|----------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------|
| No package source of Ubuntu is added                                                                                             | Ubuntu's files are fetched by the script only, into its own cache. They arrive when you run `--update`, not with Debian's updates |
| No Ubuntu package enters Debian's package system                                                                                 | Ubuntu's files are unpacked and used as files. Ubuntu's programs cannot be had this way (section 9)                               |
| No package of Debian is removed, replaced or upgraded                                                                            | every program stays Debian's, in Debian's version. If an action would change a Debian package, the script refuses it              |
| Nothing is written outside `/usr/local`, the script's cache and its log, except small AppArmor rule files in `/etc` (section 24) | Debian's own session, its themes and its settings stay untouched. The look exists only in the Ubuntu session                      |
| Login screen, boot splash and boot menu stay Debian's                                                                            | you see Ubuntu's look only after logging in (sections 9 and 12)                                                                   |

### Limits set by GNOME

| Limit                                                                      | What it costs                                                                                                                                                                                      |
|----------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| The look's parts work only with the GNOME Shell version they were made for | the Ubuntu release follows Debian's GNOME version. It is not always the newest Ubuntu, and it can be one that Ubuntu no longer supports (section 6)                                                |
| GNOME stays Debian's own build                                             | what Ubuntu adds by changing GNOME's programs is absent: Ubuntu's pages in Settings, its own accent shades, the dark style of GTK 3 applications, the style of the login screen (sections 8 and 9) |
| The session is a Wayland session offered by GNOME's login screen           | no X11 session and no other login screen (section 3)                                                                                                                                               |
| GNOME's own first-run items belong to Debian's GNOME                       | GNOME's welcome window is shown once at the first login to the Ubuntu session, with Debian's name in it                                                                                            |

## 6. Which Ubuntu release is used

The script reads the GNOME Shell version of your Debian and takes the
newest officially released Ubuntu that was built for the same GNOME
version. Releases still in development are never used. The script names
no release itself; it reads them from the release list that Debian
provides.

State on the day this README was written:

| Debian                        | GNOME Shell | Ubuntu release used                               | State of that Ubuntu release                                                                |
|-------------------------------|-------------|---------------------------------------------------|---------------------------------------------------------------------------------------------|
| 13 (current official release) | 48          | 25.04                                             | old: its support by Ubuntu has ended; it receives no more updates, including security fixes |
| next release, in preparation  | 51          | 26.10                                             | supported                                                                                   |
| sid                           | as it moves | the newest official release that matches, or none | –                                                                                           |

On Debian 13 the look comes from Ubuntu 25.04. That release is old and
no longer supported by Ubuntu: its themes, fonts, wallpapers and
extensions will not be updated or fixed. It is used because it is the
newest official Ubuntu release built for the same GNOME version as
Debian 13; a newer one would not work with Debian's GNOME. Debian's own
programs and security updates are not affected by this.

Ubuntu's four extensions are program code that runs inside the desktop
of the Ubuntu session. On an unsupported release this code receives no
fixes either.

The script says so before it asks for your consent, whenever the release
it is about to use is no longer supported.

## 7. What you get

| Feature                                                                                             | Kind    | From Ubuntu's                                                              |
|-----------------------------------------------------------------------------------------------------|---------|----------------------------------------------------------------------------|
| Yaru theme in GTK 3 applications                                                                    | UI      | `yaru-theme-gtk`                                                           |
| Yaru's colours in the text editor's list of colour schemes; not the default, as on Ubuntu           | UI      | `yaru-theme-gtk`                                                           |
| Yaru icons and mouse pointer                                                                        | UI      | `yaru-theme-icon`                                                          |
| Yaru system sounds                                                                                  | UI      | `yaru-theme-sound`                                                         |
| Yaru style of top bar, menus, quick settings and notifications                                      | UI      | `yaru-theme-gnome-shell`                                                   |
| Yaru's own icons in the top bar and the quick settings                                              | UI      | `yaru-theme-gnome-shell`                                                   |
| Ubuntu fonts for interface, titles and monospace text, in Ubuntu's sizes                            | UI      | `fonts-ubuntu`, `ubuntu-settings`                                          |
| The generic font names "sans" and "serif" give the same fonts as on Ubuntu                          | UI      | the font packages that Ubuntu's desktop names and Debian has not installed |
| Ubuntu's wallpapers in the list; the release's default wallpaper on the desktop                     | UI      | wallpaper packages, `ubuntu-settings`                                      |
| Dock on the left with trash and drives; tray icons; desktop icons; window tiling                    | UI + UX | Ubuntu's four extensions                                                   |
| Quick lists of the dock (entries that some applications add to the menu of their icon)              | UX      | Ubuntu's dock                                                              |
| Orange accent colour; hot corner off                                                                | UI + UX | `ubuntu-settings`                                                          |
| Window buttons minimize, maximize, close; middle click on a title bar lowers the window             | UX      | `ubuntu-settings`                                                          |
| Ubuntu's shortcuts for switching applications and windows and for showing the desktop               | UX      | `ubuntu-settings`                                                          |
| Tap to click, edge tiling, dynamic workspaces                                                       | UX      | `ubuntu-settings`                                                          |
| Power button asks; no sleep on mains power                                                          | UX      | `ubuntu-settings`                                                          |
| Arrangement of desktop icons; small icons in the file manager                                       | UX      | `ubuntu-settings`                                                          |
| On the newer release: bug numbers of Debian and Launchpad are links in the terminal's first profile | UX      | Ubuntu's package of the terminal                                           |

The pictures below were taken on the virtual machines of the checks,
in the Ubuntu session with the look's own settings. The last two of
each set show the dark style.

Debian 13 with the look of Ubuntu 25.04:

![Desktop](screenshots/debian-13-desktop.png)
![Applications](screenshots/debian-13-apps.png)
![Quick settings](screenshots/debian-13-quick.png)
![File manager](screenshots/debian-13-files.png)
![Settings](screenshots/debian-13-settings.png)
![Terminal](screenshots/debian-13-terminal.png)
![Desktop, dark style](screenshots/debian-13-desktop-dark.png)
![Quick settings, dark style](screenshots/debian-13-quick-dark.png)

The next Debian release with the look of Ubuntu 26.10:

![Desktop](screenshots/debian-next-desktop.png)
![Applications](screenshots/debian-next-apps.png)
![Quick settings](screenshots/debian-next-quick.png)
![File manager](screenshots/debian-next-files.png)
![Settings](screenshots/debian-next-settings.png)
![Terminal](screenshots/debian-next-terminal.png)
![Desktop, dark style](screenshots/debian-next-desktop-dark.png)
![Quick settings, dark style](screenshots/debian-next-quick-dark.png)

The Ubuntu session was compared with real installations of Ubuntu. The
files of the four extensions, of the Yaru themes, of the fonts and of
the wallpapers are identical to those of the real system (in the
wallpaper slide show the paths are fitted, section 24), and so are
the values of the settings that both systems have, except for the
differences listed in sections 8, 9, 11 and 12.

## 8. What you get in part

| Feature                                                | Kind | What comes                                                                                                                                                                                                                                     | What does not                                                                                                                                                                                                                 |
|--------------------------------------------------------|------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Dark style                                             | UI   | the desktop's own parts (menus, calendar, notifications) and GTK 4 applications; the top bar and the dock are dark in both styles                                                                                                              | GTK 3 applications do not switch to Yaru's dark variant; by hand: section 19                                                                                                                                                  |
| Changing the accent colour                             | UI   | the desktop and GTK 4 applications follow the chosen colour                                                                                                                                                                                    | GTK 3 applications, icons (the folders) and the selection rectangle on the desktop stay orange. Ubuntu's brown accent is not offered; by hand: section 19                                                                     |
| Shades of the accent colours                           | UI   | GNOME's shades                                                                                                                                                                                                                                 | Yaru's own shades. The difference can be seen: Ubuntu's orange is darker and redder                                                                                                                                           |
| Keyboard shortcut that opens the terminal (Ctrl+Alt+T) | UX   | Ubuntu's keys open the terminal                                                                                                                                                                                                                | in Settings the shortcut is listed among the custom shortcuts, where it can be changed or removed. It opens Ubuntu's default terminal when Debian has it installed, otherwise Debian's default terminal                       |
| Pinned applications in the dock                        | UX   | those that Debian has installed under the same name, in Ubuntu's order: on a default installation the file manager, the word processor and the help viewer                                                                                     | snap applications, among them the web browser, the mail program and the application store; Ubuntu's installer                                                                                                                 |
| Applications button of the dock                        | UI   | Ubuntu's dock and button                                                                                                                                                                                                                       | the button shows Debian's logo in place of Ubuntu's: the system is Debian. The icons that Ubuntu's icon set names after the distributor are Debian's logo as well. These are the only files of the look that are not Ubuntu's |
| Terminal colours                                       | UI   | Ubuntu's colours in the terminal's first (default) profile, which is the one a new user gets. On the newer release it is Ubuntu's colour palette; on Debian 13 it is the background and text colour that Ubuntu's theme holds for the terminal | a profile that you add later starts with the terminal's own colours. On Debian 13 the slightly lighter shade of an unfocused window is missing                                                                                |
| Wallpaper list                                         | UI   | Ubuntu's wallpapers, with Ubuntu's default wallpaper set                                                                                                                                                                                       | by decision the list also offers Debian's and GNOME's own wallpapers, which a real Ubuntu does not have                                                                                                                       |
| Fonts for other writing systems                        | UI   | the Noto fonts that Ubuntu's desktop installs, and Ubuntu's order for Chinese, Japanese and Korean                                                                                                                                             | the order that Ubuntu's language tools set for single languages: for Arabic, for example, an application that asks for the generic name "sans" gets Debian's choice                                                           |

## 9. What you do not get

| Feature                                                                             | Kind | Reason                                                                                                                                                                                               |
|-------------------------------------------------------------------------------------|------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Ubuntu's style of the login screen                                                  | UI   | it lives in Ubuntu's GNOME Shell and login manager; the login screen stays Debian's                                                                                                                  |
| "Ubuntu Desktop" page and Ubuntu's other pages in Settings                          | UX   | they live in Ubuntu's Settings program                                                                                                                                                               |
| Ubuntu's switch for volume above 100 % on the sound page; fractional scaling switch | UX   | Ubuntu's Settings and window manager. GNOME's own switch for volume above 100 % is in Settings under Accessibility, Hearing. On Debian 13 the display page offers fractional scales without a switch |
| Sub-pixel font smoothing in programs that do not follow GNOME's settings            | UI   | Ubuntu switches it on in the system's font configuration, which stays Debian's                                                                                                                       |
| Sound at the login screen                                                           | UI   | it is played at the login screen by a program package of Ubuntu's desktop; the login screen stays Debian's                                                                                           |
| Backspace goes back in the file manager                                             | UX   | Ubuntu's file manager                                                                                                                                                                                |
| Progress of a file copy on the icon in the dock                                     | UX   | Ubuntu's file manager reports it to the dock; Debian's does not                                                                                                                                      |
| Icon sizes and names on two lines in the application grid (newer release)           | UI   | Ubuntu's GNOME Shell                                                                                                                                                                                 |
| Shape of the turning circle shown while waiting (newer release)                     | UI   | Ubuntu's GNOME Shell and interface library                                                                                                                                                           |
| Switch "Lock Screen on Suspend"; choice of what closing the lid does                | UX   | Ubuntu's Settings, GNOME Shell and settings service                                                                                                                                                  |
| Switch for a sound at start-up; button for the default sound theme                  | UX   | Ubuntu's Settings and GNOME Shell                                                                                                                                                                    |
| Ubuntu's welcome window, application store and update notices                       | UX   | Ubuntu's own programs and services                                                                                                                                                                   |
| Ubuntu's logo, boot splash and boot menu                                            | UI   | not taken: the system is Debian                                                                                                                                                                      |
| 24-hour clock in English (United States)                                            | UI   | not part of the look: Debian's GNOME shows the clock as the system's language asks, and so does Debian's own session                                                                                 |

## 10. What is taken from Ubuntu

All of these are data packages, except the terminal's package, from
which only data files are read. They are downloaded, verified against
Ubuntu's signed package lists and unpacked. They are never installed
with apt or dpkg, and their install scripts are never run.

| Ubuntu package                                                                                            | What is taken                                             | What it gives                                                  |
|-----------------------------------------------------------------------------------------------------------|-----------------------------------------------------------|----------------------------------------------------------------|
| `ubuntu-session`                                                                                          | session entry, session definition, session drop-in        | the "Ubuntu" session on the login screen                       |
| `gnome-shell-common`                                                                                      | one file: the desktop's mode                              | which extensions and which style the session uses              |
| `ubuntu-settings`                                                                                         | its defaults files                                        | Ubuntu's default values                                        |
| `gnome-settings-daemon-common`                                                                            | one file: the settings list of the settings service       | the keys and the name of the terminal's shortcut               |
| Ubuntu's package of the release's default terminal                                                        | its defaults file and its application entries             | the terminal's colours; the command of the terminal's shortcut |
| `yaru-theme-gtk`, `yaru-theme-icon`, `yaru-theme-sound`, `yaru-theme-gnome-shell`                         | whole packages                                            | the Yaru theme                                                 |
| `fonts-ubuntu`                                                                                            | the fonts and the font configuration file it switches on  | the Ubuntu font families                                       |
| The font packages that Ubuntu's desktop package names and Debian has not installed (today the Noto fonts) | the fonts and the font configuration files they switch on | the same fonts behind the generic names as on Ubuntu           |
| `ubuntu-wallpapers` and the wallpaper package of the release                                              | whole packages                                            | Ubuntu's wallpapers                                            |
| Ubuntu's extension packages                                                                               | four extensions and their settings lists                  | Ubuntu Dock, AppIndicator, Desktop Icons NG, Tiling Assistant  |

Download size: about 250 MB for Ubuntu 25.04 and about 270 MB for
Ubuntu 26.10.

## 11. What is left out on purpose

Snap, Flatpak and Canonical's services are never installed and never
used.

| Left out                                                                                     | Reason                                                                                 |
|----------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------|
| Extensions for snap (`snapd-prompting`, `snapd-search-provider`)                             | snap                                                                                   |
| Extension `myna-shell`                                                                       | a Canonical service                                                                    |
| Extension `web-search-provider`                                                              | it sends searches to a web search service with Ubuntu's partner tag and has no setting |
| Pinned snap applications, Ubuntu's installer                                                 | snap; no such program on Debian                                                        |
| Key servers, search providers with Canonical's tag, update notifier values                   | Canonical's services                                                                   |
| Any value for the screen lock, security or privacy (the files of today's releases hold none) | Debian's values stay                                                                   |
| Values for the login screen; Ubuntu's login logo                                             | the login screen is not touched                                                        |
| `snapd`, application store, Ubuntu Pro client, error reporting, update notifier              | snap and Canonical's services                                                          |
| Every program and library of Ubuntu                                                          | programs are Debian's                                                                  |

## 12. What stays Debian's

| Area                                                                                                 | Reason                               |
|------------------------------------------------------------------------------------------------------|--------------------------------------|
| Every program: desktop, window manager, login screen, Settings, file manager, terminal, applications | programs are never taken from Ubuntu |
| Logos and artwork: boot splash, boot menu, login screen, logo and system name in Settings            | identity of the system               |
| Screen lock delays, privacy, location, key servers                                                   | security                             |
| Which programs are installed                                                                         | packages                             |
| Language, region, clock format, keyboard layout, input methods                                       | system                               |
| Network, updates, drivers, service settings                                                          | system                               |
| Debian's own session with all its settings                                                           | never read or written                |

## 13. What is installed from Debian

These are the only packages the script installs. They come from Debian's
own sources, through Debian's package manager, after you said "yes". The
script records which of them it installed; `--uninstall` removes those
again.

| Debian package                                                                                                                                   | Needed for                         | Installed                                                                 |
|--------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------|---------------------------------------------------------------------------|
| Library packages that Ubuntu's extensions use and Debian lacks (`gir1.2-gnomeautoar-0.1`, `gir1.2-gnomedesktop-3.0`, `gir1.2-dbusmenu-glib-0.4`) | running the extensions             | with your consent at install                                              |
| The terminal that the Ubuntu release has as its default (GNOME Terminal for 25.04, Ptyxis for 26.10), when it is not installed                   | the terminal of the Ubuntu session | only when you answer "yes" to a question of its own; Debian's own package |

Two more Debian packages, `ubuntu-keyring` and `distro-info-data`, are
downloaded into the script's cache and read there. They are not
installed.

## 14. Install

1. Download the file `ulook` from the project's page,
   <https://github.com/b1ack0p/ulook>, with the web browser. A default Debian has no download
   command.
2. Open a terminal.
3. Run the script, giving the path of the downloaded file. It asks for
   your password, because it needs administrator rights:

   ```
   bash Downloads/ulook
   ```

4. Read what the script shows: what it found on this system, the note
   and warning, the Ubuntu release, the packages and their size.
5. Answer `y` to continue. Any other answer ends the run with nothing
   changed.
6. When the script has finished it restarts the machine after a
   countdown of 60 seconds; it says so before the question. Save your
   work first. Enter restarts at
   once; Ctrl-C cancels, and the look is then complete only after you
   restart the machine yourself.
7. On the login screen select your user and log in: for the user who
   installed, "Ubuntu" is now the default session.

Other users of the machine select their user, open the session menu
(the gear button at the lower right) and choose "Ubuntu" once. A user
who is added later starts in Debian's session.

To return to Debian's desktop, choose Debian's session in the session
menu at the next login. The login screen remembers the session chosen
last, and the script does not change it again: neither a repeated
install nor `--update` nor `--reset` sets the default session.

After the installation the script is on the machine as `ulook`. Type the
command as it stands below: it asks for your password once, at the
beginning, through `sudo`. Without it nothing is done. `--help` asks for
nothing.

`sudo ulook` works too where `sudo` looks for commands below
`/usr/local`. Debian 13 does; forky and sid no longer do and answer
"command not found". Versions up to 1.0.8 have to be started there once
as `sudo /usr/local/sbin/ulook --update`.

## 15. Commands

| Command             | What it does                                                                                                 |
|---------------------|--------------------------------------------------------------------------------------------------------------|
| `ulook`             | installs the look; when it is already installed, the same as `--update`                                      |
| `ulook --update`    | repairs the look and updates it from Ubuntu's archive                                                        |
| `ulook --reset`     | does what `--update` does, then returns what the look brought to Ubuntu's defaults, for the user who runs it |
| `ulook --uninstall` | removes everything the script wrote or installed                                                             |
| `ulook --help`      | shows the usage, the steps, what it found on this system and the short disclaimer; changes nothing           |

The script has no other options.

Every command shows the same parts in the same order:

| Part                           | What it shows                                                                                                           |
|--------------------------------|-------------------------------------------------------------------------------------------------------------------------|
| This system                    | distribution, kernel, processor type, GNOME Shell version, kind of session, login screen, whether the look is installed |
| 1. Checking the system         | each condition the script needs, with its result                                                                        |
| 2. Choosing the Ubuntu release | the Ubuntu release the look is taken from, and why                                                                      |
| 3. State of the installed look | what is installed; every missing, damaged or out-of-date item by name                                                   |
| 4. What will be done           | the packages to download, with version and size; the Debian packages to install; then the question                      |
| 5. Downloading and verifying   | each package as it is downloaded and verified                                                                           |
| 6. Building the look           | each part as it is built                                                                                                |
| 7. Applying                    | what differed from a fresh build and was put right; what was written or removed                                         |
| Result                         | the Ubuntu release, the extensions placed, the numbers of downloaded, updated and repaired items                        |

A step that has nothing to do in a command says so. A first install
shows a short note and warning before the first step.

A run that changed the look ends with a restart of the machine. The
script says so before its question:

| Run                          | Restarts                                                                                                                               |
|------------------------------|----------------------------------------------------------------------------------------------------------------------------------------|
| first install                | always                                                                                                                                 |
| `--update`, repeated install | when a file of the look changed or a Debian package was installed; not for a new copy of the script or a repaired download cache alone |
| `--reset`                    | as `--update`, and when a setting was cleared                                                                                          |
| `--uninstall`                | when a look was installed                                                                                                              |
| a run that changed nothing   | only when an earlier change still waits for its restart                                                                                |

The restart follows a countdown of 60 seconds. Enter restarts at once,
Ctrl-C cancels. When the time is up the machine restarts. Without a
terminal nothing is restarted, and the script names the command.
After a cancelled restart every further run offers it again, until the
machine has restarted.

| Exit status   | Meaning                                                                            |
|---------------|------------------------------------------------------------------------------------|
| 0             | done, or nothing to do                                                             |
| 1             | ended on an error; nothing half-done is left                                       |
| 2             | wrong usage                                                                        |
| 3             | consent was not given                                                              |
| 129, 130, 143 | ended by a closed terminal, Ctrl-C or a request to stop; nothing half-done is left |

## 16. Questions the script asks

The script asks only for "yes" or "no". It asks for no data.

| When                                                                                                     | Shown first                                                                                                                                 | Question                                    | On "no"                                                                                                    |
|----------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------|------------------------------------------------------------------------------------------------------------|
| Install                                                                                                  | note and warning; Ubuntu release, with a notice when its support has ended; packages to download and their size; Debian packages to install | Continue?                                   | nothing has changed                                                                                        |
| Install and `--update`, when the release's default terminal is not installed and was not declined before | the terminal's name; that it is Debian's own package                                                                                        | Install this terminal?                      | the run goes on without it and does not ask again; the terminal can be installed later with apt            |
| On Debian 13, at the first install: after the download                                                   | the Debian package of the library for the dock's quick lists (section 13)                                                                   | Continue?                                   | the run ends; nothing has changed                                                                          |
| `--update`, when there are newer Ubuntu packages or missing Debian packages                              | each package with installed and new version; download size                                                                                  | Apply these updates?                        | the installed look stays and is repaired from the cache; when the cache is incomplete, it is left as it is |
| `--update`, when there is a newer script                                                                 | installed and new version; the link                                                                                                         | Download and install it, and go on with it? | the installed script stays                                                                                 |
| Any command, when a needed Debian package cannot be found                                                | the package; that Debian's package lists are refreshed and nothing is upgraded                                                              | Refresh Debian's package lists?             | the run ends; nothing has changed                                                                          |
| `--reset`                                                                                                | the settings to be cleared, with their present values                                                                                       | Clear these settings?                       | nothing has changed                                                                                        |
| `--uninstall`                                                                                            | every path to be removed; the Debian packages to be removed and those that stay; the restart                                                | Remove the look?                            | nothing has changed                                                                                        |

| Rule                 | Behaviour                                                                                                            |
|----------------------|----------------------------------------------------------------------------------------------------------------------|
| Default answer       | "no": pressing Enter alone changes nothing                                                                           |
| No terminal          | no question is asked; the answer counts as "no"                                                                      |
| Answering in advance | not possible; the script always asks                                                                                 |
| Restart              | not a question: the countdown at the end of a run restarts the machine when the time is up, unless Ctrl-C is pressed |

## 17. Update and repair

- Nothing is updated by itself. The script sets up no timer and no hook.
- Run `ulook --update` to get Ubuntu's updates of the look, and
  after an upgrade of Debian that changed GNOME's version.
- Every run rebuilds the look from verified packages. A damaged, missing
  or changed file of the look does not survive a run.
- The run names what it found: a package of its download cache that is
  missing or damaged, a Debian package that is missing, and every file
  of the look that was missing, changed or not its own, each with the
  note that it was put right.
- While something takes time, its line shows "working..."; the result
  then takes its place. The first run on a machine looks at several
  Ubuntu releases to find the one that fits, later runs only at that one
  and at new ones.
- When there is nothing new to download or install, the run asks nothing.
- When a run did not change the look, the machine is not restarted,
  unless an earlier change still waits for its restart.
- When a newer script exists, `--update` says so, shows the link and
  fetches it only on "yes". The newer script then goes on by itself
  with the same command. (Versions up to 1.0.5 end at this point; run
  the command once more.)
- The script does not repair Debian. When Debian's package manager
  reports a broken state of its own, the script stops and says so. When
  another program is installing packages, the script waits for it.

## 18. Upgrading Debian

| Case                                                               | Recommended                                                                                                                                                                            |
|--------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Ordinary upgrades within a Debian release                          | nothing                                                                                                                                                                                |
| Upgrades that change GNOME's major version (sid, the next release) | `ulook --update` afterwards. Until then the Ubuntu session does not start: the login screen comes back. Choose Debian's own session there (the gear button), log in and run the update |
| Upgrade to a new Debian release                                    | `ulook --uninstall` before the upgrade; a new install after it, with the newest script                                                                                                 |

## 19. Settings that have no page in Settings

In Ubuntu these settings are on the "Ubuntu Desktop" page of Settings.
That page is part of Ubuntu's own Settings program and does not come
(section 9). The settings themselves are there, and a command changes
them.

- Run the commands in a terminal inside the Ubuntu session, without
  `sudo`. They change the settings of the Ubuntu session only; in
  Debian's own session they do nothing.
- A change shows at once. No restart is needed.
- The word in **bold** is the value. The lines above each command give
  the values to choose from and Ubuntu's default: the value a real
  Ubuntu has, and the Ubuntu session has until it is changed. The
  defaults were read from the files of Ubuntu 25.04 and of Ubuntu 26.10
  and are the same in both.
- To see the present value, use `gsettings get` with the same two
  names. To return one setting to Ubuntu's value, use `gsettings reset`:

<pre>
gsettings get <b>org.gnome.shell.extensions.dash-to-dock</b> <b>dock-position</b>
gsettings reset <b>org.gnome.shell.extensions.dash-to-dock</b> <b>dock-position</b>
</pre>

`ulook --reset` returns all settings that came with the look to
Ubuntu's values at once (section 20).

### Dock

<pre>
# position on the screen: LEFT, RIGHT, BOTTOM, TOP
# Ubuntu's default: LEFT
gsettings set org.gnome.shell.extensions.dash-to-dock dock-position <b>BOTTOM</b>

# panel mode, the dock reaches from edge to edge: true, false (false centres it)
# Ubuntu's default: true
gsettings set org.gnome.shell.extensions.dash-to-dock extend-height <b>false</b>

# always shown: true, false (false hides the dock when a window needs the space)
# Ubuntu's default: true
gsettings set org.gnome.shell.extensions.dash-to-dock dock-fixed <b>false</b>

# largest icon size: a number of pixels
# Ubuntu's default: 48
gsettings set org.gnome.shell.extensions.dash-to-dock dash-max-icon-size <b>32</b>

# on every screen: true, false (false shows it on one screen)
# Ubuntu's default: false
gsettings set org.gnome.shell.extensions.dash-to-dock multi-monitor <b>true</b>

# wastebasket in the dock: true, false
# Ubuntu's default: true
gsettings set org.gnome.shell.extensions.dash-to-dock show-trash <b>false</b>

# drives and devices in the dock: true, false
# Ubuntu's default: true
gsettings set org.gnome.shell.extensions.dash-to-dock show-mounts <b>false</b>

# of the drives, only those that are opened: true, false
# Ubuntu's default: false
gsettings set org.gnome.shell.extensions.dash-to-dock show-mounts-only-mounted <b>true</b>

# network drives in the dock: true, false
# Ubuntu's default: true
gsettings set org.gnome.shell.extensions.dash-to-dock show-mounts-network <b>false</b>

# applications button at the start of the dock instead of the end: true, false
# Ubuntu's default: false
gsettings set org.gnome.shell.extensions.dash-to-dock show-apps-at-top <b>true</b>

# a click on the icon of a running application: focus-or-appspread, minimize,
# previews, cycle-windows, minimize-or-overview, launch, skip and others
# Ubuntu's default: focus-or-appspread
gsettings set org.gnome.shell.extensions.dash-to-dock click-action <b>minimize</b>
</pre>

All values of one setting are shown by `gsettings range`, with the same
two names.

### Desktop icons

<pre>
# size: tiny, small, standard, large
# Ubuntu's default: standard
gsettings set org.gnome.shell.extensions.ding icon-size <b>small</b>

# corner in which new icons are placed: top-left, top-right, bottom-left, bottom-right
# Ubuntu's default: bottom-right
gsettings set org.gnome.shell.extensions.ding start-corner <b>top-left</b>

# home folder on the desktop: true, false
# Ubuntu's default: true
gsettings set org.gnome.shell.extensions.ding show-home <b>false</b>

# wastebasket on the desktop: true, false
# Ubuntu's default: false
gsettings set org.gnome.shell.extensions.ding show-trash <b>true</b>

# drives on the desktop: true, false
# Ubuntu's default: false
gsettings set org.gnome.shell.extensions.ding show-volumes <b>true</b>
</pre>

### Window tiling

<pre>
# after a window is tiled, offer the other windows for the free half: true, false
# Ubuntu's default: true
gsettings set org.gnome.shell.extensions.tiling-assistant enable-tiling-popup <b>false</b>

# tiled windows are raised together: true, false
# Ubuntu's default: true
gsettings set org.gnome.shell.extensions.tiling-assistant enable-raise-tile-group <b>false</b>
</pre>

### Windows and keyboard

These three have no switch in Debian's Settings either.

<pre>
# window buttons: minimize, maximize, close in any order; what stands
# before the ":" is on the left of the title bar, what stands after it on the right
# Ubuntu's default: ':minimize,maximize,close'
gsettings set org.gnome.desktop.wm.preferences button-layout <b>'close,minimize,maximize:'</b>

# middle click on a title bar: none, lower, minimize, menu, toggle-maximize,
# toggle-maximize-horizontally, toggle-maximize-vertically
# Ubuntu's default: lower
gsettings set org.gnome.desktop.wm.preferences action-middle-click-titlebar <b>none</b>

# Alt+Tab changes between applications instead of windows (all four lines)
# Ubuntu's defaults, in the order of the lines: ['&lt;Alt&gt;Tab'], ['&lt;Shift&gt;&lt;Alt&gt;Tab'],
# ['&lt;Super&gt;Tab'], ['&lt;Shift&gt;&lt;Super&gt;Tab']
gsettings set org.gnome.desktop.wm.keybindings switch-windows <b>"[]"</b>
gsettings set org.gnome.desktop.wm.keybindings switch-windows-backward <b>"[]"</b>
gsettings set org.gnome.desktop.wm.keybindings switch-applications <b>"['&lt;Super&gt;Tab', '&lt;Alt&gt;Tab']"</b>
gsettings set org.gnome.desktop.wm.keybindings switch-applications-backward <b>"['&lt;Shift&gt;&lt;Super&gt;Tab', '&lt;Shift&gt;&lt;Alt&gt;Tab']"</b>
</pre>

### Style and accent colour in GTK 3 applications and icons

Settings changes the style and the accent colour of the desktop and of
GTK 4 applications. GTK 3 applications, the icons (the folders) and the
selection rectangle on the desktop take theirs from the theme and from
the icon set. In Ubuntu the Settings program changes these two
together with the style and the colour; here they stay as they are
(section 8), and two commands change them by hand.

The name is the same in both commands: `Yaru`, then the colour's part,
then `-dark` for the dark style.

| Accent colour in Settings | Light style          | Dark style                |
|---------------------------|----------------------|---------------------------|
| orange                    | `Yaru`               | `Yaru-dark`               |
| blue                      | `Yaru-blue`          | `Yaru-blue-dark`          |
| teal                      | `Yaru-prussiangreen` | `Yaru-prussiangreen-dark` |
| green                     | `Yaru-olive`         | `Yaru-olive-dark`         |
| yellow                    | `Yaru-yellow`        | `Yaru-yellow-dark`        |
| red                       | `Yaru-red`           | `Yaru-red-dark`           |
| pink                      | `Yaru-magenta`       | `Yaru-magenta-dark`       |
| purple                    | `Yaru-purple`        | `Yaru-purple-dark`        |
| slate                     | `Yaru-sage`          | `Yaru-sage-dark`          |

<pre>
# theme of GTK 3 applications, and the selection rectangle on the desktop
# Ubuntu's default: Yaru
gsettings set org.gnome.desktop.interface gtk-theme <b>Yaru-blue-dark</b>

# icons: the colour of the folders
# Ubuntu's default: Yaru
gsettings set org.gnome.desktop.interface icon-theme <b>Yaru-blue-dark</b>

# back to Ubuntu's default for both: orange, light style
gsettings reset org.gnome.desktop.interface gtk-theme
gsettings reset org.gnome.desktop.interface icon-theme
</pre>

GTK 4 applications and the desktop need no command of their own: they
follow the style and the accent colour chosen in Settings, under
Appearance. The same two can be set by command, so that one colour and
style is set everywhere in four lines:

<pre>
# style: default (light), prefer-dark
# Ubuntu's default: default
gsettings set org.gnome.desktop.interface color-scheme <b>prefer-dark</b>

# accent colour: the names in the first column of the table
# Ubuntu's default: orange
gsettings set org.gnome.desktop.interface accent-color <b>blue</b>

gsettings set org.gnome.desktop.interface gtk-theme <b>Yaru-blue-dark</b>
gsettings set org.gnome.desktop.interface icon-theme <b>Yaru-blue-dark</b>
</pre>

- The two do not follow a later change in Settings: after another
  style or colour is chosen there, run the commands again with the new
  name.
- If something keeps the old colour, close and open the application,
  or log out and in.
- The names are those of the Ubuntu release in use. They are the
  folders listed by `ls /usr/local/share/ulook/share/themes`.

### The extensions' own settings windows

Each of the four extensions has a settings window of its own, with
every setting it has:

```
gnome-extensions prefs ubuntu-dock@ubuntu.com
gnome-extensions prefs ding@rastersoft.com
gnome-extensions prefs tiling-assistant@ubuntu.com
gnome-extensions prefs ubuntu-appindicators@ubuntu.com
```

Everything else (style, accent colour, wallpaper, power, screen lock,
touchpad, sound) is changed in Settings, as on Debian.

## 20. Reset

- `--reset` first does everything `--update` does.
- Then it returns what the look brought to the state of the first
  install, for the user who runs the command: every setting that
  Ubuntu's files give a value, and all settings of the four
  extensions. Each shows Ubuntu's default again: wallpaper, theme,
  icons, fonts, window buttons, dock, pinned applications, terminal
  colours.
- Nothing else is touched. Settings that did not come with the look
  stay as they are: keyboard layouts, language, the records of the
  software centre, the order of the applications, the choice of light
  or dark style.
- Which settings came with the look is read from the look's own files
  at the reset. The script holds no list of them.
- Ubuntu's files also give a value to a few settings of the touchpad,
  of the power button and of sleep; these return to Ubuntu's value too.
- Keyboard shortcuts you added yourself stay. The look's own shortcut,
  the one that opens the terminal, returns to its first state.
- The values to be cleared are shown before the question.
- Apart from the look's own files, which the first step repairs and
  updates as `--update` does, no file is touched: your own files stay
  as they are. Debian's own settings are not read or written.

|--------------------------------------|-----------------------------|---------|
|--------------------------------------|-----------------------------|---------|
| The look                             | stays, repaired and updated | removed |
| Settings that came with the look     | cleared                     | deleted |
| Other settings of the Ubuntu session | stay                        | deleted |
| Debian packages the script installed | stay                        | removed |

## 21. Uninstall

| Removed                                                         | Detail                                                                                                                                           |
|-----------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------|
| Session entry                                                   | first, so that the session is no longer offered                                                                                                  |
| The look's folder                                               | Ubuntu's themes, icons, fonts, wallpapers and extensions                                                                                         |
| Session drop-in, the script's own copy, the AppArmor rule files | every path the script wrote                                                                                                                      |
| Cache and log                                                   |                                                                                                                                                  |
| Debian packages the script installed                            | only those it installed itself. A package that was there before, or whose removal would remove anything else, stays and is named                 |
| Settings of the Ubuntu session                                  | for the user who runs the command                                                                                                                |
| Default session                                                 | for the user who installed: when the login screen still remembers "Ubuntu" for that user, what it remembered before the installation is put back |

Afterwards the machine is as it was before the installation: Debian's
session, settings and look are unchanged, because they were never
touched. Your files and your own installations are never touched.
Uninstall works without a network connection. When Debian's package
manager is in use or broken, it ends before the question and changes
nothing (section 28). For any other user whose
last session was "Ubuntu", the login screen goes back to Debian's
session by itself.

## 22. What the script writes

| Path                                                                   | Content                                                                                                                                                                                               |
|------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `/usr/local/share/ulook/`                                              | the look: Ubuntu's files, the generated files, the script's records                                                                                                                                   |
| `/usr/local/share/ulook.new/`, `/usr/local/share/ulook.old/`           | only while the script runs: the look being built, and the earlier look during the switch. After a run that was cut off, the first one stays with the record of the Debian packages until the next run |
| `/usr/local/share/wayland-sessions/ubuntu.desktop`                     | the session entry of the login screen                                                                                                                                                                 |
| `/usr/local/lib/systemd/user/gnome-session@ubuntu.target.d/`           | Ubuntu's session drop-in                                                                                                                                                                              |
| `/usr/local/bin/ulook`                                                 | a copy of the script                                                                                                                                                                                  |
| `/var/cache/ulook/`                                                    | the downloaded packages and package lists; while the script runs also the unpacked packages                                                                                                           |
| `/var/log/ulook.log`                                                   | record of the last run; readable by the administrator only                                                                                                                                            |
| `/run/ulook.restart`                                                   | notes that a change waits for a restart; an empty file, gone with the restart                                                                                                                         |
| `/run/lock/ulook.lock`                                                 | keeps a second run from starting; an empty file that stays until uninstall or the next start of the machine                                                                                           |
| `.config/dconf/ulook` in a user's home folder                          | the settings of the Ubuntu session. It is created by the system's settings service at the first login to the Ubuntu session, beside Debian's own settings                                             |
| The login screen's record of the last session of the user who installs | set to "Ubuntu" by the first install, through the system's accounts service; put back by uninstall. No file is written by the script for it                                                           |

Nothing is written to `/usr` outside `/usr/local`. In `/etc` the script
writes only its AppArmor rule files (section 24), and only where
AppArmor is installed: `/etc/apparmor.d/abstractions/<part>.d/ulook`.

## 23. What the script never does

- It never writes to `/usr` outside `/usr/local`, or to `/etc`, with
  one exception: its AppArmor rule files (section 24).
- It never edits, replaces or removes a file of Debian's.
- It never adds a package source or registers an Ubuntu package in
  Debian's package system.
- It never runs a script taken from an Ubuntu package.
- It never removes, replaces, repairs or upgrades a package of Debian's.
- It never removes a Debian package it did not install itself.
- It never installs snap, Flatpak or anything for a Canonical service.
- It never reads or writes Debian's own settings of a user.
- It never changes the settings of the Ubuntu session, except in
  `--reset` and `--uninstall`.
- It never changes what the login screen remembers for a user, with
  one exception: the first install makes "Ubuntu" the default session
  of the user who installs, and uninstall puts back what was there.
- It never overwrites a file or folder it did not write.
- It never runs by itself and leaves no process running.
- It never downloads, installs or removes anything without consent.
- It never asks for anything but "yes" or "no", and it sends no data.

## 24. Exceptions to the project's rules

The project follows a few rules. Two of them have no exception: Debian
is not broken (sections 5 and 23), and no snap, Flatpak or Canonical
service is installed or used (section 11). The others gave way in the
places below, each to bring a part of Ubuntu's look that could not come
otherwise. What an exception writes stays in the look's folder and in
the Ubuntu session, and Debian's own session never sees it; only the
AppArmor rule files are read by the whole system.

| Rule                                                                                 | Exception                                                                                                                                                                                                                                                                                                                                | Why                                                                                  |
|--------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------|
| Ubuntu's files are used as they are                                                  | In copies of a few of Ubuntu's files a path is fitted to the look's folder: the session entry, the desktop's mode, the wallpaper lists and the slide show they name, the default values that name a file, and the configuration files of Ubuntu's font packages. In the desktop's mode, what Debian's GNOME Shell cannot load is removed | Ubuntu's files name paths in `/usr/share`, where the script does not write           |
| Nothing is written for this project to complete the look                             | The terminal's colours: they are read from Ubuntu's files and written as default values of the first profile of Debian's terminal (section 8)                                                                                                                                                                                            | Ubuntu sets them inside its own terminal program                                     |
| The same                                                                             | The terminal's shortcut: Ubuntu's keys and the shortcut's name are read from Ubuntu's files and written as one default entry in the list of custom shortcuts (section 8)                                                                                                                                                                 | in Ubuntu the shortcut is part of its settings service, which Debian's does not have |
| A part that Ubuntu's files cannot supply is missing, and nothing is put in its place | Debian's logo stands where the look's icons carry Ubuntu's logo: on the dock's applications button and in the icons named after the distributor                                                                                                                                                                                          | the system is Debian                                                                 |
| The script names no release of Debian or Ubuntu                                      | It holds one number: that of the oldest supported Debian release                                                                                                                                                                                                                                                                         | it must refuse an older Debian                                                       |
| The script follows Ubuntu's files and assumes nothing about them                     | The four extensions are taken by name                                                                                                                                                                                                                                                                                                    | a later Ubuntu release may add extensions for snap or for Canonical's services       |
| Every question has the default answer "no" (section 16)                              | The countdown before the restart is not such a question: when the 60 seconds are over, the machine restarts. Ctrl-C cancels it                                                                                                                                                                                                           | the changes take effect only after a restart                                         |
| The script never changes what the login screen remembers for a user (section 23)     | The first install makes "Ubuntu" the default session of the user who installs; uninstall puts back what was there                                                                                                                                                                                                                        | the look should be in use after the installation without a further step              |
| Nothing is written to `/etc` (section 23)                                            | AppArmor rule files: programs that Debian confines with AppArmor may otherwise not read the look's folder and are drawn without the theme. The rules let all such programs read the look's folder and use the settings of the Ubuntu session, name none, and are removed by uninstall                                                    | AppArmor reads rules from `/etc` only                                                |

Where the look differs from a real Ubuntu on purpose, without a rule
being set aside, is listed in sections 8, 9, 11 and 12. The full list,
with the decisions, is in `docs/11-exceptions.md`.

## 25. Network addresses the script contacts

| Address                                                                                                                 | What is read                                                                                        |
|-------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------|
| Ubuntu's package archive: `archive.ubuntu.com`, and `old-releases.ubuntu.com` for releases that are no longer supported | the signed package lists and the packages of section 10                                             |
| Debian's own package sources, as set up on the machine                                                                  | the two packages of section 13 that are read from the cache, and the packages installed from Debian |
| The project's repository, through `raw.githubusercontent.com`                                                           | one version number, to tell whether a newer script exists; the newer script itself, only on "yes"   |

Nothing is sent to any of them beyond the requests themselves.

A proxy that is set for Debian's package manager is used for all of them.

## 26. Limits to know

| Limit                                                                                                                                                                                             | Reason                                                                                               |
|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------|
| Settings are not shared between Debian's session and the Ubuntu session. Keyboard layout, pinned applications and every other personal setting start from Ubuntu's defaults in the Ubuntu session | the two sessions have separate settings, so that Ubuntu's extensions cannot change Debian's session  |
| The home folder is shared by both sessions                                                                                                                                                        | one home folder per user                                                                             |
| "Ubuntu" is the default session only for the user who installed. Other users choose it once in the session menu, and a user added later starts in Debian's session                                | the script writes the login screen's record of the installing user only                              |
| `--reset` and `--uninstall` act on the settings of the user who runs them. The Ubuntu session's settings of other users stay in their home folders                                                | the script touches the home folder of the calling user only                                          |
| After an upgrade of Debian the look can be out of date until `--update` is run, and longer when no official Ubuntu release matches the new GNOME yet                                              | the script does not hook into Debian's package manager                                               |
| The desktop uses somewhat more memory in the Ubuntu session (measured: about 350 to 440 MB against 285 to 360 MB in Debian's session)                                                             | four extensions run in it                                                                            |
| GNOME's welcome window appears once at the first login to the Ubuntu session                                                                                                                      | it belongs to Debian's GNOME                                                                         |
| A GTK program started from a terminal in the Ubuntu session writes one line, "Adding GResources overlay", to the terminal                                                                         | this is how Yaru's icons reach the top bar and the quick settings; the line is a notice, not a fault |

## 27. Known issue on Debian 13: the login screen after a failed start

If the Ubuntu session cannot start, the login screen of Debian 13 stops
accepting logins: you choose your user, and nothing happens.

This is a fault in the login manager of Debian 13, not in the look. It
shows whenever a session ends before it has fully started. Later Debian
releases are not affected.

ulook checks the look before it offers the Ubuntu session, so a fresh
installation does not run into this. It can happen if files of the look
are damaged or removed afterwards.

What to do:

1. Restart the machine.
2. On the login screen, select your user, open the session menu (the
   gear button) and choose Debian's own session, "GNOME".
3. Log in and run `ulook --update`. It rebuilds the look.

Nothing is lost: no file, no setting, and nothing of Debian is changed.

## 28. Problems

- The record of the last run is in `/var/log/ulook.log`. Read it with
  `sudo cat /var/log/ulook.log`.
- To get back to Debian's desktop, choose Debian's session on the login
  screen. If the login screen no longer answers after a failed start of
  the Ubuntu session, restart the machine first (section 27).
- To repair the look, run `ulook --update`.
- If the power failed during an installation, run the same command
  again. If the script then says that Debian's package manager reports
  a broken state, repair that first with `sudo dpkg --configure -a` and
  `sudo apt --fix-broken install`.
- To remove it, run `ulook --uninstall`.
- Report problems to this project only, on the project's page. Do not
  include personal data in a report; the log holds none of your
  settings.

## 29. Licence

The script is released under the MIT licence.

Ubuntu's files are not part of this project and are not distributed by
it. They are downloaded from Ubuntu's archive to your machine and keep
their own licences.
