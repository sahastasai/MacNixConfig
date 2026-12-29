{ config, lib, ... }:
let
  cfg = config.macNix;
in
{
  options.macNix = {
    user = lib.mkOption {
      type = lib.types.str;
      description = "An existing normal user account that receives the desktop layout.";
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

    services.desktopManager.plasma6.enable = true;
    services.displayManager.sddm.enable = lib.mkDefault (!config.services.displayManager.gdm.enable);
    services.displayManager.sddm.wayland.enable = lib.mkDefault true;

    security.rtkit.enable = lib.mkDefault true;
    services.pipewire = {
      enable = lib.mkDefault true;
      alsa.enable = lib.mkDefault true;
      pulse.enable = lib.mkDefault true;
    };

    programs.firefox.enable = lib.mkDefault true;

    home-manager = {
      useGlobalPkgs = lib.mkDefault true;
      useUserPackages = lib.mkDefault true;

      users.${cfg.user} = {
        imports = [
          cfg.plasmaModule
          ./plasma.nix
        ];
        home.stateVersion = lib.mkDefault config.system.stateVersion;
      };
    };
  };
}
