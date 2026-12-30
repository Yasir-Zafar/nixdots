# scripts mango.nix binds and starts (split out of it; not a module)
{
  config,
  pkgs,
}: {
  # login: Thunderbird out of the way on tag 9 (its tray is windows-only). Only the first
  # window moves; a window rule would catch compose windows too, they share the app id
  mailStart = pkgs.writeShellApplication {
    name = "mango-mail";
    runtimeInputs = with pkgs; [jq config.wayland.windowManager.mango.package];
    text = ''
      thunderbird &
      for _ in $(seq 60); do
        id=$(mmsg get all-clients | jq -r '[.clients[] | select(.appid == "thunderbird")][0].id // empty')
        if [ -n "$id" ]; then
          mmsg dispatch tagsilent,9 client,"$id" >/dev/null
          exit 0
        fi
        sleep 0.5
      done
    '';
  };

  # Print = select an area (Esc cancels), Shift+Print = all outputs, Ctrl+Print = focused window; each is saved and copied
  shot = pkgs.writeShellApplication {
    name = "mango-screenshot";
    runtimeInputs = with pkgs; [grim slurp wl-clipboard jq config.wayland.windowManager.mango.package];
    text = ''
      dir=~/Pictures/Screenshots
      mkdir -p "$dir"
      file="$dir/Screenshot $(date '+%Y-%m-%d %H-%M-%S').png"
      case ''${1:-area} in
        area) grim -g "$(slurp)" "$file" || exit 0 ;;
        window) grim -g "$(mmsg get focusing-client | jq -r '"\(.x),\(.y) \(.width)x\(.height)"')" "$file" ;;
        screen) grim "$file" ;;
      esac
      wl-copy < "$file"
    '';
  };

  # Mod+Ctrl+P and the kanshi profiles below: mirror / extend / external (only) / next
  displayMode = pkgs.writeShellApplication {
    name = "display-mode";
    runtimeInputs = with pkgs; [kanshi wl-mirror jq libnotify procps config.wayland.windowManager.mango.package];
    text = ''
      state="''${XDG_RUNTIME_DIR:-/tmp}/display-mode"
      # the first connected output that isn't the laptop panel
      external() { mmsg get all-monitors | jq -r '.monitors[].name' | grep -vx eDP-1 | head -n1 || true; }
      saved() { cat "$state" 2>/dev/null || echo mirror; }

      case ''${1:-next} in
        mirror | extend | external) kanshictl switch "$1" ;;
        next)
          case $(saved) in
            mirror) next=extend ;;
            extend) next=external ;;
            *) next=mirror ;;
          esac
          kanshictl switch "$next"
          ;;
        # kanshi runs this after a profile is applied (also on plug-in)
        applied)
          pkill -x wl-mirror || true
          if [ "$2" = laptop ]; then exit 0; fi
          echo "$2" > "$state"
          notify-send -t 2000 -i video-display "Display: $2"
          if [ "$2" = mirror ]; then
            out=$(external)
            [ -n "$out" ] && exec wl-mirror --fullscreen-output "$out" eDP-1
          fi
          ;;
        # mango's lid switchbinds; without an external screen logind suspends instead
        lid-close) [ -n "$(external)" ] && kanshictl switch external ;;
        lid-open) [ -n "$(external)" ] && kanshictl switch "$(saved)" ;;
      esac
    '';
  };
}
