# MacNixConfig

MacNixConfig is a NixOS 26.11 profile for a Plasma 6 Wayland desktop. It combines a full-width top bar, a centered floating dock, and keyboard search with Breeze styling and a sea-green accent.

- Press **Super+Space** to search for apps, files, and commands with KRunner.
- Press **Super+W** for the window and workspace overview. Plasma also supports touchpad gestures on supported hardware.
- The top bar shows the current application's menu when the application exports it. Other apps keep their menus in their own windows.
- The dock starts with Dolphin, Firefox, and Konsole and can dodge windows that overlap it.

## Install

Start with NixOS installed and a normal desktop user account. A minimal NixOS 26.11 install is the simplest starting point. On each computer, run as that user.

```sh
git clone https://github.com/sahastasai/MacNixConfig.git
cd MacNixConfig
sh install.sh
```

The script copies that computer's generated NixOS configuration, builds a new generation, and sets it as the next boot default. It prompts for sudo and lets you choose when to reboot. Select **Plasma** at the login screen if multiple sessions are available. You can choose the previous NixOS generation from the boot menu to roll back.

Separate clones can both use the default slot. If you keep two machine profiles in one checkout, use `sh install.sh second` for the second slot. Each machine keeps the hostname, bootloader, disk settings, and `system.stateVersion` from its NixOS configuration.

## Update or customize

Run `git pull`, then `sh install.sh` again. The script reuses the files in `machines/first/` or `machines/second/`, so you can edit them locally. Git ignores these directories. Back them up separately if you want to preserve your machine settings.

If your NixOS configuration imports additional files, copy those dependencies into the machine directory with the same relative paths before building. For an existing flake that already manages Home Manager or a display manager other than GDM or SDDM, integrate `nixosModules.default` directly and reconcile the settings there. The module defaults to SDDM when GDM is disabled.
