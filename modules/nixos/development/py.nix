# plain python3; libraries per project (templates/python, uv)
{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    # without the doc output that documentation.doc installs: python3.14-doc fails to
    # build (sphinx can't find tools/static/search_scorer.js, 2026-12). Plain python3
    # again once it builds.
    (builtins.removeAttrs python3 ["doc"])
    # previously installed globally:
    # (python3.withPackages (ps: with ps; [numpy pandas requests matplotlib]))
  ];
}
