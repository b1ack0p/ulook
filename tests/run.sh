#!/bin/bash
# Automatic tests of ulook: no Debian, no network, no file of Ubuntu's.
# Usage: tests/run.sh

set -uo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
SCRIPT=$HERE/../ulook
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
PASS=0
FAIL=0

# Records one result.
check() {
  if [[ $2 == "$3" ]]; then
    PASS=$((PASS + 1))
  else
    FAIL=$((FAIL + 1))
    printf 'FAIL %s\n  expected: %s\n  got:      %s\n' "$1" "$3" "$2"
  fi
}

# Runs a function of the script in a subshell with the test's paths.
call() {
  (
    # shellcheck disable=SC1090
    source "$SCRIPT"
    LOOK=$T/look STAGE=$T/look.new OLD=$T/look.old CACHE=$T/cache LOG=$T/log RESTART_MARK=$T/restart-mark
    OWN_DIRS=("$LOOK" "$STAGE" "$OLD" "$CACHE")
    SYS_SHARE=$T/sys DATA_DIRS=$T/local:$T/sys SYS_SHELL_DIR=$T/sys/gnome-shell
    OS_RELEASE=$T/os-release APPARMOR_DIR=$T/apparmor
    "$@"
  )
}

# Runs a piece of code with the script's functions and the test's paths.
run() { call eval "$1"; }

# ------------------------------------------------------------------ form

bash -n "$SCRIPT"
check "syntax" "$?" 0
if command -v shellcheck >/dev/null; then
  shellcheck -s bash "$SCRIPT" >/dev/null
  check "static analysis" "$?" 0
fi
check "one function per name" "$(grep -oE '^[a-z_]+\(\)' "$SCRIPT" | sort | uniq -d | wc -l)" 0
check "every function has a one-line comment" \
  "$(awk '/^[a-z_]+\(\) / && prev !~ /^# / {n++} {prev=$0} END{print n+0}' "$SCRIPT")" 0
check "no tab characters" "$(grep -c $'\t' "$SCRIPT")" 0
check "no release name of Ubuntu or Debian" \
  "$(grep -ciwE 'plucky|questing|resolute|stonking|noble|oracular|trixie|forky|bookworm|duke' "$SCRIPT")" 0
check "no version number of a release except the oldest Debian" \
  "$(grep -vE '^( *#|VERSION=)' "$SCRIPT" | grep -cE '\b(2[0-9]\.(04|10)|1[0-9])\b')" 1
check "stands alone: no document, rule or decision of the project is named" \
  "$(grep -cE '\b[CDF][0-9]+\b|\b[Rr]ule [0-9]|README|[a-z]\.md\b|\bdocs/' "$SCRIPT")" 0
check "no colour code" "$(grep -ciE '#[0-9a-f]{6}\b' "$SCRIPT")" 0
check "no theme, font or palette name as a value" \
  "$(grep -ciE "(=|')(yaru|ubuntu sans|adwaita)" "$SCRIPT")" 0
check "no home folder, no address of a person" "$(grep -cE '/home/|@[a-z0-9-]+\.(com|org|net)\b' "$SCRIPT")" 2
check "no snap, no Flatpak installed" "$(grep -ciE 'snap install|flatpak install|snapd' "$SCRIPT")" 0
check "never installs with the private apt" "$(grep -cE 'papt apt-get (install|upgrade)' "$SCRIPT")" 0
check "no path below /etc is written by name: the one folder there comes from a table" "$(grep -cE '(>|install|cp|mkdir|ln|touch)[^|]* /etc/' "$SCRIPT")" 0

# -------------------------------------------------------------- commands

"$SCRIPT" --help >/dev/null
check "--help ends with 0" "$?" 0
"$SCRIPT" --nonsense >/dev/null 2>&1
check "unknown command ends with 2" "$?" 2
"$SCRIPT" --update --reset >/dev/null 2>&1
check "two commands end with 2" "$?" 2
if ((EUID != 0)); then
  # A stand-in for sudo: the tests never ask for administrator rights.
  mkdir -p "$T/fake" "$T/bare"
  printf '#!/bin/bash\necho "sudo $*"\n' >"$T/fake/sudo"
  chmod 755 "$T/fake/sudo"
  for tool in bash date dirname; do ln -s "$(command -v "$tool")" "$T/bare/$tool"; done
  check "rights: the script starts itself again through sudo, by its full path" \
    "$(PATH=$T/fake:$PATH "$SCRIPT")|$(PATH=$T/fake:$PATH "$SCRIPT" --update)" \
    "sudo -- bash $(realpath "$SCRIPT")|sudo -- bash $(realpath "$SCRIPT") --update"
  check "rights: --help does not ask for them" "$(PATH=$T/fake:$PATH "$SCRIPT" --help | grep -c '^sudo ')" 0
  check "rights: without sudo the run ends with 1 and says why" \
    "$(PATH=$T/bare "$SCRIPT" --uninstall 2>&1 | grep -c 'sudo was not found') $(PATH=$T/bare "$SCRIPT" --uninstall >/dev/null 2>&1; echo $?)" "1 1"
fi
check "help shows the disclaimer" "$("$SCRIPT" --help | grep -c 'not affiliated')" 1

# ---------------------------------------------------------------- consent

check "no terminal counts as no" "$(call ask "Question?" </dev/null >/dev/null 2>&1; echo $?)" 1
check "without consent the run ends with 3" \
  "$(call need_consent "Question?" </dev/null >/dev/null 2>&1; echo $?)" 3
if command -v script >/dev/null; then
  answer() { printf '%s\n' "$1" | script -qec "bash -c 'source $SCRIPT; ask Question && echo YES || echo NO'" /dev/null | tr -d '\r' | tail -n 1 | grep -oE '(YES|NO)$'; }
  check "y is yes" "$(answer y)" YES
  check "yes is yes" "$(answer yes)" YES
  check "Enter alone is no" "$(answer '')" NO
  check "n is no" "$(answer n)" NO
  check "anything else is no" "$(answer maybe)" NO
fi

# ---------------------------------------------------------------- release

cat >"$T/releases.csv" <<'EOF'
version,codename,series,created,release,eol,eol-server
1.04,Alpha Animal,alpha,2000-01-01,2000-04-01,2001-01-01,2001-01-01
1.10 LTS,Beta Bird,beta,2000-04-01,2000-10-01,2999-01-01,2999-01-01
2.04,Gamma Goat,gamma,2000-10-01,2999-04-01,2999-12-31,2999-12-31
EOF
check "releases: newest released first, future ones left out" \
  "$(call released_series "$T/releases.csv" | cut -f2 | tr '\n' ' ')" "beta alpha "
check "releases: version with a space stays whole" \
  "$(call released_series "$T/releases.csv" | head -n 1 | cut -f3)" "1.10 LTS"
check "major version" "$(call major_of 48.7-0+deb13u2)" 48
check "major version with epoch" "$(call major_of 1:51.0-2ubuntu3)" 51
check "major version of a pre-release" "$(call major_of 52~beta-1)" 52

# ---------------------------------------------------------------- system

os() { printf '%s\n' "$@" >"$T/os-release"; call check_debian >/dev/null 2>&1; echo $?; }
check "oldest supported Debian is accepted" "$(os 'ID=debian' 'VERSION_ID="13"')" 0
check "a later Debian is accepted" "$(os 'ID=debian' 'VERSION_ID="14"')" 0
check "a Debian without a number is accepted" "$(os 'ID=debian')" 0
check "an older Debian is refused" "$(os 'ID=debian' 'VERSION_ID="12"')" 1
check "a derived system is refused" "$(os 'ID=other' 'ID_LIKE=debian' 'VERSION_ID="99"')" 1

mkdir -p "$T/foreign"
check "a foreign folder is never taken over" "$(call make_own "$T/foreign" >/dev/null 2>&1; echo $?)" 1
call make_own "$T/own"
check "an own folder carries the marker" "$(call is_own "$T/own"; echo $?)" 0
call remove_own "$T/foreign"
check "a foreign folder is never removed" "$([[ -d $T/foreign ]]; echo $?)" 0
call remove_own "$T/own"
check "an own folder is removed" "$([[ -d $T/own ]]; echo $?)" 1

# --------------------------------------------------------------- defaults

cat >"$T/10_sample.gschema.override" <<'EOF'
# comment
[org.sample.a]
plain = 'plain'
both = 'plain'

[org.sample.a:second]
both = 'second'
three = 'second'

[org.sample.a:first]
three = 'first'

[org.sample.a:other-desktop]
plain = 'other'
gone = 'other'
EOF
cat >"$T/20_later.gschema.override" <<'EOF'
[org.sample.a]
plain = 'later'
EOF
over() { run 'DESKTOP_NAMES="first;second"; read_overrides "$T/10_sample.gschema.override" "$T/20_later.gschema.override"' | awk -F'\t' -v k="$1" '$2==k{print $3}'; }
check "defaults: a later file wins" "$(over plain)" "'later'"
check "defaults: a section of the session's desktop wins over a plain one" "$(over both)" "'second'"
check "defaults: the first desktop name wins" "$(over three)" "'first'"
check "defaults: sections of other desktops are dropped" "$(over gone)" ""

mkdir -p "$T/look.new/share/glib-2.0/schemas" "$T/look.new/dconf/defaults.d" "$T/cache/unpack/set"
cat >"$T/look.new/share/glib-2.0/schemas/org.sample.term.gschema.xml" <<'EOF'
<schemalist>
  <schema id="org.sample.term" path="/org/sample/term/">
    <key name="profile-uuids" type="as"><default>[]</default></key>
    <key name="default-profile-uuid" type="s"><default>''</default></key>
  </schema>
  <schema id="org.sample.term.Profile">
    <key name="shade" type="s"><default>'plain'</default></key>
  </schema>
  <schema id="org.sample.loose.Profile">
    <key name="shade" type="s"><default>'plain'</default></key>
  </schema>
  <schema id="org.sample.look" path="/org/sample/look/">
    <key name="gtk-theme" type="s"><default>'plain'</default></key>
  </schema>
  <schema id="org.sample.list" path="/org/sample/list/">
    <key name="default" type="s"><default>'abc'</default></key>
  </schema>
  <schema id="org.sample.keys" path="/org/sample/keys/">
    <key name="custom-keybindings" type="as"><default>[]</default></key>
  </schema>
  <schema id="org.sample.keys.custom-keybinding">
    <key name="name" type="s"><default>''</default></key>
    <key name="command" type="s"><default>''</default></key>
    <key name="binding" type="s"><default>''</default></key>
  </schema>
  <schema id="org.sample.defterm" path="/org/sample/defterm/">
    <key name="exec" type="s"><default>'sample-default'</default></key>
  </schema>
  <schema id="org.sample.prof">
    <key name="use-theme-colors" type="b"><default>true</default></key>
    <key name="background-color" type="s"><default>'plain'</default></key>
    <key name="foreground-color" type="s"><default>'plain'</default></key>
  </schema>
</schemalist>
EOF
cat >"$T/cache/unpack/set/10_term.gschema.override" <<'EOF'
[org.sample.term.Profile]
shade = 'sample'
absent = 'sample'

[org.sample.loose.Profile]
shade = 'sample'

[org.sample.look]
gtk-theme = "sample"
EOF
mkdir -p "$T/cache/unpack/daemon$T/sys/glib-2.0/schemas" "$T/cache/unpack/termpkg$T/sys/applications"
cat >"$T/cache/unpack/daemon$T/sys/glib-2.0/schemas/org.sample.keys.gschema.xml" <<'EOF'
<schemalist>
  <schema id="org.sample.keys.deprecated">
    <key name="terminal" type="s">
      <default>'wrong'</default>
      <summary>Wrong</summary>
    </key>
  </schema>
  <schema id="org.sample.keys">
    <key name="other" type="as">
      <default>['wrong']</default>
      <summary>Wrong</summary>
    </key>
    <key name="terminal" type="as">
      <default>['&lt;Primary&gt;&lt;Alt&gt;t']</default>
      <summary>Launch terminal</summary>
    </key>
  </schema>
</schemalist>
EOF
printf '[Desktop Entry]\nCategories=System;TerminalEmulator;\nExec=wrong --preferences\nNoDisplay=true\n' \
  >"$T/cache/unpack/termpkg$T/sys/applications/a.desktop"
printf '[Desktop Entry]\nExec=sample-term %%U\nCategories=System;TerminalEmulator;\n[Desktop Action new]\nExec=wrong\n' \
  >"$T/cache/unpack/termpkg$T/sys/applications/b.desktop"
mkdir -p "$T/look.new/share/themes/sample/gtk-3.0"
cat >"$T/look.new/share/themes/sample/gtk-3.0/gtk.css" <<'EOF'
other-window .terminal-screen {
  background-color: wrong;
  color: wrong; }
terminal-window .terminal-screen {
  background-color: #ABC;
  color: white; }
  terminal-window .terminal-screen:backdrop {
    background-color: wrong; }
EOF
if glib-compile-schemas "$T/look.new/share/glib-2.0/schemas" 2>/dev/null && command -v gsettings dconf >/dev/null; then
  KEYS='PKG_DAEMON=daemon KEYS_SCHEMA=org.sample.keys KEYS_ITEM=org.sample.keys.custom-keybinding DEFAULT_TERM=org.sample.defterm'
  DEFAULTS='DESKTOP_NAMES=first PKG_SETTINGS=set EXT_PKGS=() TERM_LIST=org.sample.list TERM_PROFILE=org.sample.prof'
  shortcut() {
    run "$DEFAULTS $KEYS $1; make_defaults"
    dconf compile "$T/look.new/dconf/short" "$T/look.new/dconf/defaults.d"
    printf 'user-db:test\nfile-db:%s\n' "$T/look.new/dconf/short" >"$T/look.new/dconf/shorttest"
    for k in custom-keybindings custom-keybindings/ulook/name custom-keybindings/ulook/command \
      custom-keybindings/ulook/binding; do
      DCONF_PROFILE=$T/look.new/dconf/shorttest XDG_CONFIG_HOME=$T/config dconf read "/org/sample/keys/$k"
    done | tr '\n' ' '
  }
  check "shortcut: Ubuntu's keys and name, with the command of Ubuntu's terminal when Debian has it" \
    "$(shortcut 'TERMINAL=termpkg DEBS=(termpkg)')" \
    "['/org/sample/keys/custom-keybindings/ulook/'] 'Launch terminal' 'sample-term' '<Primary><Alt>t' "
  check "shortcut: without Ubuntu's terminal, the command of Debian's default terminal" \
    "$(shortcut 'TERMINAL=termpkg DEBS=()')" \
    "['/org/sample/keys/custom-keybindings/ulook/'] 'Launch terminal' 'sample-default' '<Primary><Alt>t' "
  check "shortcut: a daemon that has the key itself gets nothing" \
    "$(shortcut 'TERMINAL= KEYS_TERMINAL=custom-keybindings')" ""
  check "shortcut: without Ubuntu's file nothing is written" "$(shortcut 'TERMINAL= PKG_DAEMON=absent')" ""
  run "$DEFAULTS $KEYS TERMINAL=; make_defaults"
  D=$T/look.new/dconf
  dconf compile "$D/defaults" "$D/defaults.d"
  printf 'user-db:test\nfile-db:%s\n' "$D/defaults" >"$D/test"
  ID=$(DCONF_PROFILE=$D/test XDG_CONFIG_HOME=$T/config dconf read /org/sample/term/default-profile-uuid | tr -d "'")
  check "profiles: the first profile has a fixed name" "${#ID}" 32
  check "profiles: the list holds the first profile" \
    "$(DCONF_PROFILE=$D/test XDG_CONFIG_HOME=$T/config dconf read /org/sample/term/profile-uuids)" "['$ID']"
  check "profiles: the first profile carries the default value" \
    "$(DCONF_PROFILE=$D/test XDG_CONFIG_HOME=$T/config dconf read "/org/sample/term/Profiles/$ID/shade")" "'sample'"
  check "profiles: a key that this system lacks is left out" "$(grep -c '^absent=' "$D/defaults.d/00-ubuntu")" 0
  check "terminal: the default profile takes the theme's colours" \
    "$(for k in use-theme-colors background-color foreground-color; do
      DCONF_PROFILE=$D/test XDG_CONFIG_HOME=$T/config dconf read "/org/sample/list/:abc/$k"; done | tr '\n' ' ')" \
    "false '#ABC' 'white' "
fi

mkdir -p "$T/look.new/share/icons/a/actions" "$T/sys/logo"
printf 'ubuntu' >"$T/look.new/share/icons/a/actions/view-app-grid-sample-symbolic.svg"
printf 'ubuntu' >"$T/look.new/share/icons/a/actions/view-app-grid-other-symbolic.svg"
printf 'debian' >"$T/sys/logo/logo.svg"
mkdir -p "$T/look.new/share/icons/a/48x48/places" "$T/look.new/share/icons/a/scalable/places"
printf 'ubuntu' >"$T/look.new/share/icons/a/48x48/places/start-here.png"
ln -s start-here.png "$T/look.new/share/icons/a/48x48/places/distributor-logo.png"
printf 'ubuntu' >"$T/look.new/share/icons/a/scalable/places/start-here-symbolic.svg"
printf 'ubuntu' >"$T/look.new/share/icons/a/48x48/places/start-here-other.png"
printf 'ubuntu' >"$T/look.new/share/icons/a/actions/elsewhere.svg"
ln -s elsewhere.svg "$T/look.new/share/icons/a/actions/view-app-grid-linked-symbolic.svg"
printf 'debian-full' >"$T/sys/logo/full.svg"
run 'MODE=sample DEBIAN_LOGO=$T/sys/none.svg DEBIAN_LOGO_FULL=$T/sys/none.svg; swap_logo'
check "logo: without Debian's logo the distributor's icon stays" \
  "$(cat "$T/look.new/share/icons/a/48x48/places/distributor-logo.png")" ubuntu
check "logo: without Debian's logo the icon stays" \
  "$(cat "$T/look.new/share/icons/a/actions/view-app-grid-sample-symbolic.svg")" ubuntu
run 'MODE=sample DEBIAN_LOGO=$T/sys/logo/logo.svg DEBIAN_LOGO_FULL=$T/sys/logo/full.svg; swap_logo'
check "logo: the symbolic icon of the distributor is Debian's" \
  "$(cat "$T/look.new/share/icons/a/scalable/places/start-here-symbolic.svg")" debian
check "logo: the icons of the distributor are Debian's" \
  "$(cat "$T/look.new/share/icons/a/scalable/places/start-here.svg" "$T/look.new/share/icons/a/scalable/places/distributor-logo.svg")" \
  debian-fulldebian-full
check "logo: no picture of Ubuntu's logo is left" \
  "$(ls "$T/look.new/share/icons/a/48x48/places")" start-here-other.png
check "logo: the icon of the session's applications button is Debian's" \
  "$(cat "$T/look.new/share/icons/a/actions/view-app-grid-sample-symbolic.svg")" debian
run 'MODE=linked DEBIAN_LOGO=$T/sys/logo/logo.svg DEBIAN_LOGO_FULL=$T/sys/none.svg; swap_logo'
check "logo: an applications button that is a link becomes Debian's, its target stays" \
  "$(cat "$T/look.new/share/icons/a/actions/view-app-grid-linked-symbolic.svg" "$T/look.new/share/icons/a/actions/elsewhere.svg")" \
  debianubuntu
check "logo: no other icon is touched" \
  "$(cat "$T/look.new/share/icons/a/actions/view-app-grid-other-symbolic.svg")" ubuntu

mkdir -p "$T/look.new/share/backgrounds" "$T/sys/kept" "$T/sys/applications" "$T/local/applications"
: >"$T/look.new/share/backgrounds/a.png"
: >"$T/sys/kept/b.png"
: >"$T/sys/applications/one.desktop"
: >"$T/local/applications/three.desktop"
check "paths: a file of the look is fitted to the look's folder" \
  "$(call fit_paths "'file://$T/sys/backgrounds/a.png'")" "'file://$T/look/share/backgrounds/a.png'"
check "paths: a file of the system stays" "$(call fit_paths "'$T/sys/kept/b.png'")" "'$T/sys/kept/b.png'"
check "paths: a file that exists nowhere drops the key" \
  "$(call fit_paths "'$T/sys/none.png'" >/dev/null; echo $?)" 1
check "paths: a value without a path stays" "$(call fit_paths "['<Super>d']")" "['<Super>d']"
check "pinned applications: only installed ones, in order" \
  "$(call installed_apps "[ 'zero_snap.desktop', 'one.desktop', 'two.desktop', 'three.desktop' ]")" \
  "['one.desktop','three.desktop']"

# --------------------------------------------------------------- building

# A package of Yaru's with the kinds of files the look takes, and one it does not.
B='CACHE=$T/build STAGE=$T/build/new SYS_SHARE=/usr/share PKG_DATA=(yaru) WALL_PKGS=() FONT_PKGS=() EXTENSIONS=(); LOOK=$T/build/none'
Y=$T/build/unpack/yaru/usr/share
mkdir -p "$Y/themes/Sample" "$Y/gtksourceview-9/styles" "$Y/libgedit-gtksourceview-300/styles" "$Y/other" \
  "$T/build/unpack/fonts-ubuntu/usr/share/fonts" "$T/build/unpack/ubuntu-session/usr/share/gnome-session/sessions"
touch "$Y/themes/Sample/a" "$Y/gtksourceview-9/styles/Sample.xml" "$Y/libgedit-gtksourceview-300/styles/Sample.xml" "$Y/other/b"
check "build: the kinds of the look are taken, text editor colours of every library version included, nothing else" \
  "$(run "$B; build_look; cd \$STAGE/share && find . -type f | sort | tr '\n' ' '")" \
  "./gtksourceview-9/styles/Sample.xml ./libgedit-gtksourceview-300/styles/Sample.xml ./themes/Sample/a "

# ------------------------------------------------------------- generating

U=$T/cache/unpack
mkdir -p "$U/gnome-shell-common$T/sys/gnome-shell/modes" "$T/sys/gnome-shell/theme" \
  "$T/look.new/share/gnome-shell/extensions/known@sample" "$T/look.new/share/gnome-shell/modes"
printf 'ubuntu' >"$T/sys/gnome-shell/theme/present.gresource"
printf 'other' >"$T/sys/gnome-shell/theme/differs.gresource"
mkdir -p "$T/look.new/share/gnome-shell/theme"
printf 'ubuntu' >"$T/look.new/share/gnome-shell/theme/present.gresource"
printf 'ubuntu' >"$T/look.new/share/gnome-shell/theme/differs.gresource"
cat >"$U/gnome-shell-common$T/sys/gnome-shell/modes/sample.json" <<'EOF'
{ "parentMode": "user", "stylesheetName": "Sample/sample.css",
  "themeResourceName": "theme/Sample/missing.gresource",
  "otherResourceName": "theme/present.gresource",
  "thirdResourceName": "theme/differs.gresource",
  "enabledExtensions": ["known@sample", "unknown@sample"] }
EOF
mode() { run "SESSION=sample MODE=sample; make_mode; jq -c '$1' \"\$STAGE/share/\$MODE_DIR/sample.json\""; }
check "mode: an unreachable resource is removed" "$(mode 'has("themeResourceName")')" false
check "mode: a reachable resource that is Ubuntu's own file stays" "$(mode 'has("otherResourceName")')" true
check "mode: a reachable resource that is another file is removed" "$(mode 'has("thirdResourceName")')" false
check "mode: only placed extensions stay" "$(mode '.enabledExtensions')" '["known@sample"]'
check "mode: everything else is unchanged" "$(mode '[.parentMode, .stylesheetName]')" '["user","Sample/sample.css"]'

V=$T/look.new/share/gnome-shell/theme
mkdir -p "$V/Sample"
printf 'ubuntu' >"$V/Sample/missing.gresource"
# shellcheck disable=SC2016
STUB='gresource() { case $1 in
  list) printf "/org/gnome/shell/theme/%s\n" Sample/sample.css Sample/sample-dark.css Sample/sample-high-contrast.css Sample/other-dark.css sample-dark.css ;;
  extract) printf "%s from %s" "${3##*/}" "${2##*/}" ;;
esac; }'
variants() { run "$STUB; SESSION=sample MODE=sample; make_variants; $1"; }
check "variants: a variant of the mode's style sheet is taken from the unreachable resource" \
  "$(variants "cat \$STAGE/share/\$SHELL_THEME_DIR/Sample/sample-dark.css")" "sample-dark.css from missing.gresource"
check "variants: every variant is taken" \
  "$(variants "cat \$STAGE/share/\$SHELL_THEME_DIR/Sample/sample-high-contrast.css")" \
  "sample-high-contrast.css from missing.gresource"
check "variants: nothing else is taken from the resource" \
  "$(variants "cd \$STAGE/share/\$SHELL_THEME_DIR && find . -name '*.css' | sort | tr '\n' ' '")" \
  "./Sample/sample-dark.css ./Sample/sample-high-contrast.css "
printf 'kept' >"$V/Sample/sample-dark.css"
check "variants: a file that is already there stays" \
  "$(variants "cat \$STAGE/share/\$SHELL_THEME_DIR/Sample/sample-dark.css")" kept
rm -f "$V/Sample/sample-dark.css" "$V/Sample/sample-high-contrast.css" "$V/Sample/missing.gresource"
cat >"$U/gnome-shell-common$T/sys/gnome-shell/modes/reach.json" <<'EOF2'
{ "stylesheetName": "Sample/sample.css", "themeResourceName": "theme/present.gresource" }
EOF2
check "variants: a resource the Shell reaches is left to the Shell" \
  "$(run "$STUB; SESSION=sample MODE=reach; make_variants; find \$STAGE/share/\$SHELL_THEME_DIR -name '*.css' | wc -l")" 0
rm -f "$U/gnome-shell-common$T/sys/gnome-shell/modes/reach.json"
rmdir "$V/Sample"

S=$U/ubuntu-session
mkdir -p "$S$T/sys/wayland-sessions" "$S/usr/lib/systemd/user/gnome-session@sample.target.d"
printf '[Unit]\nRequires=org.gnome.Shell@samplemode.service\n' \
  >"$S/usr/lib/systemd/user/gnome-session@sample.target.d/sample.conf"
cat >"$S$T/sys/wayland-sessions/sample.desktop" <<'EOF'
[Desktop Entry]
Name=Sample
Exec=env SOME=value /usr/bin/gnome-session --session=sample
TryExec=/usr/bin/gnome-session
DesktopNames=sample;GNOME
EOF
entry() { rm -rf "$T/look.new/unit"; run "find_session; make_entry; $1"; }
check "entry: the session's name is read from Ubuntu's entry" "$(entry 'echo $SESSION')" sample
check "entry: the mode's name is read from Ubuntu's files" "$(entry 'echo $MODE')" samplemode
check "entry: the three variables stand before Ubuntu's own command" \
  "$(entry 'grep ^Exec= "$STAGE/entry/sample.desktop"')" \
  "Exec=env XDG_DATA_DIRS=$T/look/share:$T/local:$T/sys DCONF_PROFILE=$T/look/dconf/profile FONTCONFIG_FILE=$T/look/fontconfig/fonts.conf env SOME=value /usr/bin/gnome-session --session=sample"
mkdir -p "$T/cache/unpack/fontpkg/etc/fonts/conf.d" "$T/cache/unpack/fontpkg/elsewhere"
printf '<glob>%s/fonts/kind/a.ttf</glob>\n' "$T/sys" >"$T/cache/unpack/fontpkg/elsewhere/70-sample.conf"
ln -s /nowhere/70-sample.conf "$T/cache/unpack/fontpkg/etc/fonts/conf.d/70-sample.conf"
run 'PKG_FONTS=fontpkg FONT_PKGS=() SYS_FONT_CONF=$T/sys/fonts.conf; make_fonts'
check "fonts: the session's configuration reads Debian's, then the look's fonts" \
  "$(grep -c -e "<include ignore_missing=\"yes\">$T/sys/fonts.conf</include>" -e "<dir>$T/look/fonts</dir>" "$T/look.new/fontconfig/fonts.conf")" 2
check "fonts: a configuration file that Ubuntu switches on is taken, its paths fitted" \
  "$(cat "$T/look.new/fontconfig/conf.d/70-sample.conf")" "<glob>$T/look/fonts/kind/a.ttf</glob>"
mkdir -p "$T/look.new/data"
printf 'font data\n\177ELF more data\n' >"$T/look.new/data/font.ttf"
check "verify: the mark of a compiled program inside a data file is no program" \
  "$(run 'no_programs && echo passed' 2>&1)" passed
printf '\177ELF\002\001\001' >"$T/look.new/data/program"
check "verify: a file that begins with the mark stops the run" \
  "$(run 'no_programs && echo passed' 2>&1 | grep -c "compiled program was found.*data/program")" 1
rm -r "$T/look.new/data"
check "entry: every other line is Ubuntu's" \
  "$(entry 'diff <(grep -v ^Exec= "$ENTRY_SRC") <(grep -v ^Exec= "$STAGE/entry/sample.desktop") | wc -l')" 0

mkdir -p "$U/walls$T/sys/gnome-background-properties"
printf '<wallpaper><filename>%s/backgrounds/a.png</filename></wallpaper>\n' "$T/sys" \
  >"$U/walls$T/sys/gnome-background-properties/sample.xml"
check "wallpaper list: paths are fitted, nothing else changes" \
  "$(run 'make_wallpaper_lists; cat "$STAGE/share/$WALL_LIST_DIR/sample.xml"')" \
  "<wallpaper><filename>$T/look/share/backgrounds/a.png</filename></wallpaper>"

printf '<file>%s/backgrounds/a.png</file>\n' "$T/sys" >"$T/look.new/share/backgrounds/show.xml"
check "wallpaper list: the slide show a list names has its paths fitted" \
  "$(run 'make_wallpaper_lists; cat "$STAGE/share/$WALL_DIR/show.xml"')" "<file>$T/look/share/backgrounds/a.png</file>"

# ---------------------------------------------------------------- restart

check "restart: without a terminal nothing is started and the command is named" \
  "$(run 'RESTART_CMD=(echo STARTED); restart' </dev/null | grep -cE 'STARTED|systemctl reboot')" 1
if command -v script >/dev/null; then
  count() { script -qec "bash -c 'source $SCRIPT; LOG=$T/none/log; RESTART_WAIT=2; RESTART_CMD=(echo STARTED); restart'" /dev/null 2>&1 | tr -d '\r' | grep -cE "$1"; }
  # As count, with the interrupt signal ignored at the start; the terminal's own setting is shown at the end.
  deaf() { script -qec "sh -c 'trap \"\" INT; exec bash -c \"source $SCRIPT; LOG=$T/none/log; RESTART_WAIT=2; RESTART_CMD=(echo STARTED); restart; stty -a\"'" /dev/null 2>&1 | tr -d '\r' | grep -cE "$1"; }
  # Each waits for a countdown of its own, so they run side by side.
  (sleep 4 | count '^STARTED$' >"$T/restart.1") &
  ( (sleep 1; echo; sleep 1) | count '^STARTED$' >"$T/restart.2") &
  ( (sleep 1; printf '\003'; sleep 1) | count '^STARTED$' >"$T/restart.3") &
  ( (sleep 1; printf '\003'; sleep 1) | count 'systemctl reboot' >"$T/restart.4") &
  ( (echo; sleep 1; printf '\003'; sleep 1) | count '^STARTED$' >"$T/restart.5") &
  ( (sleep 1; printf '\003'; sleep 1) | deaf '^STARTED$' >"$T/restart.6") &
  ( (sleep 1; printf '\003'; sleep 1) | deaf 'intr = \^C' >"$T/restart.7") &
  ( (sleep 1; printf 'x'; sleep 3) | count '^STARTED$' >"$T/restart.8") &
  wait
  check "restart: Ctrl-C cancels also when the signal was ignored at the start" "$(<"$T/restart.6")" 0
  check "restart: the terminal's setting for Ctrl-C is put back" "$(<"$T/restart.7")" 1
  check "restart: another key neither cancels nor hangs" "$(<"$T/restart.8")" 1
  check "restart: starts when the time is up" "$(<"$T/restart.1")" 1
  check "restart: Enter starts at once" "$(<"$T/restart.2")" 1
  check "restart: Ctrl-C cancels" "$(<"$T/restart.3")" 0
  check "restart: a cancelled restart names the command" "$(<"$T/restart.4")" 1
  check "restart: keys typed earlier are not the answer" "$(<"$T/restart.5")" 0
fi

L=$T/change
mkdir -p "$L/look/entry" "$L/look/unit" "$L/new/entry" "$L/new/unit" "$L/out"
for d in look new; do
  : >"$L/$d/.ulook"
  printf 'entry\n' >"$L/$d/entry/sample.desktop"
  printf 'unit\n' >"$L/$d/unit/a.conf"
  printf 'version=1\ndate=%s\npkg=a 1\n' "$d" >"$L/$d/state"
done
printf 'path\n' >"$L/look/manifest"
# Compares the rebuilt look with a copy of the sample after one change to it, then runs the code given.
compared() {
  rm -rf "$L/try" && cp -a "$L" "$T/try" && mv "$T/try" "$L/try"
  printf 'entry\n' >"$L/try/out/entry"
  cp -a "$L/try/look/unit" "$L/try/out/unit"
  printf 'self\n' | tee "$L/try/out/self" >"$L/try/out/started"
  (cd "$L/try" && eval "$1")
  run "LOOK=$L/try/look STAGE=$L/try/new SESSION=sample SELF=$L/try/out/self
    compare_look $L/try/out/started $L/try/out/entry $L/try/out/unit; $2"
}
# Prints 0 when the rebuilt look counts as the same.
same() { compared "$1" 'echo $((1 - SAME))' | tail -n 1; }
check "change: an identical rebuild is no change, whatever its date" "$(same :)" 0
check "change: another file of the look is a change" "$(same 'echo x >new/entry/sample.desktop')" 1
check "change: a file that is gone is a change" "$(same 'rm new/unit/a.conf')" 1
check "change: another state file alone is no change" "$(same 'echo "pkg=b 2" >>new/state; echo "ended=1" >>new/state')" 0
check "change: a session entry that differs outside the look is a change" "$(same 'echo x >out/entry')" 1
check "change: another script copy alone is no change of the look" "$(same 'echo x >out/started')" 0
check "change: another script copy does not hide a change" "$(same 'echo x >out/started; echo x >out/entry')" 1
check "change: a missing drop-in is a change" "$(same 'rm -rf out/unit')" 1
check "change: no installed look is a change" "$(same 'rm -rf look')" 1

# ----------------------------------------------------------------- output

check "output: a heading is underlined in its own length" \
  "$(run 'title "Abc def"' | tr '\n' '|')" "|Abc def|-------|"
check "output: a step is a numbered heading" "$(run 'step 1' | sed -n 2p)" "1. Checking the system"
check "output: a label and its status stand in one line" "$(run 'row Label ok' | tr -s ' ')" "Label ok"
check "output: a long label gets its status on the next line, in the same column" \
  "$(run 'row "$(printf "%050d" 0)" ok' | sed -n 2p | sed 's/^ *//')$(run 'row "$(printf "%050d" 0)" ok' | sed -n 2p | wc -c)" "ok44"
check "output: a small size is shown in kilobytes" "$(call size_of 5320)" "6 kB"
check "output: a large size is shown in megabytes" "$(call size_of 27868778)" "26.6 MB"
check "output: work that fails is shown as failed, then the reason" \
  "$(call eval 'doing Label; die "Reason %s" why' 2>&1 | tr -s ' ' | tr '\n' '|')" "Label failed|Reason why|"
check "output: work that ends well is shown with its status" \
  "$(run 'a() { :; }; work Label done a' | tr -s ' ')" "Label done"
check "output: the note and warning are one short text" "$(run 'printf "%s\n" "$MSG_DISCLAIMER"' | grep -cE '^(Note|Warning):')" 2
check "help: shows this system without writing" "$("$SCRIPT" --help | grep -c '^This system$')" 1
check "help: names the seven steps" "$("$SCRIPT" --help | grep -cE '^[1-7]\. ')" 7

# Prints what the comparison shows.
differ() { compared "$1" 'echo "repaired $REPAIRED"' | tr -s ' ' | sed "s|$L/try/||" | tr '\n' '|'; }
check "compare: an identical rebuild shows nothing to repair" "$(differ :)" \
  "Installed look against the new build identical|repaired 0|"
check "compare: a file that was changed is named" "$(differ 'echo x >look/unit/a.conf')" \
  "Installed look against the new build differences: 1| unit/a.conf changed, written again|repaired 1|"
check "compare: a file that is gone is named" "$(differ 'rm look/entry/sample.desktop')" \
  "Installed look against the new build differences: 1| entry/sample.desktop missing, written again|repaired 1|"
check "compare: a file that is not the script's is named" "$(differ 'echo x >look/unit/extra')" \
  "Installed look against the new build differences: 1| unit/extra not ulook's, removed|repaired 1|"
check "compare: a missing session entry outside the look is named" "$(differ 'rm out/entry')" \
  "Installed look against the new build differences: 1| out/entry| missing, written again|repaired 1|"
check "compare: after an update the files are counted, not named" \
  "$(differ 'echo "pkg=a 2" >new/state; echo x >new/added')" \
  "Installed look against the new build replaced by the update, differences: 1|repaired 0|"
check "compare: without an earlier look nothing is compared" "$(differ 'rm -rf look')" \
  "Installed look against the new build no earlier look|repaired 0|"
check "compare: a long list is cut" \
  "$(differ 'for n in $(seq 30); do echo x >look/unit/extra$n; done' | tr '|' '\n' | grep -c -e removed -e 'and 10 more')" 21

# ------------------------------------------------------------- activating

mkdir -p "$T/look" "$T/out"
: >"$T/look/.ulook"
: >"$T/look.new/.ulook"
: >"$T/cache/.ulook"
: >"$T/look/manifest"
: >"$T/src"
call place file "$T/out/new/deep/file" "$T/src"
check "a path is entered in the manifest with the folders created for it" \
  "$(tr '\n' ' ' <"$T/look/manifest")" "$T/out/new/ $T/out/new/deep/ $T/out/new/deep/file "
call place file "$T/out/new/deep/file" "$T/src"
check "a path is entered once" "$(wc -l <"$T/look/manifest")" 3
printf '%s\n' "$T/out/new/deep/file" >"$T/look/manifest"
: >"$T/out/foreign"
check "an existing path outside the manifest is foreign" \
  "$(call check_foreign "$T/out/foreign" >/dev/null 2>&1; echo $?)" 1
check "a path of the manifest is the script's own" \
  "$(call check_foreign "$T/out/new/deep/file" >/dev/null 2>&1; echo $?)" 0

# -------------------------------------------------------- default session

ME=$(id -un)
# A stand-in for the accounts service: the record is a file, the calls are refused on demand.
FAKE='gdbus() {
  local value
  case "$*" in
    *FindUserByName*ghost*) return 1 ;;
    *FindUserByName*) printf "%s\n" "(objectpath '"'"'/sample/User1'"'"',)" ;;
    *Properties.Get*) [[ ! -e $T/down ]] || return 1; printf "(<'"'"'%s'"'"'>,)\n" "$(<"$T/record")" ;;
    *SetSession*) [[ ! -e $T/refuse ]] || return 1; value=${!#}; value=${value#\'"'"'}; printf "%s" "${value%\'"'"'}" >"$T/record"; printf "()\n" ;;
  esac
}'
fresh() { printf '%s' "$1" >"$T/record"; printf 'version=1\ndeb=kept\n' >"$T/look/state"; rm -f "$T/down" "$T/refuse"; }
noted() { grep '^default_' "$T/look/state" | tr '\n' ' '; }

fresh gnome
check "record: the session is read" "$(run "$FAKE; record_get $ME")" gnome
fresh ""
check "record: an empty record is read as empty" "$(run "$FAKE; record_get $ME; echo \$?")" $'\n0'
check "record: an unknown user ends with 1" "$(call eval "$FAKE; record_get ghost" >/dev/null 2>&1; echo $?)" 1
fresh gnome
check "record: a value with a quote is not written" \
  "$(call eval "$FAKE; record_set $ME \"a'b\"" >/dev/null 2>&1; echo "$?" "$(<"$T/record")")" "1 gnome"

fresh gnome
check "default: the installing user's record becomes the session" \
  "$(run "$FAKE; DEFAULT_USER=$ME SESSION=sample; set_default; echo \$DEFAULT_DONE \$(<\$T/record)")" "yes sample"
check "default: user, session and the earlier record are noted" "$(noted)" \
  "default_user=$ME default_session=sample default_before=gnome "
check "default: the note is carried over when the look is rebuilt" \
  "$(run 'VERSIONS=() SERIES=s RELEASE=1 ENDED="" SHELL_MAJOR=1; mkdir -p "$STAGE"; write_state; grep -cE "^(deb|default_)" "$STAGE/state"')" 4
fresh gnome
check "default: without an installing user nothing is written" \
  "$(run "$FAKE; SESSION=sample; set_default; echo \$(<\$T/record)")$(noted)" gnome
fresh sample
check "default: a record that names the session already is not noted" \
  "$(run "$FAKE; DEFAULT_USER=$ME SESSION=sample; set_default; echo \$DEFAULT_DONE")$(noted)" yes
fresh gnome
: >"$T/down"
check "default: without the accounts service the install goes on" \
  "$(run "$FAKE; DEFAULT_USER=$ME SESSION=sample; set_default; echo \$DEFAULT_DONE")$(noted)" no
fresh gnome
: >"$T/refuse"
check "default: a refused write leaves no note" \
  "$(run "$FAKE; DEFAULT_USER=$ME SESSION=sample; set_default; echo \$DEFAULT_DONE \$(<\$T/record)")$(noted)" "no gnome"

back() { run "$FAKE; default_plan; echo \"\$DEFAULT_DONE|\"; default_back \"\$(state_get default_before)\"; echo \"|\$(<\$T/record)\"" 2>&1 | tr -d '\n'; }
note() { printf 'default_user=%s\ndefault_session=sample\ndefault_before=%s\n' "$1" "$2" >>"$T/look/state"; }
fresh sample
note "$ME" gnome
check "uninstall: a record that still names the session is put back" "$(back)" "back||gnome"
fresh sample
note "$ME" ""
check "uninstall: an earlier empty record is put back as empty" "$(back)" "back||"
fresh other
note "$ME" gnome
check "uninstall: a session the user chose later stays" "$(back)" "||other"
fresh sample
check "uninstall: without a note nothing is written" "$(back)" "||sample"
fresh sample
note ghost gnome
check "uninstall: a user who no longer exists is passed over" "$(back)" "||sample"
fresh sample
note "$ME" gnome
: >"$T/down"
check "uninstall: without the accounts service the user is named" \
  "$(back | grep -c "could not be put back")" 1
rm -f "$T/down" "$T/look/state"

# ------------------------------------------------------------------ audit

check "form: no command is chained in the main function" "$(grep -cE '&& *cmd_' "$SCRIPT")" 0
check "strict mode: a failure inside a command ends the run" \
  "$(run 'begin() { :; }; finish() { :; }; cmd_install() { false; echo went-on; }; main' 2>&1)" ""
check "pinned applications: an empty list keeps its type" "$(call installed_apps "[ 'zero_snap.desktop' ]")" "@as []"

P=$T/cache/unpack/extpkg$T/sys/glib-2.0/schemas
mkdir -p "$P" "$T/look.new/share/glib-2.0/schemas"
printf "getSettings('org.sample.known')\n" >"$T/look.new/share/gnome-shell/extensions/known@sample/code.js"
printf '<schemalist>\n  <schema path="/a/" id="org.sample.known">\n</schemalist>\n' >"$P/org.sample.known.gschema.xml"
printf '<schemalist>\n  <schema id="org.sample.other" path="/b/">\n</schemalist>\n' >"$P/org.sample.other.gschema.xml"
run 'EXT_PKGS=(extpkg); place_schemas'
check "settings lists: one that a placed extension names is placed" \
  "$([[ -f $T/look.new/share/glib-2.0/schemas/org.sample.known.gschema.xml ]]; echo $?)" 0
check "settings lists: one that no placed extension names stays out" \
  "$([[ -f $T/look.new/share/glib-2.0/schemas/org.sample.other.gschema.xml ]]; echo $?)" 1

printf 'newer' >"$T/cache/ulook.new"
printf 'newer' >"$T/out/self"
check "newer script: a copy installed before any look is the script's own" \
  "$(run 'SELF=$T/out/self; check_foreign "$SELF"' >/dev/null 2>&1; echo $?)" 0
printf 'other' >"$T/out/self"
check "newer script: another file in its place is foreign" \
  "$(run 'SELF=$T/out/self; check_foreign "$SELF"' >/dev/null 2>&1; echo $?)" 1
rm -f "$T/cache/ulook.new" "$T/out/self"

# A stand-in for apt: removing b would take the foreign package x along.
# shellcheck disable=SC2016
APT='installed() { :; }; apt-get() { shift 3; case "$*" in "a b c") printf "Remv %s\n" a b c x ;; b) printf "Remv %s\n" b x ;; *) printf "Remv %s\n" "$@" ;; esac; }'
check "packages: one that has to stay does not keep the others" \
  "$(run "$APT; sort_debs a b c; echo \"\${GO[*]}|\${STAY[*]}\"")" "a c|b"

mkdir -p "$T/cache/apt/state/lists"
echo kept >"$T/cache/apt/state/lists/old"
printf 'series=earlier\nshell_major=7\nrelease=1\nended=\n' >"$T/look/state"
# shellcheck disable=SC2016
NONET='dpkg-query() { printf 7.1; }; released_series() { printf "d\tnewer\t2\te\n"; }
  read_lists() { write_sources "$1" http://sample; rm -rf "$CACHE/apt/state/lists"; mkdir -p "$CACHE/apt/state/lists"; return 1; }'
mkdir -p "$T/cache/apt/etc"
check "release: without Ubuntu's archive the installed release and the earlier lists are used" \
  "$(run "$NONET; choose_release >/dev/null; echo \"\$SERIES \$OFFLINE \$(cat \"\$CACHE/apt/state/lists/old\")\"")" \
  "earlier 1 kept"
check "release: the private sources then name the installed release on every archive, not the one tried last" \
  "$(run "$NONET; choose_release >/dev/null; awk '{print \$4}' \"\$CACHE/apt/etc/sources.list\" | sort -u | tr '\n' ' '; grep -c . \"\$CACHE/apt/etc/sources.list\"")" \
  "earlier earlier-security earlier-updates 6"
rm -f "$T/look/state"
check "release: without Ubuntu's archive and without a look the run ends" \
  "$(run "$NONET; choose_release" >/dev/null 2>&1; echo $?)" 1

# ------------------------------------------------------------------ reset

# A look that brought two keys and one settings list, and a database with values of the look and of other programs.
R=$T/reset
mkdir -p "$R/look/dconf/defaults.d" "$R/look/share/glib-2.0/schemas" "$R/src" "$R/.config/dconf"
printf 'user-db:ulook\n' >"$R/look/dconf/own"
printf '[org/sample/desk]\ntheme="one"\nfont="a b 11"\n\n[org/sample/list:/:id]\ncolour="red"\n' \
  >"$R/look/dconf/defaults.d/00-sample"
printf '<schemalist>\n  <schema id="org.sample.dock" path="/org/sample/dock/">\n  </schema>\n</schemalist>\n' \
  >"$R/look/share/glib-2.0/schemas/org.sample.dock.gschema.xml"
cat >"$R/src/db" <<'DB'
[org/sample/desk]
theme='two'
scheme='dark'

[org/sample/dock]
side='LEFT'

[org/sample/dock/deep]
more=1

[org/sample/dockyard]
shelf=2

[org/sample/keys]
sources=[('xkb', 'tr')]

[org/sample/list:/:id]
colour='blue'
name='mine'

[org/sample/store]
stamp=int64 7
DB
# shellcheck disable=SC2016
RESET='LOOK=$T/reset/look RESET_USER=u RESET_UID=0 RESET_HOME=$T/reset RUN_USER=$T/none
  runuser() { shift 3; "$@"; }
  need_consent() { :; }
  user_dconf() { shift 2; DCONF_PROFILE=$LOOK/dconf/own XDG_CONFIG_HOME=$RESET_HOME/.config dconf "$@"; }'
SHOWN='reset_consent >/dev/null; printf "%s\n" "${RESET_PATHS[@]}"'
check "reset: what came with the look is read from its files" \
  "$(run "$RESET; look_paths" | sort | tr '\n' ' ')" \
  "/org/sample/desk/font /org/sample/desk/theme /org/sample/dock/ /org/sample/list:/:id/colour "
check "reset: a look without defaults and settings lists brought nothing" \
  "$(run 'LOOK=$T/none; look_paths' | wc -l)" 0
if command -v dconf >/dev/null; then
  dconf compile "$R/.config/dconf/ulook" "$R/src"
  check "reset: only what came with the look is shown" \
    "$(run "$RESET; $SHOWN" | sort | tr '\n' ' ')" \
    "/org/sample/desk/theme /org/sample/dock/deep/more /org/sample/dock/side /org/sample/list:/:id/colour "
  check "reset: a value is shown as the settings service prints it" \
    "$(run "$RESET; reset_consent" | grep -c "^/org/sample/desk/theme 'two'$")" 1
  check "reset: the values shown are not written to the log" \
    "$(run "$RESET; LOG=\$T/reset/log; : >\"\$LOG\"; reset_consent >/dev/null; grep -c sample \"\$LOG\"")" 0
  check "reset: a failing settings service reads as nothing to clear, not as an error" \
    "$(run "$RESET; user_dconf() { return 1; }; reset_consent >/dev/null; echo \"\$? \${#RESET_PATHS[@]}\"")" "0 0"
  run "$RESET; reset_consent; clear_settings" >/dev/null 2>&1
  check "reset: without the settings service the look's settings are cleared and every other stays whole" \
    "$(run "$RESET; user_dconf u 0 dump /" | grep -v '^$' | tr '\n' ' ')" \
    "[org/sample/desk] scheme='dark' [org/sample/dockyard] shelf=2 [org/sample/keys] sources=[('xkb', 'tr')] [org/sample/list:/:id] name='mine' [org/sample/store] stamp=int64 7 "
  check "reset: nothing is left beside the database" "$(find "$R/.config/dconf" -type f | wc -l)" 1
  check "reset: a second reset finds nothing to clear" "$(run "$RESET; $SHOWN" | grep -c .)" 0
  # A service that answers only at the given try; the database has to stay out of the script's hands.
  LATE="$RESET; mkdir -p \"\$T/late/1\"; RUN_USER=\$T/late RESET_UID=1 RESET_PATHS=(/a) SHORTCUTS=
    python3 -c 'import socket, sys; socket.socket(socket.AF_UNIX).bind(sys.argv[1])' \"\$T/late/1/bus\"
    sync() { echo sync >>\"\$T/late/asked\"; }; rebuild_settings() { echo rebuilt >>\"\$T/late/asked\"; }
    user_dconf() { echo ask >>\"\$T/late/asked\"; ((\$(grep -c ask \"\$T/late/asked\") >= ANSWER)); }"
  check "reset: a settings service that answers late is asked again, after the disk has caught up" \
    "$(run "$LATE; ANSWER=3; (clear_settings) >/dev/null 2>&1 && echo cleared; tr '\n' ' ' <\"\$T/late/asked\"; command rm -rf \"\$T/late\"" | tr '\n' ' ')" "cleared sync ask ask ask "
  check "reset: a settings service that does not answer ends the run; its database is not written behind it" \
    "$(run "$LATE; ANSWER=9; (clear_settings) >/dev/null 2>&1 || echo ended; tr '\n' ' ' <\"\$T/late/asked\"; command rm -rf \"\$T/late\"" | tr '\n' ' ')" "ended sync ask ask ask "
  check "reset: with nothing to clear the database is left alone" \
    "$(run "$RESET; before=\$(cksum <\"\$RESET_HOME/.config/dconf/ulook\"); reset_consent >/dev/null; clear_settings >/dev/null 2>&1; [[ \$before == \$(cksum <\"\$RESET_HOME/.config/dconf/ulook\") ]]; echo \$?")" 0
fi
check "reset: an empty list of paths takes nothing out of a dump" \
  "$(run 'printf "[a/b]\nc=1\n" | split_dump rest "" | tr -d "\n"')" "[a/b]c=1"
check "reset: a folder takes every key below it, a key only itself" \
  "$(run 'printf "[a/b]\nc=1\nd=2\n[a/bc]\ne=3\n[x/y/z]\nf=4\n" | split_dump "" "/a/b/c
/x/" | cut -f1 | tr "\n" " "')" "/a/b/c /x/y/z/f "
check "reset: the calling user's home may hold a space" \
  "$(run 'SUDO_USER=u; getent() { echo "u:x:1000:1000::/home/a b:/bin/sh"; }; read -r n i h < <(calling_user); echo "$n|$i|$h"')" "u|1000|/home/a b"
check "reset: the script names no setting to clear or to keep" \
  "$(sed -n '/^reset_consent() {/,/^tell_release() {/p' "$SCRIPT" | grep -c '/org/')" 0

# --------------------------------------------------------------- AppArmor

mkdir -p "$T/apparmor" "$T/aa/look.new"
touch "$T/apparmor/gtk" "$T/apparmor/dconf"
# shellcheck disable=SC2016
AA='PATH=$PATH:/usr/sbin STAGE=$T/aa/look.new LOOK=/usr/local/share/ulook'
if PATH=$PATH:/usr/sbin command -v apparmor_parser >/dev/null; then
  run "$AA; make_rules"
  check "AppArmor: one rule file for each shared rule file that exists" \
    "$(run "$AA; rule_paths \"\$STAGE\"" | sed "s|$T||" | tr '\n' ' ')" \
    "/apparmor/dconf.d/ulook /apparmor/gtk.d/ulook "
  check "AppArmor: the rules name the look's folder and the session's settings database, and no program" \
    "$(grep -v '^#' "$T/aa/look.new/apparmor/gtk" | tr '\n' ' ')" \
    "/usr/local/share/ulook/{,**} r, owner @{HOME}/.config/dconf/ulook r, owner @{run}/user/*/dconf/ulook rw, "
  check "AppArmor: every part gets the same rules" \
    "$(cmp "$T/aa/look.new/apparmor/gtk" "$T/aa/look.new/apparmor/dconf"; echo $?)" 0
  check "AppArmor: rules that AppArmor's tool refuses are not placed" \
    "$(run "$AA; LOOK='/bad{'; make_rules; rule_paths \"\$STAGE\" | wc -l")" 0
fi
check "AppArmor: the checksum of the placed rules works when none is placed" \
  "$(run "$AA; rules_sum >/dev/null; echo \$?")" 0
check "AppArmor: without its shared rule files no rule is written" \
  "$(run "$AA; STAGE=\$T/aa/none; APPARMOR_DIR=\$T/none; make_rules; rule_paths \"\$STAGE\" | wc -l")" 0
check "AppArmor: without its tool no rule is written" \
  "$(run "$AA; STAGE=\$T/aa/tool; command() { [[ \$2 != apparmor_parser ]] && builtin command \"\$@\"; }; make_rules; rule_paths \"\$STAGE\" | wc -l")" 0

# ----------------------------------------------------------------- 1.0.4

check "version: the script and the VERSION file agree" "$(run 'echo $VERSION')" "$(<"$HERE/../VERSION")"

# Prints what the space check says with the given free space, on one file system or on two.
space() { run "df() { case \$1 in *avail) printf 'Avail\n%s\n' $1M ;; *) printf 'x\n%s\n' \"\$([[ $2 == one ]] && echo a || echo \"\$3\")\" ;; esac; }
  mkdir -p \$LOOK \$CACHE; du() { echo '$3 x'| tr ' ' '\t'; }; (check_space) >/dev/null 2>&1 && echo 0 || echo 1"; }
check "space: one file system has to hold the look and the cache" "$(space 1000 one 0)" 1
check "space: with enough for both the run goes on" "$(space 1450 one 0)" 0
check "space: what the cache holds already counts" "$(space 1000 one 500)" 0
check "space: a full cache asks for nothing more" "$(space 550 one 2000)" 0
check "space: two file systems are looked at one by one" "$(space 1000 two 0)" 0

mkdir -p "$T/aged/look" "$T/aged/cache/tools/usr/share/keyrings" "$T/aged/cache/tools/usr/share/distro-info"
: >"$T/aged/cache/tools/usr/share/keyrings/ubuntu-archive-keyring.gpg"
: >"$T/aged/cache/tools/usr/share/distro-info/ubuntu.csv"
AGED='LOOK=$T/aged/look CACHE=$T/aged/cache; for_apt() { :; }; apt-get() { return 100; }'
check "tools: when Debian does not give them, an installed look uses the last copies and is not offline" \
  "$(run "$AGED; fetch_tools >/dev/null; echo \$OFFLINE")" 0
check "tools: without a look the script asks to refresh Debian's lists" \
  "$(run "$AGED; LOOK=\$T/none; fetch_tools" </dev/null >/dev/null 2>&1; echo $?)" 3

mkdir -p "$T/known/cache/apt/state/lists"
KNOWN='LOOK=$T/none CACHE=$T/known/cache; dpkg-query() { printf 7.1; }
  released_series() { printf "d\tnewer\t2\t2999\nd\tfits\t1\t2999\n"; }
  read_lists() { echo "$1" >>"$T/known/read"; mkdir -p "$CACHE/apt/state/lists"; now=$1; }
  shell_version() { if [[ $now == newer ]]; then echo 8.0; else echo 7.0; fi; }'
run "$KNOWN; choose_release" >/dev/null
check "release: the first search reads each series" "$(tr '\n' ' ' <"$T/known/read")" "newer fits "
: >"$T/known/read"
check "release: a later search reads only the series that fits" \
  "$(run "$KNOWN; choose_release >/dev/null; echo \$SERIES")$(tr '\n' ' ' <"$T/known/read")" "fitsfits "

mkdir -p "$T/kept/look" "$T/kept/cache/debs"
echo good >"$T/kept/cache/debs/p_1.deb"
printf 'pkg=p 1 x/p_1.deb 5 sha256:%s\n' "$(sha256sum <"$T/kept/cache/debs/p_1.deb" | cut -d' ' -f1)" >"$T/kept/look/state"
echo series=fits >>"$T/kept/look/state"
KEEP='LOOK=$T/kept/look CACHE=$T/kept/cache SERIES=${SERIES:-fits}; keep_installed; fetch_packages'
check "declined update: the installed versions come from the cache" "$(run "$KEEP" >/dev/null 2>&1; echo $?)" 0
check "declined update: a look of another release is left as it is, and the run ends" \
  "$(run "SERIES=other; $KEEP; echo went-on" 2>&1 | grep -cE 'stays as it is. It is from|went-on')$(run "SERIES=other; $KEEP" >/dev/null 2>&1; echo $?)" 13
echo bad >"$T/kept/cache/debs/p_1.deb"
check "declined update: with a damaged cache the look is left as it is, without an error" "$(run "$KEEP" >/dev/null 2>&1; echo $?)" 3
: >"$T/kept/cache/debs/old_1.deb"
mkdir -p "$T/kept/cache/unpack/p"
run 'CACHE=$T/kept/cache PKGS=(p) CAND=([p]="1 x/p_1.deb 5 z"); tidy_cache'
check "cache: unpacked files and unused packages go, used ones stay" \
  "$(cd "$T/kept/cache" && find . -mindepth 1 | sort | tr '\n' ' ')" "./debs ./debs/p_1.deb "

# Debian's package manager: the first audits find a package half installed, as while another program installs it.
BUSY='echo 0 >"$T/audits"; apt-get() { :; }; dpkg() { local n=$(($(<"$T/audits") + 1)); echo "$n" >"$T/audits"; ((n > HALF)) || echo half; }; dpkg_ok && echo ok || echo broken'
check "package manager: another program's work is waited for" "$(run "HALF=1; $BUSY")" ok
check "package manager: a broken state ends the check" "$(run "HALF=9; $BUSY")$(<"$T/audits")" broken3
check "package manager: a lock that is not let go ends it at once" \
  "$(run "HALF=0; ${BUSY/apt-get() \{ :;/apt-get() \{ return 100;}")$(<"$T/audits")" broken0

# Ends a run by a signal while its Debian packages are not yet recorded in the look; prints the status and what was removed.
interrupted() {
  mkdir -p "$T/sig/look.new" "$T/sig/unpack" && : >"$T/sig/look.new/.ulook" && : >"$T/sig/look.new/state"
  run "LOOK=\$T/sig/look STAGE=\$T/sig/look.new OLD=\$T/sig/look.old CACHE=\$T/sig/none LOCK=\$T/sig/lock RESTART_MARK=$T/restart-mark NEW_DEBS=(lib)
    installed() { :; }; removal_of() { echo lib; }; apt-get() { echo \"\$*\" >\$T/sig/removed; }; ((EUID == 0)) || eval \"\$(declare -f begin | sed '/EUID == 0/d')\"
    begin; $2; kill -$1 \$BASHPID; sleep 2; echo went-on" >/dev/null 2>&1
  echo "$? $(cat "$T/sig/removed" 2>/dev/null | grep -c 'remove -y lib')"
  rm -rf "$T/sig"
}
check "signal: Ctrl-C takes back the Debian packages just installed" "$(interrupted INT :)" "130 1"
check "signal: a closed terminal does the same" "$(interrupted HUP :)" "129 1"
check "signal: once the look is switched in the packages stay" "$(interrupted TERM 'mv $STAGE $LOOK')" "143 0"

NEWER='VERSION=1.0 SELF=$T/kept/new-self CACHE=$T/kept APT_HELPER=fetch; ask() { return 0; }
  fetch() { case $2 in "$VERSION_URL") echo 2.0 >"$3" ;; *) printf "VERSION=2.0\necho \"goes on: \$# \$*\"\n" >"$3" ;; esac; }'
check "newer script: after a yes it is installed and goes on with the same command" \
  "$(run "$NEWER; COMMAND=--reset; offer_newer; echo old" 2>&1 | tail -n 1)" "goes on: 1 --reset"
check "newer script: without a command it goes on without one" \
  "$(run "$NEWER; COMMAND=; offer_newer; echo old" 2>&1 | tail -n 1)" "goes on: 0 "
rm -f "$T/kept/new-self"
check "newer script: another version than the announced one is not installed" \
  "$(run 'CACHE=$T/kept/cache SELF=$T/kept/self; ask() { :; }; quiet() { case $4 in *version) echo 9.9 >"$4" ;; *) echo VERSION=9.8 >"$4" ;; esac; }
    offer_newer' >/dev/null 2>&1; echo "$?" "$([[ -e $T/kept/self ]] && echo there)")" "1 "

check "packages: a failure of apt is named as one" \
  "$(run 'GO=(lib) STAY=(); apt-get() { return 1; }; remove_debs || echo 1' | tr '\n' ' ')" \
  "Debian's package manager could not remove these packages; they stay: lib 1 "

mkdir -p "$T/cut/look"
CUT='LOOK=$T/cut/look STAGE=$T/cut/new OLD=$T/cut/old; : >"$LOOK/$MARKER"; rm -rf "$STAGE"; make_own "$STAGE"; printf "deb=one\n" >"$LOOK/state"; printf "deb=one\ndeb=two\n" >"$STAGE/state"; installed() { :; }'
check "cut off: what only the interrupted run recorded is found" "$(run "$CUT; find_left; echo \"\${LEFT_DEBS[*]}\"")" two
check "cut off: a folder that is not the script's is not read" "$(run "$CUT; rm \"\$STAGE/\$MARKER\"; find_left; echo \"[\${LEFT_DEBS[*]}]\"")" "[]"
check "cut off: the record outlives a run that ends early" \
  "$(run "$CUT; CACHE=\$T/cut/none; find_left; (cleanup); cat \"\$STAGE/state\"")" deb=two
check "cut off: once a look has the record, no folder is left" \
  "$(run "$CUT; CACHE=\$T/cut/none; find_left; echo deb=two >>\"\$LOOK/state\"; (cleanup); [[ -e \$STAGE ]] || echo gone")" gone
check "cut off: the new look takes the record over, without a package that is gone" \
  "$(run "$CUT; find_left; LEFT_DEBS+=(three); installed() { [[ \$1 != three ]]; }; VERSIONS=(x) SERIES=s RELEASE=1 ENDED= SHELL_MAJOR=1; write_state; grep ^deb= \"\$STAGE/state\" | tr '\n' ' '")" "deb=one deb=two "
check "cut off: packages that cannot be removed again stay in the record" \
  "$(run "$CUT; CACHE=\$T/cut/none NEW_DEBS=(two); sort_debs() { GO=(two) STAY=(); }; apt-get() { return 1; }; (cleanup) >/dev/null; cat \"\$STAGE/state\"")" deb=two

printf 'no_terminal=term\n' >"$T/kept/look/state"
ASK='LOOK=$T/kept/look DEBS=(); ask() { echo asked; return 1; }'
check "terminal: a remembered no is not asked again" "$(run "$ASK; WANT_TERMINAL=term; offer_terminal; echo \$NO_TERMINAL")" term
check "terminal: another terminal is asked about" "$(run "$ASK; WANT_TERMINAL=other; offer_terminal" </dev/null | grep -c asked)" 1
check "terminal: without a terminal to answer on, no is not remembered" \
  "$(run "$ASK; WANT_TERMINAL=other; offer_terminal >/dev/null; echo \"[\$NO_TERMINAL]\"" </dev/null)" "[]"

if command -v dconf >/dev/null; then
  dconf compile "$R/.config/dconf/ulook" "$R/src"
  check "reset: when the settings cannot be read again, none is lost" \
    "$(run "$RESET; before=\$(cksum <\"\$RESET_HOME/.config/dconf/ulook\"); RESET_PATHS=(/org/sample/desk/theme); user_dconf() { return 1; }
      (rebuild_settings) >/dev/null 2>&1 || echo 1; [[ \$before == \$(cksum <\"\$RESET_HOME/.config/dconf/ulook\") ]] && echo 0" | tr '\n' ' ')" "1 0 "
fi

check "no matching release: the remaining steps are shown, and that the look stays" \
  "$(run 'LOOK=$T/kept/look SHELL_MAJOR=9; keep_look' | grep -cE '^([3-7]\. |Nothing to do|No official Ubuntu release)')" 10

# The list of custom shortcuts at a reset: the user's own stay, the look's own comes back (D94).
if command -v dconf >/dev/null; then
  Q=$T/short
  mkdir -p "$Q/look/dconf/defaults.d" "$Q/look/share/glib-2.0/schemas" "$Q/src" "$Q/.config/dconf"
  printf 'user-db:ulook\n' >"$Q/look/dconf/own"
  printf "[s]\ncustom-keybindings=['/s/custom-keybindings/ulook/']\n\n[s/custom-keybindings/ulook]\nbinding='a'\n" >"$Q/look/dconf/defaults.d/00"
  # Resets a database with the given list; prints what is left of it.
  short() {
    printf "[s]\ncustom-keybindings=%s\n\n[s/custom-keybindings/custom0]\nbinding='mine'\n\n[s/custom-keybindings/ulook]\nbinding='b'\n" "$1" >"$Q/src/db"
    dconf compile "$Q/.config/dconf/ulook" "$Q/src"
    run "${RESET//reset/short}; reset_consent >/dev/null; clear_settings >/dev/null; user_dconf u 0 dump /" | grep . | tr '\n' ' '
  }
  OWN="[s/custom-keybindings/custom0] binding='mine' "
  check "shortcuts: the user's own stay in the list, the look's returns to its first state" \
    "$(short "['/s/custom-keybindings/ulook/', '/s/custom-keybindings/custom0/']")" \
    "[s] custom-keybindings=['/s/custom-keybindings/ulook/', '/s/custom-keybindings/custom0/'] $OWN"
  check "shortcuts: the look's own, removed by the user, comes back beside them" \
    "$(short "['/s/custom-keybindings/custom0/']")" \
    "[s] custom-keybindings=['/s/custom-keybindings/ulook/', '/s/custom-keybindings/custom0/'] $OWN"
  check "shortcuts: a list without any of the user's is cleared" "$(short '@as []')" "$OWN"
fi

# ---- 1.0.5: libraries the extensions import (D95), the Shell's own icons (D96)

I=$T/imp
mkdir -p "$I/lib/x/girepository-1.0" "$I/pkg/usr/share/gnome-shell/extensions/ding@rastersoft.com" "$I/pkg/usr/share/gnome-shell/extensions/other@snap" "$I/pkg/DEBIAN"
: >"$I/lib/x/girepository-1.0/Gio-2.0.typelib"
printf "import Gio from 'gi://Gio';\nawait import('gi://Sample');\nconst X = imports.gi.Older;\n" >"$I/pkg/usr/share/gnome-shell/extensions/ding@rastersoft.com/a.js"
printf "import S from 'gi://Snapd';\n" >"$I/pkg/usr/share/gnome-shell/extensions/other@snap/a.js"
printf 'Package: extpkg\nVersion: 1\nArchitecture: all\nMaintainer: x <x@x>\nDescription: x\n' >"$I/pkg/DEBIAN/control"
dpkg-deb --root-owner-group -b "$I/pkg" "$I/ext.deb" >/dev/null
IMP='TYPELIB_ROOT=$T/imp/lib EXT_PKGS=(extpkg); verified() { :; }; deb_file() { echo "$T/imp/ext.deb"; }'
check "libraries: what a taken extension imports and the machine lacks is found; others are not read" \
  "$(run "$IMP; missing_imports | tr '\n' ' '")" "Older Sample "
check "libraries: an extension package that is not in the cache is passed over, not downloaded" \
  "$(run "$IMP; verified() { return 1; }; papt() { echo fetched; }; missing_imports | wc -l")" 0
AVAIL='papt() { printf "Package: gir1.2-sample-glib-0.4\nTask: first, ubuntu-desktop\n\nPackage: gir1.2-far-1.0\nTask: ubuntu-desktop-raspi\n\nPackage: gir1.2-snapsample-1\nTask: ubuntu-desktop\n\nPackage: tool\nTask: ubuntu-desktop\n"; }'
check "libraries: Ubuntu's desktop is recognised by the whole name of its task" \
  "$(run "$AVAIL; desktop_libs | tr '\n' ' '")" "gir1.2-sample-glib-0.4 gir1.2-snapsample-1 "
ADD="$AVAIL; installed() { return 1; }; apt-cache() { :; }; DEBS=(one)"
check "libraries: the package is found by the library's name" \
  "$(run "$ADD; missing_imports() { printf 'Older\nSample\n'; }; add_imported; echo \"\${DEBS[*]}\"")" "one gir1.2-sample-glib-0.4"
check "libraries: none for snap (rule 2)" \
  "$(run "$ADD; missing_imports() { echo Snapsample; }; add_imported; echo \"\${DEBS[*]}\"")" one
check "libraries: one that Debian does not have is passed over" \
  "$(run "$ADD; apt-cache() { return 100; }; missing_imports() { echo Sample; }; add_imported; echo \"\${DEBS[*]}\"")" one
check "libraries: with nothing missing Ubuntu's list is not read" \
  "$(run "$ADD; desktop_libs() { echo read; }; missing_imports() { :; }; add_imported; echo \"\${DEBS[*]}\"")" one

mkdir -p "$T/look.new/entry"
LATE='FETCH=(x) DEBS=(one) NEW_DEBS=(one); add_imported() { DEBS+=(two); }; simulate_debs() { NEW_DEBS=(one two); }'
check "libraries: one found after the download is named and asked for" \
  "$(run "$LATE; ask() { return 0; }; late_debs | grep -cE '^ *(one|two)\$'; late_debs >/dev/null; echo \"\${DEBS[*]}\"" | tr '\n' ' ')" "1 one two "
check "libraries: a no ends the run with 3" \
  "$(run "$LATE; ask() { return 1; }; (late_debs >/dev/null) || echo \$?")" 3
check "libraries: without a download nothing is asked" \
  "$(run "$LATE; FETCH=(); late_debs; echo \"\${DEBS[*]}\"")" one
ICONS='entry_new() { printf "[Desktop Entry]\nExec=env A=1 /usr/bin/x\n" >"$STAGE/entry/sample.desktop"; }; entry_new
  gresource() { case $1 in list) printf "/org/g/icons/scalable/a/one.svg\n/org/g/icons/scalable/b/two.svg\n" ;; extract) printf "%s" "${3##*/}" ;; esac; }
  SESSION=sample MODE=sample'
check "icons: the pictures of the unreachable resource are placed under their own paths" \
  "$(run "$ICONS; make_shell_icons; cd \$STAGE/\$OVERLAY_DIR && find . -type f | sort | tr '\n' ' '; cat org/g/icons/scalable/b/two.svg")" \
  "./org/g/icons/scalable/a/one.svg ./org/g/icons/scalable/b/two.svg two.svg"
check "icons: the session entry names their common folder, read from the resource" \
  "$(run "$ICONS; make_shell_icons; grep -c \"^Exec=env G_RESOURCE_OVERLAYS=/org/g/icons/scalable=\$LOOK/resources/org/g/icons/scalable A=1 /usr/bin/x\$\" \$STAGE/entry/sample.desktop")" 1
check "icons: a resource of style sheets is left alone" \
  "$(run "$ICONS; gresource() { echo /org/gnome/shell/theme/x.css; }; make_shell_icons; grep -c OVERLAYS \$STAGE/entry/sample.desktop")" 0
rm -rf "$T/look.new/resources" "$T/look.new/entry/sample.desktop"

# ---- 1.0.7: the work that is going on is shown (D100)

check "progress: without a terminal only the finished line is shown" \
  "$(run 'work Label done true' | od -c | grep -c '\\r')" 0
if command -v script >/dev/null; then
  live() { script -qec "bash -c 'source $SCRIPT; LOG=$T/none/log; $1'" /dev/null 2>&1 </dev/null; }
  check "progress: on a terminal the label shows before the work is done" \
    "$(live 'doing Label; echo; echo WORK; did done' | tr -d '\r' | tr -s ' ' | grep -n 'working\|WORK' | tr '\n' '|')" "1:Label working...|2:WORK|"
  check "progress: the finished line takes its place, and the log holds it alone" \
    "$(live "LOG=$T/live.log; : >\$LOG; doing Label; did done" | tr '\r' '\n' | grep -v '^ *$' | tail -n 1 | tr -s ' ')$(grep -c working "$T/live.log")" "Label done0"
fi

# ---- 1.0.8: a restart that is still due is remembered (D102)

mkdir -p "$T/due"
DUE='RESTART_MARK=$T/due/mark; [[ ! -e $RESTART_MARK ]] || DUE=1; restart() { echo RESTART; }'
check "restart due: without a change nothing is noted or offered" \
  "$(run "$DUE; finish; [[ ! -e \$RESTART_MARK ]] && echo clean")" clean
check "restart due: a change is noted and the restart offered" \
  "$(run "$DUE; note_change; finish; [[ -e \$RESTART_MARK ]] && echo noted" | tr '\n' ' ')" "RESTART noted "
check "restart due: without a restart since, the next run offers it again" \
  "$(run "$DUE; finish" | grep -c 'RESTART\|earlier change')" 2
check "restart due: a reset without a look offers it too" \
  "$(run "$DUE; calling_user() { echo u 1 /h; }; LOOK=$T/none; cmd_reset; finish" | grep -c RESTART)" 1
check "restart due: it is announced in place of the possible one" \
  "$(run "$DUE; announce_restart" | grep -c 'earlier change')" 1
rm "$T/due/mark"
check "restart due: after a restart nothing is offered" "$(run "$DUE; finish; echo end")" end

# ---- 1.0.9: the note is written before the change (D104)

CUTOFF='mkdir -p "$T/cutoff"; LOOK=$T/cutoff/look STAGE=$T/cutoff/new OLD=$T/cutoff/old RESTART_MARK=$T/cutoff/mark SELF=$T/cutoff/self
  ENTRY_DIR=$T/cutoff/entry UNIT_DIR=$T/cutoff/unit APPARMOR_DIR=$T/cutoff/aa SESSION=sample DROPIN=d
  build() { make_own "$STAGE"; mkdir -p "$STAGE"/{entry,unit,share}; echo e >"$STAGE/entry/sample.desktop"; echo "$1" >"$STAGE/share/icon"; echo "pkg=$1" >"$STAGE/state"; }'
run "$CUTOFF; build old; activate; rm \"\$RESTART_MARK\"" >/dev/null
check "cut off: the same look again leaves no note" \
  "$(run "$CUTOFF; build old; activate >/dev/null; echo \$CHANGED; ls \"\$RESTART_MARK\"" 2>/dev/null)" 0
run "$CUTOFF; build new; place() { kill -9 \$BASHPID; }; activate" >/dev/null 2>&1
check "cut off: a run killed right after the switch has left the note" \
  "$(cat "$T/cutoff/look/share/icon") $([[ -e $T/cutoff/mark ]] && echo noted)" "new noted"
check "cut off: a Debian package of a cut-off run counts as a change" \
  "$(run "$CUTOFF; rm \"\$RESTART_MARK\"; LEFT_DEBS=(lib); build new; activate >/dev/null; echo \$CHANGED")" 1
check "cut off: a reset notes the change before the first setting is cleared" \
  "$(run "$CUTOFF; rm -f \"\$RESTART_MARK\"; RESET_USER=u RESET_PATHS=(/a); rebuild_settings() { [[ -e \$RESTART_MARK ]] && echo noted; exit 1; }; clear_settings" | grep -c noted)" 1

check "cut off: a package that never came to be installed leaves the record" \
  "$(run "$CUTOFF; LEFT_DEBS=(never there); installed() { [[ \$1 == there ]]; }; VERSIONS=() SERIES=s RELEASE=1 ENDED= SHELL_MAJOR=1; make_own \"\$STAGE\"; write_state; echo \"\${LEFT_DEBS[*]}\"")" there

# ---- 1.0.9: packages on hold (D106) and a proxy (D107)

check "hold: a package on hold is an installed one, a removed one is not" \
  "$(run 'dpkg-query() { echo "$S "; }; for S in ii hi ri rc un hn; do installed x && printf "%s " "$S"; done; true')" "ii hi ri "
check "hold: a package on hold stays at an uninstall, the others go" \
  "$(run 'installed() { :; }; apt-get() { [[ " $* " != *" held "* ]] || { printf "Remv held\n"; return 100; }; shift 3; printf "Remv %s\n" "$@"; }
    sort_debs one held two; echo "${GO[*]}|${STAY[*]}"')" "one two|held"
check "proxy: the one set for Debian's package manager is taken over, nothing else" \
  "$(run 'CACHE=$T/proxy; for_apt() { :; }; apt-config() { printf "%s\n" "APT \"\";" "Acquire::http::Proxy \"http://p:1\";" "Acquire::Retries \"9\";"; }
    private_apt; tail -n 1 "$CACHE/apt.conf"; grep -c "p:1\|Retries" "$CACHE/apt.conf"' | tr '\n' ' ')" 'Acquire::http::Proxy "http://p:1"; 1 '

check "old copy: the one the script placed is removed, a foreign one stays" \
  "$(run 'CACHE=$T/oldcopy; make_own "$CACHE"; echo new >"$CACHE/$NAME.new"; for c in new other; do echo $c >"$T/oldself"; ! own_copy "$T/oldself" || rm -f "$T/oldself"; [[ -e $T/oldself ]] && echo "$c stays" || echo "$c gone"; done' | tr '\n' ' ')" "new gone other stays "

check "proxy: the file that can hold its password is readable by the administrator only" \
  "$(run 'CACHE=$T/proxy; for_apt() { :; }; chmod 644 "$CACHE/apt.conf"; private_apt; stat -c %a "$CACHE/apt.conf"')" 600

# A look with its paths, removed by a stand-in for the administrator.
W=$T/gone
mkdir -p "$W/look" "$W/cache" "$W/out/made" "$W/home/.config/dconf"
touch "$W/look/.ulook" "$W/cache/.ulook" "$W/out/made/unit" "$W/out/entry" "$W/out/foreign" "$W/home/.config/dconf/ulook" "$W/home/.config/dconf/user"
printf '%s\n' "$W/out/made/" "$W/out/made/unit" "$W/out/entry" >"$W/look/manifest"
printf 'series=s\nrelease=1\nshell_major=1\n' >"$W/look/state"
GONE='LOOK=$T/gone/look STAGE=$T/gone/new OLD=$T/gone/old CACHE=$T/gone/cache LOG=$T/gone/log LOCK=$T/gone/lock RESTART_MARK=$T/restart-mark
  OWN_DIRS=("$LOOK" "$STAGE" "$OLD" "$CACHE"); system_info() { :; }; restart() { echo RESTART; }; calling_user() { echo "u 1 $T/gone/home"; }'
check "uninstall: a no changes nothing" "$(run "$GONE; need_consent() { exit 3; }; cmd_uninstall" >/dev/null; echo "$? $([[ -e $W/look && -e $W/out/entry ]] && echo there)")" "3 there"
run "$GONE; need_consent() { :; }; cmd_uninstall; finish" >"$T/gone.txt"
check "uninstall: the session entry goes first, the restart was announced and follows" \
  "$(grep -E 'removed$|RESTART|machine restarts' "$T/gone.txt" | sed "s|$W||g; s/  */ /g" | sed -n '1s/ at the end.*//p; 2p; $p' | tr '\n' '|')" \
  "If the run changes the look, the machine restarts| /out/entry removed|RESTART|"
check "uninstall: a running settings service is emptied before its file is removed" \
  "$(mkdir -p "$W/look/dconf" "$W/run/1" && touch "$W/look/.ulook" "$W/look/dconf/own" "$W/home/.config/dconf/ulook"
    python3 -c 'import socket, sys; socket.socket(socket.AF_UNIX).bind(sys.argv[1])' "$W/run/1/bus"
    run "$GONE; RUN_USER=\$T/gone/run; need_consent() { :; }; user_dconf() { [[ -e \$T/gone/home/.config/dconf/ulook ]] && echo \"\$*\" >\$T/gone.reset; }; cmd_uninstall" >/dev/null
    cat "$T/gone.reset"; [[ -e $W/home/.config/dconf/ulook ]] && echo left; rm -rf "$W/run")" "u 1 reset -f /"
check "uninstall: only what the script wrote is gone" "$(cd "$W" && find . -type f | sort | tr '\n' ' ')" "./home/.config/dconf/user ./out/foreign "

check "uninstall: with nothing there it says so, asks nothing and leaves no record" \
  "$(run "$GONE; log x; ask() { echo ASKED; }; cmd_uninstall" | grep -cE '^Nothing is installed|ASKED')$([[ -e $W/log ]] && echo log)" 1

# ----------------------------------------------------------------- result

printf '%s passed, %s failed\n' "$PASS" "$FAIL"
((FAIL == 0))
