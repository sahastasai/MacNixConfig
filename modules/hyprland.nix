{ pkgs, ... }:
let
  tools = import ./session-tools.nix { inherit pkgs; };
  lockCommand = "${pkgs.procps}/bin/pgrep -x hyprlock >/dev/null || ${pkgs.hyprlock}/bin/hyprlock";

  wallpaper = pkgs.runCommand "macnix-estuary.png" {
    nativeBuildInputs = [ pkgs.librsvg ];
  } ''
    rsvg-convert ${../assets/estuary.svg} > "$out"
  '';
in
{
  home.packages = with pkgs; [
    alacritty
    brightnessctl
    file-roller
    gnome-calculator
    loupe
    mousepad
    networkmanagerapplet
    papers
    nerd-fonts.symbols-only
    tools.settings
    tools.applications
    tools.windows
    tools.screenshot
    tools.session
  ];

  xdg.enable = true;
  xdg.desktopEntries.macnix-settings = {
    name = "System Settings";
    genericName = "Desktop controls";
    exec = "macnix-settings";
    icon = "preferences-system";
    categories = [ "Settings" ];
  };

  gtk = {
    enable = true;
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    colorScheme = "dark";
  };

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;
    configType = "lua";
    extraConfig = builtins.readFile ./desktop.lua + ''
      hl.on("hyprland.start", function()
          hl.exec_cmd("${pkgs.swaybg}/bin/swaybg -i ${wallpaper} -m fill")
          hl.exec_cmd("if systemctl is-active --quiet NetworkManager.service; then ${pkgs.networkmanagerapplet}/bin/nm-applet --indicator; fi")
      end)
    '';
  };

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "sans-serif:size=13";
        prompt = "Search  ";
        width = 46;
        lines = 9;
        horizontal-pad = 18;
        vertical-pad = 14;
        inner-pad = 6;
      };
      colors = {
        background = "162633fa";
        text = "e5edf4ff";
        prompt = "9dc1c6ff";
        input = "e5edf4ff";
        match = "94e0ccff";
        selection = "34505bff";
        selection-text = "f3f9f9ff";
        selection-match = "a2ead8ff";
        border = "789dacf0";
      };
      border = {
        width = 1;
        radius = 14;
      };
    };
  };

  services.mako = {
    enable = true;
    settings = {
      background-color = "#162633";
      text-color = "#e5edf4";
      border-color = "#597d88";
      border-radius = 12;
      default-timeout = 6000;
    };
  };

  services.hypridle = {
    enable = true;
    systemdTarget = "hyprland-session.target";
    settings = {
      general = {
        lock_cmd = lockCommand;
        before_sleep_cmd = lockCommand;
      };
      listener = [
        {
          timeout = 600;
          on-timeout = lockCommand;
        }
      ];
    };
  };

  programs.hyprlock = {
    enable = true;
    settings = {
      general.hide_cursor = true;
      background = {
        monitor = "";
        path = "${wallpaper}";
        blur_passes = 2;
      };
      label = {
        monitor = "";
        text = "$TIME";
        font_family = "sans-serif";
        font_size = 68;
        color = "rgba(e5edf4ff)";
        position = "0, 128";
        halign = "center";
        valign = "center";
      };
      input-field = {
        monitor = "";
        size = "280, 52";
        position = "0, 0";
        halign = "center";
        valign = "center";
      };
    };
  };

  imports = [ ./waybar.nix ];
}
