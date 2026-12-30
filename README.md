# MacNixConfig

MacNixConfig is a NixOS 26.11 desktop built on Hyprland. It brings familiar Mac workflows to a Wayland session with a floating dock, a compact status bar, a keyboard launcher, and an original estuary wallpaper.

## Find your way around

| If you use… | In MacNixConfig |
| --- | --- |
| Dock | Open the app grid, Files, Pafari, Terminal, and System Settings from the translucent dock. Running windows appear alongside them. |
| Spotlight | **Super+Space** searches installed apps. |
| App grid | **Super+A** opens a visual browser of installed apps with search and category filters. |
| App and window switching | **Super+Tab** or **Super+W** opens a searchable list of windows. **Super+Q** closes the focused window. |
| Spaces | Swipe horizontally with three fingers, click the workspace numbers, or press **Super+1–9**. Add **Shift** to move the focused window to a workspace. |
| Finder | **Super+E** opens Thunar for folders, drives, and network locations. |
| System Settings | **Super+Comma** opens the settings hub with a sidebar for Displays, Network, Bluetooth, Sound, Appearance, and shortcut help. Network opens NetworkManager when the system uses it. Display changes apply to the current session. |
| Screenshot selection | **Super+Shift+4** copies a selected area to the clipboard. |
| Lock, sleep, and power | **Super+Ctrl+Q** locks the screen. The top-right session menu offers suspend, log out, restart, and shut down. The idle lock starts after 10 minutes. |

**Super** is the Windows or Command key on most keyboards. Windows float by default. Press **Super+T** to tile the focused window and **Super+F** to toggle fullscreen. The top bar shows the focused window title. App menus stay in their own windows. Pafari, Firefox, Image Viewer, Document Viewer, Calculator, Mousepad, and Archive Manager are included.

Before moving someone over, check the Mac apps and services they use every day. Features such as AirDrop, iMessage, and iCloud Keychain need a separate migration decision. On each computer, try Wi-Fi, Bluetooth, sound, display scaling, sleep, and lock before using it as the daily desktop.

## Install

Start with NixOS installed and a normal desktop user account. A minimal NixOS 26.11 install is the simplest starting point. On each computer, run as that user.

```sh
git clone https://github.com/sahastasai/MacNixConfig.git
cd MacNixConfig
sh install.sh
```

The script copies that computer's generated NixOS configuration, builds the Hyprland desktop with its apps and PearOS components, and sets the new generation as the next boot default. It prompts for sudo and lets you choose when to reboot. Select **Hyprland** at the login screen if multiple sessions are available. Select the previous NixOS generation from the boot menu to roll back.

Separate clones can both use the default slot. If you keep two machine profiles in one checkout, use `sh install.sh second` for the second slot. Each machine keeps the hostname, bootloader, disk settings, and `system.stateVersion` from its NixOS configuration.

## PearOS components on NixOS

`sh install.sh` includes the upstream [Pafari browser](https://github.com/pearOS-archlinux/pafari) and [PearOS Inter font](https://github.com/pearOS-archlinux/pearos-font) from pinned sources. Pafari appears in the Hyprland dock, and Inter Variable becomes the preferred sans-serif font. To opt out, set `macNix.pearOS.enable = false;` in your machine's `profile.nix` before rebuilding.

You can also build the two components separately with `nix build .#pafari .#pearos-inter`. This profile uses the MacNix Hyprland session and NixOS boot and package management. PearOS's KWin effects and Arch-based installer belong to its own desktop and installation stack.

## Update or customize

Run `git pull`, then `sh install.sh` again. The script reuses the files in `machines/first/` or `machines/second/`, so you can edit them locally. Git ignores these directories. Back them up separately if you want to preserve your machine settings.

The previous Plasma layout is available by adding `macNix.session = "plasma";` to the machine's `profile.nix`. If your NixOS configuration imports additional files, copy those dependencies into the machine directory with the same relative paths before building. For an existing flake that manages Home Manager or another display manager, integrate `nixosModules.default` directly and reconcile the settings there. The module defaults to SDDM when GDM is disabled.
