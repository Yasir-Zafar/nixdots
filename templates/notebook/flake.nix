{
  description = "jupyter notebooks (packages from nixpkgs, no venv)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {nixpkgs, ...}: let
    pkgs = nixpkgs.legacyPackages.x86_64-linux;
  in {
    # `jupyter lab`, or open the .ipynb in VS Code and pick this python
    devShells.x86_64-linux.default = pkgs.mkShell {
      packages = [
        (pkgs.python3.withPackages (p: with p; [jupyterlab ipykernel numpy pandas matplotlib scikit-learn]))
        pkgs.ruff
      ];
    };
  };
}
