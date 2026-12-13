#!/usr/bin/env python3
"""Set up KDE Plasma 6 + Karousel with my keys and behaviour. See docs/apply.md.

  ./apply.py            apply (takes a backup first)
  ./apply.py --restore  put the shortcuts back as they were in the first backup
"""
import json, os, shutil, subprocess, sys, time
from pathlib import Path

import dbus

HOME = Path.home()
BACKUP = HOME / ".config/kde-keys-backup"
APPS = HOME / ".local/share/applications"

bus = dbus.SessionBus()
accel = dbus.Interface(bus.get_object("org.kde.kglobalaccel", "/kglobalaccel"), "org.kde.KGlobalAccel")

MODS = {"Shift": 0x02000000, "Ctrl": 0x04000000, "Alt": 0x08000000, "Meta": 0x10000000}
NAMED = {"Tab": 0x01000001, "Return": 0x01000004, "Del": 0x01000007, "Print": 0x01000009,
         "Home": 0x01000010, "End": 0x01000011, "Left": 0x01000012, "Up": 0x01000013,
         "Right": 0x01000014, "Down": 0x01000015, "PgUp": 0x01000016, "PgDown": 0x01000017,
         "Space": 0x20, "Plus": 0x2b, "F4": 0x01000033}


def code(seq):
    *mods, key = seq.split("+")
    value = NAMED.get(key) or ord(key.upper())
    for m in mods:
        value |= MODS[m]
    return value


def get_keys(action):
    return [int(s[0][0]) for s in accel.shortcutKeys(action) if s[0][0]]


def set_keys(action, keys):
    seqs = [dbus.Struct([dbus.Array([k, 0, 0, 0], signature="i")], signature="ai") for k in keys]
    accel.setForeignShortcutKeys(action, dbus.Array(seqs, signature="(ai)"))


def all_actions():
    for component in accel.allMainComponents():
        for a in accel.allActionsForComponent(component):
            yield [str(x) for x in a]


# (component, action) -> keys
BINDS = {}


def bind(component, action, *keys):
    BINDS[(component, action)] = list(keys)


def karousel(name, *keys):
    bind("kwin", "karousel-" + name, *keys)


def kwin(name, *keys):
    bind("kwin", name, *keys)


# Focus and movement
for d, arrow, vim in (("left", "Left", "H"), ("down", "Down", "J"), ("up", "Up", "K"), ("right", "Right", "L")):
    karousel("focus-" + d, f"Meta+{arrow}", f"Meta+{vim}")
karousel("column-move-left", "Meta+Shift+Left", "Meta+Shift+H")
karousel("column-move-right", "Meta+Shift+Right", "Meta+Shift+L")
karousel("window-move-down", "Meta+Shift+Down", "Meta+Shift+J")
karousel("window-move-up", "Meta+Shift+Up", "Meta+Shift+K")
karousel("focus-start", "Meta+Home")
karousel("focus-end", "Meta+End")
karousel("column-move-start", "Meta+Ctrl+Home")
karousel("column-move-end", "Meta+Ctrl+End")
karousel("window-move-left", "Meta+[")
karousel("window-move-right", "Meta+]", "Meta+.")

# Sizing and layout
karousel("cycle-preset-widths", "Meta+R")
karousel("column-width-decrease", "Meta+-")
karousel("column-width-increase", "Meta+=")
# Shift and = arrive as "+", which zoom would take: it is turned off and unbound
karousel("window-height-increase-down", "Meta+Shift+=", "Meta+Plus")
bind("kwin", "view_zoom_in")
karousel("column-toggle-stacked", "Meta+W")
karousel("window-toggle-floating", "Meta+Shift+Q")
karousel("grid-scroll-focused", "Meta+C")
karousel("screen-switch", "Meta+Ctrl+Return")  # brings the tiling grid to this monitor
kwin("Window Maximize", "Meta+F")
kwin("Window Fullscreen", "Meta+Shift+F")
kwin("Window Close", "Meta+Q", "Alt+F4")
kwin("Overview", "Meta+D", "Meta+Tab")

# Desktops
for n in range(1, 10):
    kwin(f"Switch to Desktop {n}", f"Meta+{n}")
    karousel(f"column-move-to-desktop-{n}", f"Meta+Shift+{n}")
kwin("Switch One Desktop Down", "Meta+PgDown", "Meta+U")
kwin("Switch One Desktop Up", "Meta+PgUp", "Meta+I")
karousel("column-move-to-next-desktop", "Meta+Ctrl+Down", "Meta+Ctrl+U")
karousel("column-move-to-previous-desktop", "Meta+Ctrl+Up", "Meta+Ctrl+I")

# Monitors
kwin("Switch to Screen to the Left", "Meta+Ctrl+Left", "Meta+Ctrl+H")
kwin("Switch to Screen to the Right", "Meta+Ctrl+Right", "Meta+Ctrl+L")
kwin("Switch to Screen Below", "Meta+Ctrl+J")
kwin("Switch to Screen Above", "Meta+Ctrl+K")
for d, arrow, vim in (("to the Left", "Left", "H"), ("Down", "Down", "J"), ("Up", "Up", "K"), ("to the Right", "Right", "L")):
    kwin(f"Window One Screen {d}", f"Meta+Ctrl+Shift+{arrow}", f"Meta+Ctrl+Shift+{vim}")

# System
bind("ksmserver", "Lock Session", "Meta+Alt+L")
bind("ksmserver", "Log Out", "Meta+X", "Meta+Shift+E")
bind("plasmashell", "clear-history", "Meta+Ctrl+V")
bind("plasmashell", "show-on-mouse-pos", "Meta+V")
bind("org_kde_powerdevil", "Turn Off Screen", "Meta+Shift+P")
bind("org.kde.krunner.desktop", "_launch", "Meta+Space", "Alt+Space")
bind("org.kde.spectacle.desktop", "_launch")
bind("org.kde.spectacle.desktop", "RectangularRegionScreenShot", "Print")
bind("org.kde.spectacle.desktop", "FullScreenScreenShot", "Ctrl+Print")
bind("org.kde.spectacle.desktop", "ActiveWindowScreenShot", "Alt+Print")


def find(*programs):
    """Return the first program that exists, or None."""
    for program in programs:
        path = shutil.which(os.path.expanduser(program))
        if path:
            return path
    return None


# My stack is the same on every machine. Only Zed's binary name depends on how it was installed.
ZED = find("zeditor", "~/.local/zed.app/bin/zed") or "zeditor"
QDBUS = find("qdbus6", "qdbus-qt6")

# Launchers: (id, name, command, keys)
LAUNCHERS = [
    ("terminal", "Terminal", "alacritty", ["Meta+T"]),
    ("monitor", "System Monitor", "plasma-systemmonitor", ["Meta+M", "Ctrl+Alt+Del"]),
    ("brave", "Brave", "brave-origin", ["Meta+B"]),
    ("zed", "Zed", ZED, ["Meta+Z"]),
    ("notes", "Notes", f"{ZED} {HOME}/notes.md", ["Meta+Shift+N"]),
    ("workspace-rename", "Rename Desktop", str(Path(__file__).resolve().parent / "rename-desktop.sh"), ["Ctrl+Shift+R"]),
]


def check_requirements():
    missing = [tool for tool in ("kwriteconfig6", "kbuildsycoca6", "kdialog") if not find(tool)]
    if not QDBUS:
        missing.append("qdbus6")
    if missing:
        sys.exit("Missing commands: " + ", ".join(missing))
    scripts = (HOME / ".local/share/kwin/scripts/karousel", Path("/usr/share/kwin/scripts/karousel"))
    if not any(path.is_dir() for path in scripts):
        sys.exit("Karousel is not installed. Install it first (see docs/apply.md).")


def backup():
    BACKUP.mkdir(parents=True, exist_ok=True)
    stamp = time.strftime("%Y%m%d-%H%M%S")
    for name in ("kglobalshortcutsrc", "kwinrc"):
        shutil.copy2(HOME / ".config" / name, BACKUP / f"{name}.{stamp}")
    original = BACKUP / "shortcuts.json"
    if not original.exists():
        original.write_text(json.dumps([[a, get_keys(a)] for a in all_actions()], indent=1))


def restore():
    saved = json.loads((BACKUP / "shortcuts.json").read_text())
    known = {(a[0], a[1]) for a, _ in saved}
    for a in all_actions():
        if (a[0], a[1]) not in known:
            set_keys(a, [])
    for a, keys in saved:
        set_keys(a, keys)


def setup_launchers():
    APPS.mkdir(parents=True, exist_ok=True)
    for ident, name, command, keys in LAUNCHERS:
        if not find(command.split()[0]):
            print(f"WARNING: {name} ({', '.join(keys)}) is bound, but {command.split()[0]} is not installed")
        desktop = f"net.local.dotfiles-{ident}.desktop"
        (APPS / desktop).write_text(
            f"[Desktop Entry]\nType=Application\nName={name}\nExec={command}\n"
            "NoDisplay=true\nStartupNotify=false\nX-KDE-GlobalAccel-CommandShortcut=true\n")
        bind(desktop, "_launch", *keys)
    subprocess.run(["kbuildsycoca6"], check=True, capture_output=True)
    for ident, name, _, _ in LAUNCHERS:
        register([f"net.local.dotfiles-{ident}.desktop", "_launch", name, name])


def register(action):
    """Register a launcher. KDE sometimes ignores the first try, so wait until it shows up."""
    for _ in range(20):
        accel.doRegister(action)
        # 2 = SetPresent: without it the launcher is registered but has no action.
        accel.setShortcutKeys(action, dbus.Array([], signature="(ai)"), dbus.UInt32(2))
        if accel.allActionsForComponent(action):
            return
        time.sleep(0.5)


def setup_desktops():
    obj = bus.get_object("org.kde.KWin", "/VirtualDesktopManager")
    props = dbus.Interface(obj, "org.freedesktop.DBus.Properties")
    iface = "org.kde.KWin.VirtualDesktopManager"
    vdm = dbus.Interface(obj, iface)
    for n in range(int(props.Get(iface, "count")), 9):
        vdm.createDesktop(dbus.UInt32(n), f"{n + 1}")
    props.Set(iface, "rows", dbus.UInt32(props.Get(iface, "count"), variant_level=1))


def patch_karousel():
    """New windows take half the screen.

    Karousel has no option for this, so add one line to its installed script.
    """
    main_js = HOME / ".local/share/kwin/scripts/karousel/contents/code/main.js"
    marker = "// half-width-default"
    anchor = "            const window = new Window(client, column);\n"
    code = main_js.read_text() if main_js.is_file() else ""
    statement = ("column.setWidth(Math.floor((grid.desktop.tilingArea.width + grid.config.gapsInnerHorizontal) * 0.5"
                 " - grid.config.gapsInnerHorizontal), true);")
    if statement in code:  # already patched
        return
    if code.count(anchor) != 1:
        print("WARNING: could not patch Karousel, new windows keep their own width")
        return
    line = f"            {statement} {marker}\n"
    main_js.write_text(code.replace(anchor, anchor + line))
    print("Karousel patched: log out and back in to load it")


def setup_decoration():
    """A focus ring around windows: an Aurorae theme that is only a 1 px border."""
    shutil.copytree(Path(__file__).resolve().parent / "FocusRing",
                    HOME / ".local/share/aurorae/themes/FocusRing", dirs_exist_ok=True)
    options = {"library": "org.kde.kwin.aurorae.v2", "theme": "__aurorae__svg__FocusRing",
               "BorderSize": "Normal", "BorderSizeAuto": "false"}
    for key, value in options.items():
        subprocess.run(["kwriteconfig6", "--file", "kwinrc", "--group", "org.kde.kdecoration2", "--key", key, value], check=True)


def setup_karousel():
    patch_karousel()
    subprocess.run(["kwriteconfig6", "--file", "kwinrc", "--group", "Plugins", "--key", "karouselEnabled", "true"], check=True)
    subprocess.run(["kwriteconfig6", "--file", "kwinrc", "--group", "Plugins", "--key", "zoomEnabled", "false"], check=True)
    subprocess.run([QDBUS, "org.kde.KWin", "/Effects", "org.kde.kwin.Effects.unloadEffect", "zoom"], check=True, capture_output=True)
    options = {"presetWidths": "33.333%, 50%, 66.667%"}
    for side in ("OuterTop", "OuterBottom", "OuterLeft", "OuterRight", "InnerHorizontal", "InnerVertical"):
        options["gaps" + side] = "8"
    # With less room than this Plasma docks the floating panel, losing its rounded corners
    options["gapsOuterBottom"] = "18"
    for key, value in options.items():
        subprocess.run(["kwriteconfig6", "--file", "kwinrc", "--group", "Script-karousel", "--key", key, value], check=True)
    subprocess.run([QDBUS, "org.kde.KWin", "/Scripting", "org.kde.kwin.Scripting.unloadScript", "karousel"], check=True, capture_output=True)
    subprocess.run([QDBUS, "org.kde.KWin", "/KWin", "reconfigure"], check=True)
    time.sleep(3)


def apply():
    check_requirements()
    backup()
    setup_desktops()
    setup_decoration()
    setup_karousel()
    setup_launchers()

    actions = {(a[0], a[1]): a for a in all_actions()}
    wanted = {code(k) for keys in BINDS.values() for k in keys}
    # Free the keys: no other action keeps them, and Karousel only uses the ones listed here.
    for ident, action in actions.items():
        if ident in BINDS:
            set_keys(action, [])
            continue
        current = get_keys(action)
        kept = [] if ident[1].startswith("karousel-") else [k for k in current if k not in wanted]
        if kept != current:
            set_keys(action, kept)

    failed = []
    for ident, keys in BINDS.items():
        if ident not in actions:
            failed.append(f"action not found: {ident}")
            continue
        set_keys(actions[ident], [code(k) for k in keys])
        got = get_keys(actions[ident])
        missing = [k for k in keys if code(k) not in got]
        if missing:
            failed.append(f"{ident[1]} ({ident[0]}): {', '.join(missing)}")

    print(f"{len(BINDS) - len(failed)}/{len(BINDS)} actions assigned")
    for f in failed:
        print("FAILED:", f)


if __name__ == "__main__":
    restore() if "--restore" in sys.argv else apply()
