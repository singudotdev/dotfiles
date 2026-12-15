[← Docs](./README.md) · [Fedora](../README.md)

# Login screen: Dracula SDDM theme on Plasma 6.8

**Symptom:** SDDM ignores the theme and shows its built-in one. The log (`journalctl -b | grep sddm-greeter`) says:

```text
Main.qml:204:9: VirtualKeyboardLoader is not a type
```

**Cause:** Plasma 6.8 [removed that component](https://github.com/KDE/plasma-workspace/commit/f1c83d153768faf16a35993465957f3902534e3e) and `Dracula-Plasma6` still uses it. Upstream fix, not merged yet as of December 2026: [dracula/gtk#319](https://github.com/dracula/gtk/pull/319).

**Workaround:** add a stand-in component to the theme, [`sddm/VirtualKeyboardLoader.qml`](../sddm/VirtualKeyboardLoader.qml). It disables the on-screen keyboard on the login screen. `init.sh` does this; by hand, from the `fedora` folder:

```sh
sudo install -m 644 sddm/VirtualKeyboardLoader.qml /usr/share/sddm/themes/Dracula-Plasma6/components/
```

To check it without rebooting, run this and close the window afterwards:

```sh
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/Dracula-Plasma6
```

Reinstalling or updating the theme may remove the file. Other themes fail with the same error, but may need different properties in the stand-in.
