{
  description = "CryoEM tools flake";

  nixConfig = {
    extra-substituters = [
      "https://cache.nixos-cuda.org"
      "https://cache.flox.dev"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    nix-github-actions = {
      url = "github:nix-community/nix-github-actions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ self, flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        inputs.flake-parts.flakeModules.easyOverlay
      ];
      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      flake.githubActions = inputs.nix-github-actions.lib.mkGithubMatrix { checks = self.packages; };
      perSystem =
        {
          config,
          pkgs,
          system,
          ...
        }:
        {
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };

          packages = {
            TEM-simulator = pkgs.callPackage ./pkgs/TEM-simulator { };
            relion = pkgs.callPackage ./pkgs/relion { };
            ctffind4 = pkgs.callPackage ./pkgs/ctffind4.nix { };
          }
          // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isx86_64 {
            cisTEM = pkgs.callPackage ./pkgs/cisTEM.nix { };
            ctffind5 = pkgs.callPackage ./pkgs/ctffind5.nix { };
          };

          overlayAttrs = {
            inherit (config.packages)
              TEM-simulator
              relion
              ctffind4
              ;
          }
          // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isx86_64 {
            inherit (config.packages) cisTEM ctffind5;
          };
        };
    };
}
