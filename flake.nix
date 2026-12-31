{
  description = "nixgen — native GUI and terminal UI for exploring Nix generations and safe cleanup";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    blood-nix = {
      url = "github:grisetio/blood-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    blood-nix,
  }: let
    forAllSystems = nixpkgs.lib.genAttrs (builtins.attrNames blood-nix.packages);
  in {
    packages = forAllSystems (system: {
      default = blood-nix.lib.${system}.buildBloodPackage {
        pname = "nixgen";
        version = "0.1.0";
        src = ./.;
        doLint = true;
        extraTestFlags = ["nix_generation_explorer"];
        buildInputs = [blood-nix.packages.${system}.blood-ui];
        postInstall = ''
          install -Dm644 ${./assets/nixgen.desktop} "$out/share/applications/nixgen.desktop"
          substituteInPlace "$out/share/applications/nixgen.desktop" --replace-fail "@out@" "$out"
          install -Dm644 ${./assets/nixgen.svg} "$out/share/icons/hicolor/scalable/apps/nixgen.svg"
          install -Dm644 ${./assets/nixgen-512.png} "$out/share/icons/hicolor/512x512/apps/nixgen.png"
          install -Dm644 ${./assets/nixgen-256.png} "$out/share/icons/hicolor/256x256/apps/nixgen.png"
          install -Dm644 ${./assets/nixgen-128.png} "$out/share/icons/hicolor/128x128/apps/nixgen.png"
        '';
        meta = {
          description = "Native GUI and terminal UI for exploring Nix generations and safe cleanup";
          homepage = "https://github.com/ex-jandal/nixgen";
          mainProgram = "nixgen";
        };
      };
    });

    checks = forAllSystems (system: {
      inherit (self.packages.${system}) default;
    });

    devShells = forAllSystems (system: {
      default = blood-nix.lib.${system}.mkDevShell {
        src = ./.;
        buildInputs = [blood-nix.packages.${system}.blood-ui];
      };
    });

    homeManagerModules.default = {config, lib, pkgs, ...}: let
      cfg = config.programs.nixgen;
      toml = pkgs.formats.toml {};
    in {
      options.programs.nixgen = {
        enable = lib.mkEnableOption "nixgen, a Nix generation explorer and safe cleanup GUI/TUI";
        package = lib.mkOption {
          type = lib.types.package;
          default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
          defaultText = lib.literalMD "the nixgen package from this flake";
          description = "The nixgen package to install.";
        };
        systemProfileDir = lib.mkOption {
          type = lib.types.str;
          default = "/nix/var/nix/profiles";
          description = "Directory containing system generation links.";
        };
        homeProfileDirs = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [
            "${config.home.homeDirectory}/.local/state/nix/profiles"
            "/nix/var/nix/profiles/per-user/${config.home.username}"
          ];
          defaultText = lib.literalExpression ''
            [
              "''${config.home.homeDirectory}/.local/state/nix/profiles"
              "/nix/var/nix/profiles/per-user/''${config.home.username}"
            ]
          '';
          description = "Candidate directories for Home Manager generation links, checked in order.";
        };
      };

      config = lib.mkIf cfg.enable {
        home.packages = [cfg.package];
        # Install the desktop entry into ~/.local/share/applications as well as the
        # package's XDG data directory so launchers that do not inherit the Nix
        # profile share path (such as DMS/Quickshell) still discover nixgen.
        xdg.dataFile."applications/nixgen.desktop".source =
          "${cfg.package}/share/applications/nixgen.desktop";
        xdg.configFile."nixgen/config.toml".source = toml.generate "nixgen-config.toml" {
          system_profile_dir = cfg.systemProfileDir;
          home_profile_dirs = cfg.homeProfileDirs;
        };
      };
    };
  };
}
