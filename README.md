# MacNixConfig

MacNixConfig is a NixOS 26.11 profile for a Plasma 6 Wayland desktop. It combines a full-width top bar, a centered floating dock, and keyboard search with Breeze styling and a sea-green accent.

- Press **Super+Space** to search for apps, files, and commands with KRunner.
- Press **Super+W** for the window and workspace overview. Plasma also supports touchpad gestures on supported hardware.
- The top bar shows the current application's menu when the application exports it. Other apps keep their menus in their own windows.
- The dock starts with Dolphin, Firefox, and Konsole and can dodge windows that overlap it.

## Use on two computers

Install NixOS on each machine first. A minimal NixOS 26.11 install with a normal user account is the simplest starting point. Keep the files the installer generated for that machine. They contain its disk UUIDs, bootloader settings, architecture, and account configuration.

Clone this repository on each computer. For a private repository, authenticate with GitHub CLI first or use your configured SSH access.

```sh
gh repo clone sahastasai/MacNixConfig
cd MacNixConfig
```

Run the following as your normal user. Use `slot=first` on the first computer and `slot=second` on the second. The example assumes the installer generated `/etc/nixos/configuration.nix` and `/etc/nixos/hardware-configuration.nix`. If your configuration imports other files, copy those dependencies into the same relative paths.

```sh
slot=first
mkdir -p "machines/$slot"
cp -n /etc/nixos/configuration.nix /etc/nixos/hardware-configuration.nix "machines/$slot/"
if [ ! -e "machines/$slot/profile.nix" ]; then
  printf '{ macNix.user = "%s"; }\n' "$(id -un)" > "machines/$slot/profile.nix"
fi
```

Keep each machine's `networking.hostName` distinct in its copied `configuration.nix`. If the current configuration already manages Home Manager or a display manager other than GDM or SDDM, integrate `nixosModules.default` into that flake and reconcile the existing settings before switching. The module defaults to SDDM when GDM is disabled.

Build locally, then make the resulting generation the next boot default. The `path:` reference includes the ignored machine files. Build as your normal user and use sudo for the boot-generation change.

```sh
nix --extra-experimental-features 'nix-command flakes' build "path:$PWD#nixosConfigurations.$slot.config.system.build.toplevel"
sudo nixos-rebuild boot --flake "path:$PWD#$slot"
```

Reboot and select **Plasma** at the login screen if multiple sessions are available. To return to the previous NixOS generation, select it in the boot menu.

The machine folders are ignored by Git. Back them up separately if you want to reuse their hardware and boot settings. To update the shared desktop on either machine, pull the repository and repeat the build and boot commands. Keep the machine's existing `system.stateVersion`.
