{ pkgs, ... }:
{
  home.packages = with pkgs.kdePackages; [
    dolphin
    konsole
  ];

  programs.plasma = {
    enable = true;

    workspace = {
      theme = "breeze-dark";
      colorScheme = "BreezeDark";
      iconTheme = "breeze-dark";
      cursor.theme = "Breeze_Snow";
    };

    kwin.virtualDesktops = {
      rows = 1;
      names = [ "Desktop 1" "Desktop 2" "Desktop 3" ];
    };

    shortcuts = {
      "services/org.kde.krunner.desktop"."_launch" = [ "Meta+Space" "Alt+Space" "Alt+F2" "Search" ];
      kwin.Overview = "Meta+W";
    };

    configFile.kdeglobals.General.AccentColor = "99,183,175";

    panels = [
      {
        location = "top";
        height = 30;
        lengthMode = "fill";
        widgets = [
          "org.kde.plasma.kickoff"
          "org.kde.plasma.appmenu"
          { panelSpacer.expanding = true; }
          "org.kde.plasma.systemtray"
          "org.kde.plasma.digitalclock"
        ];
      }
      {
        location = "bottom";
        alignment = "center";
        height = 56;
        floating = true;
        lengthMode = "fit";
        hiding = "dodgewindows";
        widgets = [
          {
            iconTasks.launchers = [
              "applications:org.kde.dolphin.desktop"
              "applications:firefox.desktop"
              "applications:org.kde.konsole.desktop"
            ];
          }
        ];
      }
    ];
  };
}
