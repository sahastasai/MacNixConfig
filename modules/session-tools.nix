{ pkgs }:
{
  settings = pkgs.writeShellApplication {
    name = "macnix-settings";
    runtimeInputs = with pkgs; [
      zenity
      networkmanagerapplet
      blueman
      pavucontrol
      wdisplays
      nwg-look
      systemd
    ];
    text = ''
      selection=$(zenity --list --title="System Settings" --width=610 --height=390 \
        --column=ID --hide-column=1 --print-column=1 --column=Category --column=Controls \
        display "Displays" "Arrange screens and change resolution or scale" \
        network "Network" "Edit Wi-Fi, Ethernet, and VPN connections" \
        bluetooth "Bluetooth" "Pair and manage connected devices" \
        sound "Sound" "Choose audio devices and adjust app volume" \
        appearance "Appearance" "Choose GTK themes, icons, and fonts") || exit 0

      case "$selection" in
        display) exec wdisplays ;;
        network)
          if systemctl is-active --quiet NetworkManager.service; then
            exec nm-connection-editor
          fi
          exec zenity --info --title="Network" --text="This system manages networking through its NixOS configuration."
          ;;
        bluetooth)
          if systemctl is-active --quiet bluetooth.service; then
            exec blueman-manager
          fi
          exec zenity --info --title="Bluetooth" --text="Bluetooth is unavailable on this system."
          ;;
        sound) exec pavucontrol ;;
        appearance) exec nwg-look ;;
      esac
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
