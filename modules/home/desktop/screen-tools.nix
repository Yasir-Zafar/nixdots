# small tools on the screen contents, for mango and niri (Mod+Alt+T / Mod+Alt+R)
{pkgs, ...}: let
  # same build as pdf.nix: english only
  tesseract = pkgs.tesseract.override {enableLanguages = ["eng" "osd"];};

  screen-text = pkgs.writeShellApplication {
    name = "screen-text";
    runtimeInputs = with pkgs; [grim slurp tesseract wl-clipboard libnotify];
    text = ''
      area=$(slurp) || exit 0 # Esc
      text=$(grim -g "$area" - | tesseract - - -l eng 2>/dev/null)
      if [ -z "''${text//[[:space:]]/}" ]; then
        notify-send -t 2000 "No text found"
        exit 0
      fi
      wl-copy -- "$text"
      notify-send -t 2000 "Text copied" "''${text:0:80}"
    '';
  };

  # no sound: wl-screenrec's default source is the microphone
  screen-record = pkgs.writeShellApplication {
    name = "screen-record";
    runtimeInputs = with pkgs; [wl-screenrec slurp libnotify procps coreutils];
    text = ''
      if pkill -INT -x wl-screenrec; then exit 0; fi
      area=$(slurp) || exit 0 # Esc
      dir=~/Videos/Recordings
      mkdir -p "$dir"
      file="$dir/$(date '+%Y-%m-%d %H-%M-%S').mp4"
      if wl-screenrec -g "$area" -f "$file"; then
        notify-send -t 3000 "Recording saved" "$file"
      else
        notify-send "Recording failed"
      fi
    '';
  };
in {
  home.packages = [screen-text screen-record];
}
