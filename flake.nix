{
  description = "Baseline Mono, a monospace font cut from Iosevka";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  inputs.systems.url = "github:nix-systems/default";

  outputs =
    inputs:
    let
      eachSystem =
        f:
        inputs.nixpkgs.lib.genAttrs (import inputs.systems) (
          system: f inputs.nixpkgs.legacyPackages.${system}
        );
    in
    {
      packages = eachSystem (pkgs: rec {
        default = baseline-mono;
        baseline-mono = pkgs.callPackage ./package.nix { };
        baseline-mono-text = pkgs.callPackage ./text.nix { inherit baseline-mono; };
        baseline-mono-web = pkgs.callPackage ./web.nix {
          font = baseline-mono;
          family = "Baseline Mono";
        };
        baseline-mono-text-web = pkgs.callPackage ./web.nix {
          font = baseline-mono-text;
          family = "Baseline Mono Text";
        };
      });

      formatter = eachSystem (pkgs: pkgs.nixfmt-tree);
    };
}
