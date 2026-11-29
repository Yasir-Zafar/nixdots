# basecamp-linux: Mountain peripherals app (Everest 60 RGB), from source so the AppImage updater never runs. udev: nixos/hardware/mountain.nix
# Update: bump rev/version, set hash = "" and build; nix prints the new hash.
{
  stdenvNoCC,
  fetchFromGitHub,
  python3,
  makeWrapper,
  wrapGAppsHook3,
  gobject-introspection,
  gtk3,
  libayatana-appindicator,
  qt6,
  makeDesktopItem,
  copyDesktopItems,
}: let
  python = python3.withPackages (ps:
    with ps; [
      tkinter
      customtkinter # the classic interface (--classic)
      pywebview # the web interface (4.0's default), on Qt WebEngine like the AppImage
      pillow
      psutil
      obsws-python
      pystray
      hid # the hid.Device flavour, same as the AppImage bundles
      pyusb
    ]);
in
  stdenvNoCC.mkDerivation {
    pname = "basecamp-linux";
    version = "4.0.1";

    src = fetchFromGitHub {
      owner = "ramisotti13-eng";
      repo = "BaseCamp-Linux";
      rev = "baf87f96ac09b1b049e287f5b31786ab80433eba";
      hash = "sha256-6LLEStKSSJAViWC9fnOWjbFesQGBygw14QVDm1tf6Wk=";
    };

    nativeBuildInputs = [makeWrapper copyDesktopItems wrapGAppsHook3 gobject-introspection qt6.wrapQtAppsHook];
    # tray icon: pystray goes through gi (gtk3 + appindicator typelibs); qt for the web window
    buildInputs = [gtk3 libayatana-appindicator qt6.qtbase qt6.qtwayland];
    dontWrapGApps = true;
    dontWrapQtApps = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/basecamp-linux
      cp -r . $out/share/basecamp-linux
      install -Dm644 resources/app_icon_256.png $out/share/icons/hicolor/256x256/apps/basecamp-linux.png
      runHook postInstall
    '';

    # pywebview would try GTK first (no WebKit here); qt is what the AppImage uses
    postFixup = ''
      makeWrapper ${python}/bin/python3 $out/bin/basecamp-linux \
        "''${gappsWrapperArgs[@]}" \
        "''${qtWrapperArgs[@]}" \
        --set-default PYWEBVIEW_GUI qt \
        --add-flags $out/share/basecamp-linux/gui.py
    '';

    desktopItems = [
      (makeDesktopItem {
        name = "basecamp-linux";
        desktopName = "BaseCamp Linux";
        comment = "Mountain keyboard lighting";
        exec = "basecamp-linux";
        icon = "basecamp-linux";
        categories = ["Settings" "HardwareSettings"];
      })
    ];

    meta.mainProgram = "basecamp-linux";
  }
