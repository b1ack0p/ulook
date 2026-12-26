# ulook 1.0.13 — 8. Notices

Index: [README.md](README.md). State: Decided (D35).

The notices below are part of the product. They appear in the project's
README, in the header of the script and in the output of the script.

## 8.1 Where each notice appears

| Notice | README | Script header | `--help` | Start of a first install | Summary |
|---|---|---|---|---|---|
| Disclaimer (8.2) | full text, near the top | short form | short form | short form | – |
| Release notice (8.3) | table | – | – | one line | one line |
| What is not delivered (8.4) | full list | – | – | – | pointer to the README |
| Known issue on Debian 13 (8.5) | full text, in a section of its own | – | – | – | – |

At a first install the short form is shown before the first question
of the run, and the release notice, where it applies, directly before
the request for consent, so that continuing means having seen both
(D45; 06-algorithm 6.14).

## 8.2 Disclaimer

Full text for the README:

> **Disclaimer**
>
> ulook is an independent, unofficial project. It is not
> affiliated with, endorsed by or supported by Canonical, Ubuntu, the
> Debian project or the GNOME project. Ubuntu and Canonical are
> trademarks of Canonical Ltd.; Debian is a trademark of Software in the
> Public Interest, Inc.; GNOME is a trademark of the GNOME Foundation.
>
> The script changes how a Debian desktop looks and behaves. It is
> provided as it is, without warranty of any kind. Use it at your own
> risk. Read what it does before running it, and keep a backup of
> anything you cannot afford to lose.
>
> The result is not Ubuntu. It is Debian with Ubuntu's look in a
> separate session. Debian's programs, security and updates are
> unchanged; Ubuntu's own programs, services and support are not part of
> it. Parts of Ubuntu's look that exist only in Ubuntu's own programs
> are missing; they are listed in this README.
>
> The project distributes no file of Ubuntu's. The script downloads
> Ubuntu's packages from Ubuntu's official archive to the machine it
> runs on; those files remain under their own licences.
>
> Neither Debian nor Ubuntu can help with problems caused by this
> script. Report them to this project only.

Short form for the script:

> Note: ulook is an unofficial project, not affiliated with Canonical,
> Ubuntu, Debian or GNOME.
> Warning: it comes without warranty; you use it at your own risk.
> More: <https://github.com/b1ack0p/ulook>

## 8.3 Release notice

The Ubuntu release that is used follows from the GNOME version of the
Debian in use (D10). It can be a release that Ubuntu no longer
supports. Rule 6 requires this to be said plainly.

README table. The README is the only place where releases are named,
as a dated statement of fact for the reader. The script names none
(rule 4.2); what it shows is read at run time.

| Debian | GNOME Shell | Ubuntu release used | State of that Ubuntu release |
|---|---|---|---|
| 13 (current official release) | 48 | 25.04 | old: its support by Ubuntu has ended; it receives no more updates, including security fixes |
| next release, in preparation | 51 | 26.10 | supported |
| sid | as it moves | the newest official release that matches, or none | – |

README text under the table:

> On Debian 13 the look comes from Ubuntu 25.04. That release is old
> and no longer supported by Ubuntu: its themes, fonts, wallpapers and
> extensions will not be updated or fixed. It is used because it is the
> newest official Ubuntu release built for the same GNOME version as
> Debian 13; a newer one would not work with Debian's GNOME. Debian's
> own programs and security updates are not affected by this.
>
> Ubuntu's four extensions are program code that runs inside the
> desktop of the Ubuntu session. On an unsupported release this code
> receives no fixes either.

Lines shown by the script, with the values read at run time:

> This Debian runs GNOME Shell `<major version>`. The look is taken
> from Ubuntu `<version>` (`<series>`), the newest official Ubuntu
> release built on the same GNOME Shell.
>
> Note: Ubuntu's support for this release ended on `<date>`.

The note is shown only when the release list (D28) gives an end-of-support
date that has passed.

## 8.4 What is not delivered

The README carries the full list (its sections 8 and 9). The script's
summary names the parts it left out in this run and points to the
README for the rest.

## 8.5 Known issue on Debian 13

Decided by D70. Observed on a clean Debian 13 and traced in the login
manager's own log (07-verification 7.7, finding 6). Text for the
README:

> **Known issue on Debian 13: the login screen after a failed start**
>
> If the Ubuntu session cannot start, the login screen of Debian 13
> stops accepting logins: you choose your user, and nothing happens.
>
> This is a fault in the login manager of Debian 13, not in the look.
> It shows whenever a session ends before it has fully started. Later
> Debian releases are not affected.
>
> ulook checks the look before it offers the Ubuntu session, so a fresh
> installation does not run into this. It can happen if files of the
> look are damaged or removed afterwards.
>
> What to do:
>
> 1. Restart the machine.
> 2. On the login screen, select your user, open the session menu
>    (the gear button) and choose Debian's own session.
> 3. Log in and run the update command. It rebuilds the look.
>
> Nothing is lost: no file, no setting, and nothing of Debian is
> changed.

The session's and the command's names are filled in from the script
when the README is written. The text is kept until Debian 13 is no
longer supported or its login manager is corrected.
