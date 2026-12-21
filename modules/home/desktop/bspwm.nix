# bspwm (X11), set up like niri. Noctalia's jobs: polybar, rofi, clipmenu, dunst, i3lock.
# Those are started by store path, not installed: a dunst on PATH would grab
# notifications in niri before noctalia.
{
  config,
  pkgs,
  my,
  ...
}: let
  c = my.colors; # gruvbox dark medium (lib/default.nix)

  rofi = "${config.programs.rofi.finalPackage}/bin/rofi";
  # noctalia's app_grid: 6 x 3 big icons, name under each
  drun = "${pkgs.writeShellScript "bspwm-drun" ''
    exec ${rofi} -show drun -theme-str '
      window { width: 820px; }
      listview { columns: 6; lines: 3; }
      element { orientation: vertical; padding: 14px 6px; }
      element-icon { size: 56px; horizontal-align: 0.5; }
      element-text { horizontal-align: 0.5; }'
  ''}";
  dunstctl = "${pkgs.dunst}/bin/dunstctl";

  # as noctalia's idle: lock at 10 min, screen off at 11
  idle = "xset s 600 600; xset +dpms; xset dpms 660 660 660";
  lock = "i3lock -n -c ${builtins.substring 1 6 c.bg}";

  # Mod+Escape, noctalia's session menu
  session-menu = pkgs.writeShellApplication {
    name = "bspwm-session-menu";
    runtimeInputs = [pkgs.bspwm];
    text = ''
      choice=$(printf '%s\n' Lock Logout Suspend Reboot Shutdown | ${rofi} -dmenu -i -p session) || exit 0
      case $choice in
        Lock) loginctl lock-session ;;
        Logout) bspc quit ;;
        Suspend) systemctl suspend ;;
        Reboot) systemctl reboot ;;
        Shutdown) systemctl poweroff ;;
      esac
    '';
  };

  # Mod+I: no screen off / lock while on
  caffeine = pkgs.writeShellApplication {
    name = "bspwm-caffeine";
    runtimeInputs = [pkgs.xset pkgs.libnotify];
    text = ''
      if xset q | grep -q "DPMS is Enabled"; then
        xset s off -dpms
        notify-send -t 2000 Caffeine on
      else
        ${idle}
        notify-send -t 2000 Caffeine off
      fi
    '';
  };

  # Mod+B: balanced -> performance -> power-saver (tuned's ppd service)
  power-cycle = pkgs.writeShellApplication {
    name = "bspwm-power-cycle";
    runtimeInputs = [pkgs.power-profiles-daemon pkgs.libnotify];
    text = ''
      case $(powerprofilesctl get) in
        balanced) next=performance ;;
        performance) next=power-saver ;;
        *) next=balanced ;;
      esac
      powerprofilesctl set "$next"
      notify-send -t 2000 "Power profile" "$next"
    '';
  };

  # same files as niri's screenshot-path; also copied to the clipboard
  screenshot = pkgs.writeShellApplication {
    name = "bspwm-screenshot";
    runtimeInputs = with pkgs; [maim xdotool xclip satty libnotify];
    text = ''
      dir=~/Pictures/Screenshots
      mkdir -p "$dir"
      file="$dir/Screenshot $(date '+%Y-%m-%d %H-%M-%S').png"
      case ''${1:-} in
        area) maim -s -u "$file" ;;
        window) maim -u -i "$(xdotool getactivewindow)" "$file" ;;
        screen) maim -u "$file" ;;
        annotate)
          maim -s -u | satty --filename - --output-filename "$dir/satty-$(date +%F_%H-%M-%S).png"
          exit
          ;;
      esac
      xclip -selection clipboard -t image/png < "$file"
      notify-send -t 3000 -i "$file" Screenshot "$(basename "$file")"
    '';
  };

  polybar = pkgs.polybar.override {pulseSupport = true;};
in {
  xsession.windowManager.bspwm = {
    enable = true;

    # 5 desktops per monitor; after plugging one in: Mod+Ctrl+R
    extraConfigEarly = ''
      xrandr --output eDP-1 --primary --auto --pos 0x0 --output HDMI-1 --auto --right-of eDP-1
      for m in $(bspc query -M --names); do
        bspc monitor "$m" -d 1 2 3 4 5
      done
    '';

    settings = {
      # niri: no gaps, no border, no focus ring
      border_width = 0;
      window_gap = 0;
      split_ratio = 0.5;
      borderless_monocle = true;
      gapless_monocle = true;
      single_monocle = false;

      # focus_follows_pointer off: Charge Grinder moves the mouse and would steal focus
      pointer_follows_focus = true;
      pointer_follows_monitor = true;
      focus_follows_pointer = false;

      remove_disabled_monitors = true;
      remove_unplugged_monitors = true;
      merge_overlapping_monitors = true;
    };

    rules = {
      # Limbus Company (Proton): floating keeps the in-game resolution (e.g. 1280x720 windowed)
      "steam_app_1973530".state = "floating";
      # Zen/Firefox picture-in-picture
      "*:Toolkit" = {
        state = "floating";
        sticky = true;
      };
      # pwvucontrol: gtk4 under X11 may report either class
      "Pwvucontrol".state = "floating";
      "com.saivert.pwvucontrol".state = "floating";
    };

    # runs again on `bspc wm -r`, so daemons only start once and polybar is restarted
    extraConfig = ''
      once() { pgrep -f "$1" >/dev/null || "$@" & }

      xsetroot -cursor_name left_ptr
      ${pkgs.feh}/bin/feh --no-fehbg --bg-fill ${my.assets + "/wall.jpg"}
      ${idle}

      once ${pkgs.picom}/bin/picom
      once ${pkgs.dunst}/bin/dunst
      once ${pkgs.clipmenu}/bin/clipmenud
      # niri's cursor.hide-when-typing
      once ${pkgs.xbanish}/bin/xbanish
      # locks on idle (xset s), before suspend and on `loginctl lock-session`
      once ${pkgs.xss-lock}/bin/xss-lock -l -- ${lock}

      pkill -x polybar
      for m in $(bspc query -M --names); do
        MONITOR=$m ${polybar}/bin/polybar main &
      done
    '';
  };

  # sxhkd itself is started by the session (nixos xinitrc)
  services.sxhkd = {
    enable = true;
    keybindings = {
      # session
      "super + shift + e" = "bspc quit";
      "super + shift + p" = "sleep 0.5; xset dpms force off";
      "super + ctrl + r" = "bspc wm -r";

      # applications
      "super + Return" = "ghostty";
      "super + shift + Return" = "ghostty -e nvim";
      "super + w" = "zen-beta";
      "super + e" = "nautilus";
      "super + shift + u" = "ghostty --title=nx -e nx tui";
      "ctrl + shift + Escape" = "missioncenter";
      "super + x" = "way-clicker --nogui --toggle";

      # noctalia equivalents
      "super + {space,p}" = drun;
      "super + semicolon" = "${rofi} -show emoji";
      "alt + Tab" = "${rofi} -show window";
      "super + v" = "CM_LAUNCHER=rofi ${pkgs.clipmenu}/bin/clipmenu";
      "super + a" = "pwvucontrol";
      "super + Escape" = "${session-menu}/bin/bspwm-session-menu";
      "super + shift + Escape" = "loginctl lock-session";
      "super + b" = "${power-cycle}/bin/bspwm-power-cycle";
      "super + i" = "${caffeine}/bin/bspwm-caffeine";
      "super + shift + n" = "${dunstctl} set-paused toggle";
      "super + shift + b" = "${polybar}/bin/polybar-msg cmd toggle";

      # screenshots
      "Print" = "${screenshot}/bin/bspwm-screenshot area";
      "shift + Print" = "${screenshot}/bin/bspwm-screenshot screen";
      "ctrl + Print" = "${screenshot}/bin/bspwm-screenshot window";
      "super + shift + s" = "${screenshot}/bin/bspwm-screenshot annotate";

      # focus / move (vim keys + arrows)
      "super + {h,j,k,l}" = "bspc node -f {west,south,north,east}";
      "super + {Left,Down,Up,Right}" = "bspc node -f {west,south,north,east}";
      "super + shift + {h,j,k,l}" = "bspc node -s {west,south,north,east}";
      "super + shift + {Left,Down,Up,Right}" = "bspc node -s {west,south,north,east}";
      "super + Tab" = "bspc desktop -f last.local";

      # monitors: Ctrl = monitor, Ctrl+Shift = take the window there
      "super + ctrl + {h,l,Left,Right}" = "bspc monitor -f {west,east,west,east}";
      "super + ctrl + shift + {h,l,Left,Right}" = "bspc node -m {west,east,west,east} --follow";

      # desktops of the focused monitor; pressing the current one goes back (back-and-forth)
      "super + {1-5}" = "bspc desktop -f focused:^{1-5}.!focused || bspc desktop -f last.local";
      "super + shift + {1-5}" = "bspc node -d focused:^{1-5}";
      "super + {bracketleft,bracketright}" = "bspc desktop -f {prev,next}.local";
      "super + shift + {bracketleft,bracketright}" = "bspc node -d {prev,next}.local --follow";
      "super + {button4,button5}" = "bspc desktop -f {prev,next}.local";

      # sizing: Minus/Equal = width, Shift = height
      "super + {minus,equal}" = "bspc node -z {right -40 0,right 40 0} || bspc node -z {left 40 0,left -40 0}";
      "super + shift + {minus,equal}" = "bspc node -z {bottom 0 -40,bottom 0 40} || bspc node -z {top 0 40,top 0 -40}";
      "super + r" = "bspc node @parent -R 90";
      "super + shift + r" = "bspc node @/ -B";

      # window state
      "super + q" = "bspc node -c";
      "super + f" = "bspc desktop -l next";
      "super + shift + f" = "bspc node -t ~fullscreen";
      "super + t" = "bspc node -t ~floating";
      "super + shift + v" = "bspc query -N -n focused.floating >/dev/null && bspc node -f last.local.tiled || bspc node -f any.local.floating";

      # media keys
      "XF86AudioRaiseVolume" = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
      "XF86AudioLowerVolume" = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
      "XF86AudioMute" = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      "XF86AudioMicMute" = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
      "XF86MonBrightnessUp" = "brightnessctl set 10%+";
      "XF86MonBrightnessDown" = "brightnessctl set 10%-";
      "XF86AudioPlay" = "playerctl play-pause";
      "XF86AudioNext" = "playerctl next";
      "XF86AudioPrev" = "playerctl previous";
    };
  };

  # rofi 2 also runs on Wayland, so it's fine on PATH. Themed like noctalia's launcher panel,
  # with mango's orange border; a list here, the app grid only for drun (sxhkd binds)
  programs.rofi = {
    enable = true;
    plugins = [pkgs.rofi-emoji];
    settings = {
      font = "Inter Medium 11";
      modi = "drun,window,emoji";
      show-icons = true;
      icon-theme = "Gruvbox-Plus-Dark";
      drun-display-format = "{name}";
      display-drun = "apps";
      display-window = "windows";
    };
    theme = let
      inherit (config.lib.formats.rasi) mkLiteral;
      l = mkLiteral;
    in {
      "*" = {
        background-color = l "transparent";
        text-color = l c.fg;
      };
      window = {
        width = l "560px";
        background-color = l c.bg;
        border = l "2px";
        border-color = l c.orange;
        border-radius = l "10px";
        padding = l "16px";
      };
      mainbox = {
        spacing = l "12px";
        children = map l ["inputbar" "listview"];
      };
      inputbar = {
        background-color = l c.bg1;
        border-radius = l "10px";
        padding = l "10px 14px";
        spacing = l "10px";
        children = map l ["prompt" "entry"];
      };
      prompt.text-color = l c.aqua;
      entry = {
        placeholder = "Search";
        placeholder-color = l c.gray;
        cursor = l "text";
      };
      listview = {
        lines = 8;
        spacing = l "4px";
        fixed-height = false;
        scrollbar = false;
      };
      element = {
        padding = l "8px 10px";
        spacing = l "10px";
        border-radius = l "10px";
      };
      "element selected" = {
        background-color = l c.bg1;
      };
      element-icon = {
        size = l "24px";
        vertical-align = l "0.5";
      };
      element-text = {
        text-color = l "inherit";
        vertical-align = l "0.5";
      };
      "element-text selected".text-color = l c.yellow;
      "element-text urgent".text-color = l c.red;
    };
  };

  xdg.configFile = {
    # no shadows or rounding (niri-config.nix); vsync and short fades like niri's 150ms
    "picom/picom.conf".text = ''
      backend = "glx";
      vsync = true;
      shadow = false;
      corner-radius = 0;
      fading = true;
      fade-in-step = 0.1;
      fade-out-step = 0.1;
      fade-delta = 10;
      unredir-if-possible = true;
    '';

    "dunst/dunstrc".text = ''
      [global]
      font = Inter 11
      origin = top-right
      offset = (10, 10)
      width = 350
      frame_width = 0
      corner_radius = 0
      separator_color = frame
      icon_theme = Gruvbox-Plus-Dark
      enable_recursive_icon_lookup = true
      background = "${c.bg1}"
      foreground = "${c.fg}"

      [urgency_low]
      timeout = 4

      [urgency_normal]
      timeout = 6

      [urgency_critical]
      foreground = "${c.red}"
      timeout = 0
    '';

    # one bar per monitor (MONITOR from bspwmrc). Noctalia's look on a top bar: bg1 capsules
    # 5px in from the edges, 10px apart, rounded with nerd font half circles, its icon colours
    "polybar/config.ini".text = let
      cap = "%{T3}%{F${c.bg1}}";
      open = "%{O5}${cap}%{F- T-}%{B${c.bg1}}%{O4}";
      close = "%{O4}%{B-}${cap}%{F- T-}%{O5}";
      icon = color: glyph: "%{F${color}}${glyph}%{F-}%{O7}";
    in ''
      [bar/main]
      monitor = ''${env:MONITOR:}
      # 30 + 5px border each side = noctalia's 40
      height = 30
      border-size = 5
      border-color = ${c.bg}
      background = ${c.bg}
      foreground = ${c.fg}
      font-0 = Inter:style=Medium:size=10;3
      # icons: the proportional symbols font; the mono JetBrainsMono NF clips them to one cell
      font-1 = Symbols Nerd Font:size=12;3
      font-2 = JetBrainsMono Nerd Font:size=17;5
      font-3 = Inter:style=Bold:size=10;3
      modules-left = launcher desktops title
      modules-center = date
      modules-right = cpu memory temperature tray network pulseaudio backlight battery session
      wm-restack = bspwm
      enable-ipc = true

      [module/launcher]
      type = custom/text
      format = "${open}%{F${c.aqua}}%{F-}${close}"
      click-left = ${drun}

      ; Noctalia's "minimal" workspaces: empty desktops hidden
      [module/desktops]
      type = internal/bspwm
      pin-workspaces = true
      format = "${open}<label-state>${close}"
      label-focused = %{T4}%name%%{T-}
      label-focused-foreground = ${c.yellow}
      label-focused-padding = 1
      label-occupied = %name%
      label-occupied-padding = 1
      label-urgent = %name%
      label-urgent-foreground = ${c.red}
      label-urgent-padding = 1
      label-empty =

      [module/title]
      type = internal/xwindow
      format = "%{O5}<label>"
      label = %title:0:40:…%
      label-foreground = ${c.gray}

      [module/date]
      type = internal/date
      date = %H:%M  %a %d %b

      ; cpu, ram, temp: one capsule, like noctalia's group g3
      [module/cpu]
      type = internal/cpu
      format = "${open}<label>"
      label = "${icon c.orange "󰻠"}%percentage%%"

      [module/memory]
      type = internal/memory
      format = "%{O12}<label>"
      format-background = ${c.bg1}
      label = "${icon c.blue "󰍛"}%percentage_used%%"

      [module/temperature]
      type = internal/temperature
      zone-type = x86_pkg_temp
      warn-temperature = 85
      format = "%{O12}<label>${close}"
      format-warn = "%{O12}<label-warn>${close}"
      format-background = ${c.bg1}
      format-warn-background = ${c.bg1}
      label = "${icon c.yellow ""}%temperature-c%"
      label-warn = "${icon c.red ""}%temperature-c%"

      [module/tray]
      type = internal/tray
      format = "${open}<tray>${close}"
      tray-background = ${c.bg1}
      tray-spacing = 8px
      tray-size = 50%

      ; network + volume: one capsule (group g1)
      [module/network]
      type = internal/network
      interface-type = wireless
      format-connected = "${open}<ramp-signal>%{O7}<label-connected>"
      format-disconnected = "${open}<label-disconnected>"
      label-connected = %essid%
      ramp-signal-foreground = ${c.purple}
      ramp-signal-0 = "󰤟"
      ramp-signal-1 = "󰤢"
      ramp-signal-2 = "󰤥"
      ramp-signal-3 = "󰤨"
      label-disconnected = "${icon c.gray "󰖪"}off"

      [module/pulseaudio]
      type = internal/pulseaudio
      format-volume = "%{O12}<ramp-volume>%{O7}<label-volume>${close}"
      format-muted = "%{O12}<label-muted>${close}"
      format-volume-background = ${c.bg1}
      format-muted-background = ${c.bg1}
      label-volume = %percentage%%
      ramp-volume-foreground = ${c.yellow}
      ramp-volume-0 = "󰕿"
      ramp-volume-1 = "󰖀"
      ramp-volume-2 = "󰕾"
      label-muted = "${icon c.gray "󰖁"}muted"
      click-right = pwvucontrol

      [module/backlight]
      type = internal/backlight
      card = intel_backlight
      use-actual-brightness = true
      format = "${open}<label>${close}"
      label = "${icon c.green "󰃠"}%percentage%%"

      [module/battery]
      type = internal/battery
      battery = BAT1
      adapter = ACAD
      full-at = 99
      format-charging = "${open}<label-charging>${close}"
      format-discharging = "${open}<ramp-capacity>%{O7}<label-discharging>${close}"
      format-full = "${open}<label-full>${close}"
      label-charging = "${icon c.orange "󰂄"}%percentage%%"
      label-discharging = %percentage%%
      ramp-capacity-foreground = ${c.orange}
      ramp-capacity-0 = "󰂎"
      ramp-capacity-1 = "󰁻"
      ramp-capacity-2 = "󰁽"
      ramp-capacity-3 = "󰁿"
      ramp-capacity-4 = "󰁹"
      label-full = "${icon c.orange "󰁹"}full"

      [module/session]
      type = custom/text
      format = "${open}%{F${c.red}}%{F-}${close}"
      click-left = ${session-menu}/bin/bspwm-session-menu
    '';
  };
}
