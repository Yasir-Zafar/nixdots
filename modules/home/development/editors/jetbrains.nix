{pkgs, ...}: {
  home.packages = with pkgs; [
    pycharm
    # jetbrains.webstorm
    # jetbrains.clion
    # jetbrains.datagrip
  ];
}
