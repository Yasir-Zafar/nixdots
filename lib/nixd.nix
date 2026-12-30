# nixd settings shared by nvim, VS Code and Emacs: options are read from my own flakes
{my}: let
  flake = dir: ''(builtins.getFlake "git+file://${my.home}/dots?dir=${dir}")'';
in {
  nixpkgs.expr = "import ${flake "nix"}.inputs.nixpkgs {}";
  formatting.command = ["alejandra"];
  options = {
    nixos.expr = "${flake "nix"}.nixosConfigurations.${my.host}.options";
    home-manager.expr = "${flake "hm"}.homeConfigurations.${my.user}.options";
  };
}
