{ config, lib, pkgs, ... }:
let
  cfg = config.macNix;
  pear = import ../packages/pearos.nix { inherit pkgs; };
  useHyprland = cfg.session == "hyprland";
in
{
  options.macNix = {
    user = lib.mkOption {
      type = lib.types.str;
      description = "An existing normal user account that receives the desktop layout.";
    };

    session = lib.mkOption {
      type = lib.types.enum [ "hyprland" "plasma" ];
      default = "hyprland";
      description = "Desktop session to configure for the MacNix user.";
    };

    pearOS.enable = lib.mkEnableOption "upstream pearOS fonts and the Pafari browser" // {
      default = true;
    };

    plasmaModule = lib.mkOption {
      type = lib.types.deferredModule;
      internal = true;
      description = "The pinned Plasma Manager Home Manager module.";
    };
  };

  config = {
    assertions = [
      {
        assertion = config.users.users.${cfg.user}.isNormalUser or false;
        message = "macNix.user must name a normal user defined in the machine's NixOS configuration.";
      }
    ];

    programs.hyprland.enable = lib.mkIf useHyprland true;
    security.pam.services.hyprlock = lib.mkIf useHyprland { };
    hardware.bluetooth.enable = lib.mkIf useHyprland (lib.mkDefault true);
    services.blueman.enable = lib.mkIf useHyprland (lib.mkDefault config.hardware.bluetooth.enable);
    services.gvfs.enable = lib.mkIf useHyprland (lib.mkDefault true);
    services.udisks2.enable = lib.mkIf useHyprland (lib.mkDefault true);
    programs.thunar.enable = lib.mkIf useHyprland true;
    services.upower.enable = lib.mkIf useHyprland (lib.mkDefault true);
    services.desktopManager.plasma6.enable = lib.mkIf (!useHyprland) true;
    services.displayManager.sddm.enable = lib.mkDefault (!config.services.displayManager.gdm.enable);
    services.displayManager.sddm.wayland.enable = lib.mkDefault true;

    security.rtkit.enable = lib.mkDefault true;
    services.pipewire = {
      enable = lib.mkDefault true;
      alsa.enable = lib.mkDefault true;
      pulse.enable = lib.mkDefault true;
    };

    fonts = lib.mkIf cfg.pearOS.enable {
      packages = [ pear.font ];
      fontconfig.defaultFonts.sansSerif = lib.mkBefore [ "Inter Variable" ];
    };

    programs.firefox.enable = lib.mkDefault true;

    home-manager = {
      useGlobalPkgs = lib.mkDefault true;
      useUserPackages = lib.mkDefault true;

      users.${cfg.user} = {
        imports =
          if useHyprland then
            [ ./hyprland.nix ]
          else
            [ cfg.plasmaModule ./plasma.nix ];
        home.packages = lib.mkIf cfg.pearOS.enable [ pear.pafari ];
        home.stateVersion = lib.mkDefault config.system.stateVersion;
      };
    };
  };
}
