# Charge Grinder (Limbus bot) from source; X11 backend only, so run it from the bspwm session
# Update: bump tag/version, set hash = "" and build; nix prints the new hash.
{
  stdenvNoCC,
  fetchFromGitHub,
  python3,
  makeWrapper,
  qt6,
  makeDesktopItem,
  copyDesktopItems,
}: let
  python = python3.withPackages (ps:
    with ps; [
      numpy
      opencv4
      pyside6
      xlib
      evdev
      mss
    ]);
in
  stdenvNoCC.mkDerivation (_finalAttrs: {
    pname = "charge-grinder";
    version = "3.6.2";

    src = fetchFromGitHub {
      owner = "Walpth";
      repo = "Charge-Grinder";
      tag = "v3.6.2";
      hash = "sha256-adi3nE7u987fYu+SrOf4NxEXWiP4CJ/UslhXhCczQgc=";
    };

    nativeBuildInputs = [makeWrapper qt6.wrapQtAppsHook copyDesktopItems];
    buildInputs = [qt6.qtbase];

    dontWrapQtApps = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/charge-grinder
      cp -r App.py Bot.py stats.py version source source_app ImageAssets $out/share/charge-grinder/
      # the .ico is a 256px png inside
      install -Dm644 ImageAssets/app_icon.ico $out/share/icons/hicolor/256x256/apps/charge-grinder.png
      runHook postInstall
    '';

    # so it shows in rofi/noctalia's launcher
    desktopItems = [
      (makeDesktopItem {
        name = "charge-grinder";
        desktopName = "Charge Grinder";
        comment = "Limbus Company bot (bspwm/X11 only)";
        exec = "charge-grinder";
        icon = "charge-grinder";
        categories = ["Game"];
      })
    ];

    # after the qt hook fills qtWrapperArgs; env vars as upstream's AppRun, logs into the data dir, x11 backend always
    postFixup = ''
      makeShellWrapper ${python.interpreter} $out/bin/charge-grinder \
        "''${qtWrapperArgs[@]}" \
        --add-flags $out/share/charge-grinder/App.py \
        --set QT_QPA_PLATFORM xcb \
        --set QT_XCB_NO_XI2 1 \
        --set XDG_SESSION_TYPE x11 \
        --run 'dir="''${XDG_DATA_HOME:-$HOME/.local/share}/charge-grinder"; mkdir -p "$dir"; cd "$dir"; export APPIMAGE="$dir/charge-grinder"'
    '';

    meta.mainProgram = "charge-grinder";
  })
