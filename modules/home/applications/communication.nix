# chat and mail (discord: nixcord.nix). Thunderbird holds the Gmail accounts in its profile.
{pkgs, ...}: {
  home.packages = with pkgs; [
    beeper
    claude-desktop # official linux beta, own package (pkgs/claude-desktop)
  ];

  programs.thunderbird = {
    enable = true;

    profiles.default.isDefault = true;

    settings = {
      "mail.shell.checkDefaultClient" = false;
      "app.update.auto" = false; # updates come from nixpkgs
      "mailnews.start_page.enabled" = false;
      "mail.biff.show_alert" = true;
      "mailnews.default_sort_order" = 2; # descending
      "mailnews.default_sort_type" = 18; # by date
      "datareporting.healthreport.uploadEnabled" = false;
      "toolkit.telemetry.enabled" = false;
      "mail.chat.enabled" = false;
      "mail.inappnotifications.enabled" = false; # donation/news popups
    };
  };
}
