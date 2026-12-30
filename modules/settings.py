#!/usr/bin/env python3

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Adw", "1")
from gi.repository import Adw, Gio, GLib, Gtk


CONTROLS = {
    "Displays": (
        "Arrange and scale connected screens",
        "Display layout",
        "Change the position, resolution, or scale of a display for this session.",
        "wdisplays",
        None,
    ),
    "Network": (
        "Configure internet and VPN access",
        "Connections",
        "Manage Wi-Fi, Ethernet, and VPN profiles.",
        "nm-connection-editor",
        "NetworkManager.service",
    ),
    "Bluetooth": (
        "Pair and manage wireless devices",
        "Paired devices",
        "Connect headphones, mice, keyboards, and other Bluetooth devices.",
        "blueman-manager",
        "bluetooth.service",
    ),
    "Sound": (
        "Adjust devices and app volume",
        "Audio mixer",
        "Choose input and output devices and set volume for each app.",
        "pavucontrol",
        None,
    ),
    "Appearance": (
        "Personalize supported apps",
        "GTK appearance",
        "Choose fonts, icons, and themes for compatible GTK apps.",
        "nwg-look",
        None,
    ),
}


class Settings(Adw.Application):
    def __init__(self):
        super().__init__(application_id="org.macnix.Settings")
        quit_action = Gio.SimpleAction.new("quit", None)
        quit_action.connect("activate", lambda *_: self.quit())
        self.add_action(quit_action)
        self.set_accels_for_action("app.quit", ["<Control>q"])

    def do_activate(self):
        if self.get_active_window():
            self.get_active_window().present()
            return

        Adw.StyleManager.get_default().set_color_scheme(Adw.ColorScheme.PREFER_DARK)
        window = Adw.ApplicationWindow(application=self, title="System Settings")
        window.set_default_size(780, 530)

        pages = Gtk.Stack(hexpand=True, vexpand=True)
        pages.set_transition_type(Gtk.StackTransitionType.CROSSFADE)
        sidebar = Gtk.StackSidebar(stack=pages, width_request=180)

        body = Gtk.Box()
        body.append(sidebar)
        body.append(Gtk.Separator(orientation=Gtk.Orientation.VERTICAL))
        body.append(pages)

        toolbar = Adw.ToolbarView()
        toolbar.add_top_bar(Adw.HeaderBar())
        toolbar.set_content(body)
        window.set_content(toolbar)

        for name, (heading, title, detail, command, service) in CONTROLS.items():
            group = self.add_page(pages, name, heading)
            row = Adw.ActionRow(title=title, subtitle=detail)
            open_button = Gtk.Button(label="Open", valign=Gtk.Align.CENTER)
            open_button.connect("clicked", self.open_control, window, title, command, service)
            row.add_suffix(open_button)
            row.set_activatable_widget(open_button)
            group.add(row)

        shortcuts = self.add_page(pages, "Shortcuts", "Navigate with the keyboard or trackpad")
        for title, shortcut in (
            ("Find an app", "Super + Space"),
            ("Browse installed apps", "Super + A"),
            ("Find an open window", "Super + Tab"),
            ("Switch workspace", "Three-finger swipe or Super + 1–9"),
            ("Copy a screenshot", "Super + Shift + 4"),
            ("Lock the screen", "Super + Ctrl + Q"),
        ):
            shortcuts.add(Adw.ActionRow(title=title, subtitle=shortcut))

        window.present()

    @staticmethod
    def add_page(stack, name, heading):
        page = Adw.PreferencesPage()
        group = Adw.PreferencesGroup(title=name, description=heading)
        page.add(group)
        stack.add_titled(page, name.lower(), name)
        return group

    @staticmethod
    def open_control(_button, window, title, command, service):
        try:
            if service:
                status = Gio.Subprocess.new(
                    ["systemctl", "is-active", "--quiet", service],
                    Gio.SubprocessFlags.NONE,
                )
                status.wait(None)
                if not status.get_successful():
                    if service == "NetworkManager.service":
                        message = "This system manages networking through its NixOS configuration."
                    else:
                        message = "Bluetooth is unavailable on this system."
                    raise RuntimeError(message)
            Gio.Subprocess.new([command], Gio.SubprocessFlags.NONE)
        except (GLib.Error, RuntimeError) as error:
            notice = Adw.AlertDialog(heading=f"Could not open {title}", body=str(error))
            notice.add_response("close", "Close")
            notice.present(window)


if __name__ == "__main__":
    raise SystemExit(Settings().run())
