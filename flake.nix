{
  description = "CLI for buying items in F-klubben's Stregsystemet at AAU";

  inputs.nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";

  outputs =
    { self, nixpkgs }:
    let
      version = self.shortRev or self.dirtyShortRev or "dirty";
      mkPackage = pkgs: pkgs.callPackage ./package.nix { inherit version; };
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs [
          "x86_64-linux"
          "aarch64-linux"
          "x86_64-darwin"
          "aarch64-darwin"
        ] (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAllSystems (pkgs: rec {
        stregsystemet-cli = mkPackage pkgs;
        default = stregsystemet-cli;
      });

      overlays.default = final: prev: {
        stregsystemet-cli = mkPackage final;
      };

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          packages = [
            self.packages.${pkgs.stdenv.hostPlatform.system}.default.python
            pkgs.black
            pkgs.pre-commit
          ];
        };
      });

      checks = forAllSystems (pkgs: {
        package = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        format = pkgs.runCommand "sts-format-check" { nativeBuildInputs = [ pkgs.black ]; } ''
          black --config ${./pyproject.toml} --check --diff ${./main.py}
          touch "$out"
        '';
      });
    };
}
