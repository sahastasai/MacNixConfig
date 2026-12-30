{ pkgs }:
{
  settings =
    let
      python = pkgs.python3.withPackages (packages: [ packages.pygobject3 ]);
      controls = with pkgs; [ networkmanagerapplet blueman pavucontrol wdisplays nwg-look systemd ];
    in
    pkgs.stdenvNoCC.mkDerivation {
      pname = "macnix-settings";
      version = "1.0";
      dontUnpack = true;
      nativeBuildInputs = with pkgs; [ gobject-introspection wrapGAppsHook4 ];
      buildInputs = with pkgs; [ gtk4 libadwaita ];
      installPhase = ''
        runHook preInstall
        install -Dm755 ${./settings.py} "$out/bin/macnix-settings"
        substituteInPlace "$out/bin/macnix-settings" \
          --replace-fail '#!/usr/bin/env python3' '#!${python}/bin/python3'
        runHook postInstall
      '';
      preFixup = ''
        gappsWrapperArgs+=(--prefix PATH : ${pkgs.lib.makeBinPath controls})
      '';
      meta.mainProgram = "macnix-settings";
    };

  applications = pkgs.writeShellApplication {
    name = "macnix-apps";
    runtimeInputs = [ pkgs.nwg-drawer ];
    text = ''
      exec nwg-drawer -ovl -nofs -c 6 -is 48 -spacing 20 -term alacritty -i Adwaita \
        -mt 76 -mb 88 -ml 48 -mr 48 -s ${./drawer.css} \
        -pblock "hyprlock" -pbsleep "macnix-session" -pbexit "macnix-session" \
        -pbreboot "macnix-session" -pbpoweroff "macnix-session"
    '';
  };

  windows = pkgs.writeShellApplication {
    name = "macnix-windows";
    runtimeInputs = with pkgs; [ jq fuzzel ];
    text = ''
      clients=$(hyprctl -j clients | jq -c '
        [.[] | select(.mapped and (.hidden | not))]
        | sort_by(.workspace.id, .class, .title)
      ')
      if [[ "$clients" == '[]' ]]; then
        exit 0
      fi
      selected=$(jq -r '.[] | "\(.workspace.name)  ·  \(.class)  ·  \(.title)" | gsub("[[:cntrl:]]"; " ")' <<< "$clients" \
        | fuzzel --dmenu --index --prompt="Windows  ") || exit 0
      [[ "$selected" =~ ^[0-9]+$ ]] || exit 0
      address=$(jq -er --argjson index "$selected" '.[$index].address | select(test("^0x[0-9a-fA-F]+$"))' <<< "$clients")
      hyprctl dispatch "hl.dsp.focus({ window = \"address:$address\" })" >/dev/null
    '';
  };

  session = pkgs.writeShellApplication {
    name = "macnix-session";
    runtimeInputs = with pkgs; [ zenity systemd hyprlock ];
    text = ''
      selection=$(zenity --list --title="Session" --width=360 --height=270 \
        --column=Action "Lock screen" "Suspend" "Log out" "Restart" "Shut down") || exit 0
      case "$selection" in
        "Lock screen") exec hyprlock ;;
        "Suspend") exec systemctl suspend ;;
        "Log out"|"Restart"|"Shut down")
          zenity --question --title="$selection" --text="$selection now?" || exit 0
          case "$selection" in
            "Log out") exec hyprctl dispatch 'hl.dsp.exit()' ;;
            "Restart") exec systemctl reboot ;;
            "Shut down") exec systemctl poweroff ;;
          esac
          ;;
      esac
    '';
  };

  screenshot = pkgs.writeShellApplication {
    name = "macnix-screenshot";
    runtimeInputs = with pkgs; [ grim slurp wl-clipboard libnotify ];
    text = ''
      region=$(slurp) || exit 0
      grim -g "$region" - | wl-copy --type image/png
      notify-send "Screenshot copied" "Paste it into any app."
    '';
  };
}
