{ lib, osConfig, pkgs, ... }:
let
  tools = import ./session-tools.nix { inherit pkgs; };
  usePearOS = osConfig.macNix.pearOS.enable;
  pear = import ../packages/pearos.nix { inherit pkgs; };
  launcher = glyph: label: command: {
    format = glyph;
    tooltip-format = label;
    on-click = command;
  };
in
{
  programs.waybar = {
    enable = true;
    systemd.enable = true;
    systemd.targets = [ "hyprland-session.target" ];
    style = ./waybar.css;
    settings = [
      {
        name = "macnix-status";
        layer = "top";
        position = "top";
        height = 32;
        modules-left = [ "custom/search" "hyprland/workspaces" ];
        modules-center = [ "hyprland/window" ];
        modules-right = [ "tray" "network" "pulseaudio" "battery" "custom/settings" "clock" "custom/session" ];

        "custom/search" = launcher "󰍉" "Search applications" (lib.getExe pkgs.fuzzel);
        "custom/settings" = launcher "󰒓" "System Settings" (lib.getExe tools.settings);
        "custom/session" = launcher "󰐥" "Session" (lib.getExe tools.session);
        "hyprland/workspaces" = {
          format = "{id}";
          persistent-workspaces."*" = 3;
        };
        "hyprland/window" = {
          format = "{}";
          max-length = 42;
          separate-outputs = true;
        };
        clock = {
          format = "{:%a %b %d  %H:%M}";
          tooltip-format = "{:%A, %B %d, %Y}";
        };
        network = {
          format-wifi = "󰤨";
          format-ethernet = "󰈀";
          format-disconnected = "󰤮";
          tooltip-format-wifi = "{essid} · {signalStrength}%";
        };
        pulseaudio = {
          format = "󰕾 {volume}%";
          format-muted = "󰖁";
          on-click = lib.getExe pkgs.pavucontrol;
        };
        battery = {
          format = "󰁹 {capacity}%";
          format-charging = "󰂄 {capacity}%";
          states.warning = 20;
        };
        tray.spacing = 8;
      }
      {
        name = "macnix-dock";
        layer = "top";
        position = "bottom";
        height = 57;
        margin-bottom = 10;
        modules-center = [
          "custom/apps"
          "custom/files"
          "custom/browser"
          "custom/terminal"
          "custom/settings"
          "wlr/taskbar"
        ];
        "custom/apps" = launcher "󰀻" "Applications" (lib.getExe tools.applications);
        "custom/files" = launcher "󰉋" "Files" "/run/current-system/sw/bin/thunar";
        "custom/browser" =
          if usePearOS then
            launcher "󰖟" "Pafari" (lib.getExe pear.pafari)
          else
            launcher "󰈹" "Firefox" "/run/current-system/sw/bin/firefox";
        "custom/terminal" = launcher "󰆍" "Terminal" (lib.getExe pkgs.alacritty);
        "custom/settings" = launcher "󰒓" "System Settings" (lib.getExe tools.settings);
        "wlr/taskbar" = {
          format = "{icon}";
          icon-size = 24;
          tooltip-format = "{title}";
          on-click = "activate";
          on-click-middle = "close";
        };
      }
    ];
  };
}
