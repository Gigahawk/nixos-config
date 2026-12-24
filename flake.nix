{
  description = "System Config";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    #nixpkgs.url = "github:Gigahawk/nixpkgs/personal";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-droid = {
      # TODO: Pinned to specific nixpkgs commit as workaround for nix-community/nix-on-droid#495
      # Issue: "getting pseudoterminal attributes: Permission denied" with nixpkgs after 2026-01-24
      # pin to last working commit instead
      # https://github.com/nix-community/nix-on-droid/issues/495
      url = "github:nixos/nixpkgs/88d3861";
    };

    nix-on-droid = {
      #url = "github:nix-community/nix-on-droid/release-24.05";
      url = "github:Gigahawk/nix-on-droid/support-refresh";
      inputs.nixpkgs.follows = "nixpkgs-droid";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils = {
      url = "github:numtide/flake-utils";
    };
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    xmpp-bridge = {
      url = "github:Gigahawk/xmpp-bridge-py";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    bcrypt-tool = {
      url = "github:Gigahawk/bcrypt-tool";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    smartp = {
      url = "github:Gigahawk/smartp";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    inventree = {
      # Inventree is now part of nixpkgs but doesn't seem
      # to support declarative plugin management. Keep
      # for now
      url = "github:Gigahawk/nixos-inventree/change-namespace";
      #inputs.nixpkgs.follows = "nixpkgs";
    };
    kvmd = {
      url = "github:Gigahawk/nixos-kvmd";
      # building off personal nixpkgs means we have to rebuild proxy-py
      # which fails when building on qemu-user
      #inputs.nixpkgs.follows = "nixpkgs";
    };
    cypress-ticket-scraper = {
      url = "github:Gigahawk/cypress-ticket-scraper";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-top = {
      url = "github:Gigahawk/nix-top";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    advcpmv = {
      url = "github:Gigahawk/advcpmv-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vscode-remote-workaround = {
      url = "github:Gigahawk/vscode-remote-workaround/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    declarative-jellyfin = {
      url = "github:Sveske-Juice/declarative-jellyfin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nnn-plugins = {
      url = "github:jarun/nnn";
      flake = false;
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hydrasect = {
      url = "github:blitz/hydrasect";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-auto-push = {
      url = "github:Gigahawk/nix-auto-push";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rewheel = {
      url = "github:Gigahawk/rewheel-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      nixpkgs-droid,
      nix-on-droid,
      agenix,
      flake-utils,
      nixos-generators,
      xmpp-bridge,
      bcrypt-tool,
      inventree,
      kvmd,
      cypress-ticket-scraper,
      advcpmv,
      nix-top,
      nixos-hardware,
      nixos-wsl,
      vscode-remote-workaround,
      nvf,
      declarative-jellyfin,
      treefmt-nix,
      hydrasect,
      nix-index-database,
      nix-auto-push,
      rewheel,
      ...
    }:
    let
      ports = import ./ports.nix;
      lib = nixpkgs.lib;
      mkSdImage = host: self.nixosConfigurations.${host}.config.system.build.sdImage;
      overlays =
        {
          pkgs,
          config,
          ...
        }:
        {
          config.nixpkgs.overlays = [
            # TODO: does this cause problems for other systems?
            # The following is requried for building RPi images {
            # https://github.com/NixOS/nixpkgs/issues/126755#issuecomment-869149243
            (final: super: {
              makeModulesClosure = x: super.makeModulesClosure (x // { allowMissing = true; });
            })
            (import ./overlays/python.nix)
            (import ./overlays/yt-dlp.nix)
            # TODO: migrate to jellarr
            # https://github.com/Sveske-Juice/declarative-jellyfin/issues/32#issuecomment-5742666757
            (
              final: prev:
              let
                src = prev.fetchFromGitHub {
                  owner = "NixOS";
                  repo = "nixpkgs";
                  rev = "36ad827548eeb6c254289a3d427c17f78a139da7";
                  sha256 = "sha256-AN+Jdi2y1yI6FRp6bFcWV2VAdlgJdehAmLSouxsreHA=";
                };
              in
              {
                jellyfin = final.callPackage (import "${src}/pkgs/by-name/je/jellyfin/package.nix") { };

                jellyfin-web = final.callPackage (import "${src}/pkgs/by-name/je/jellyfin-web/package.nix") { };

                jellyfin-ffmpeg = final.callPackage (import "${
                  prev.fetchFromGitHub {
                    owner = "NixOS";
                    repo = "nixpkgs";
                    rev = "f0bbf6065ee0779a042acebaa18b361a496af9f9";
                    sha256 = "sha256-jY5K98BLpTMkqoMAcqa8hRwkyYmC7zd+wV1k5PPrXsk=";
                  }
                }/pkgs/by-name/je/jellyfin-ffmpeg/package.nix") { };
              }
            )
          ];
        };
    in
    {
      images = {
        haro = mkSdImage "haro";
      };
      githubActions.matrix = builtins.map (name: rec {
        inherit name;
        inherit (self.nixosConfigurations.${name}.pkgs.stdenv.hostPlatform) system;
        runner =
          if system == "x86_64-linux" then
            "ubuntu-latest"
          else if system == "aarch64-linux" then
            "ubuntu-24.04-arm"
          else
            "UNSUPPORTED-${system}";
      }) (builtins.attrNames self.nixosConfigurations);
      nixosConfigurations = {
        # Main server
        ptolemy = lib.nixosSystem {
          specialArgs = {
            inherit inputs ports;
            # ptolemy runs a basic desktop env for easy pikvm
            # access but we don't really want anything too fancy
            # or shortcut heavy like the standard hyprland setup
            desktop = false;
          };
          modules = [
            overlays
            ./configuration.nix
            ./modules/neovim/module.nix
            ./modules/snapraid/module.nix
            ./modules/xmpp-bridge/module.nix
            ./modules/samba-users/module.nix
            ./modules/smartp/module.nix
            ./modules/smartd.nix
            ./modules/syncthing.nix
            ./modules/jellyfin.nix
            inventree.nixosModules.default
            cypress-ticket-scraper.nixosModule
            rewheel.nixosModules.default
            ./modules/inventree-backup/module.nix
            ./modules/restic/module.nix
            ./modules/notify-startup-shutdown/module.nix
            ./modules/ghidra-server/module.nix
            ./modules/nix-serve/module.nix
            ./hosts/ptolemy/configuration.nix
            ./hosts/ptolemy/hw-config.nix
            ./users/jasper/user.nix
            ./users/remotebuild/user.nix
            ./users/nix-auto-push-recv/user.nix
          ];
        };
        # WSL on JASPER-PC
        veda = lib.nixosSystem {
          specialArgs = {
            inherit inputs ports;
            desktop = false;
          };
          modules = [
            overlays
            nixos-wsl.nixosModules.default
            ./configuration.nix
            vscode-remote-workaround.nixosModules.default
            ./hosts/veda/configuration.nix
            #./hosts/veda/hw-config.nix
            ./modules/neovim/module.nix
            ./users/jasper/user.nix
          ];
        };
        # Main server Pi KVM
        haro = lib.nixosSystem {
          specialArgs = {
            inherit inputs ports;
            desktop = false;
          };
          modules = [
            overlays
            ./configuration.nix
            kvmd.nixosModule
            #./modules/xmpp-bridge/module.nix
            ./modules/raspi4/module.nix
            ./modules/managed-wifi/module.nix
            nixos-hardware.nixosModules.raspberry-pi-4
            ./hosts/haro/configuration.nix
            ./hosts/haro/hw-config.nix
            ./users/jasper/user.nix
          ];
        };
        # Test server
        virtualbox = lib.nixosSystem {
          specialArgs = {
            inherit inputs ports;
            desktop = true;
          };
          modules = [
            overlays
            ./configuration.nix
            ./modules/neovim/module.nix
            ./modules/snapraid/module.nix
            ./modules/xmpp-bridge/module.nix
            inventree.nixosModules.default
            rewheel.nixosModules.default
            #./modules/inventree-backup/module.nix
            #./modules/ghidra-server/module.nix
            #./modules/restic/module.nix
            ./hosts/virtualbox/configuration.nix
            ./hosts/virtualbox/hw-config.nix
            ./users/jasper/user.nix
          ];
        };
        # Thinkpad x250
        arios = lib.nixosSystem {
          specialArgs = {
            inherit inputs ports;
            desktop = true;
          };
          modules = [
            overlays
            ./configuration.nix
            ./modules/neovim/module.nix
            ./hosts/arios/configuration.nix
            ./hosts/arios/hw-config.nix
            ./modules/syncthing.nix
            ./users/jasper/user.nix
            ./users/remotebuild/user.nix
          ];
        };
      };
      nixOnDroidConfigurations = {
        xperia = nix-on-droid.lib.nixOnDroidConfiguration {
          extraSpecialArgs = {
            inherit inputs ports;
          };
          pkgs = import nixpkgs-droid { system = "aarch64-linux"; };
          modules = [
            ./nix-on-droid.nix
          ];
        };
      };
      #packages.x86_64-linux = {
      #  installer = nixos-generators.nixosGenerate {
      #    specialArgs = {
      #      inherit inputs;
      #    };
      #    modules = [
      #      ./configuration.nix
      #      ./hosts/installer/configuration.nix
      #    ];
      #    format = "install-iso";
      #  };
      #};
    }
    // (flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        treefmtEval = treefmt-nix.lib.evalModule pkgs ./treefmt.nix;
      in
      {
        formatter = treefmtEval.config.build.wrapper;
        checks = {
          formatting = treefmtEval.config.build.check self;
        };
        packages = {
          nvim =
            (nvf.lib.neovimConfiguration {
              pkgs = pkgs;
              modules = [
                ./modules/neovim/nvim-config.nix
              ];
            }).neovim;
        };
        devShells = {
          default = pkgs.mkShell {
            nativeBuildInputs = [
              pkgs.apacheHttpd # Generate htpasswd files for kvmd
              pkgs.nix-output-monitor # Better nix build output
              pkgs.openssh
              pkgs.rsync
              pkgs.jq
              pkgs.systemd # Read journalctl logs locally
              pkgs.mkpasswd # Generate password hashes
              pkgs.syncthing # Generate syncthing keys
              agenix.packages.${system}.agenix
              bcrypt-tool.packages.${system}.default
              pkgs.nixos-rebuild # Build test systems locally
              inventree.packages.${system}.gen-secret # Generate secret_key.txt
              pkgs.zstd # Compress/decompress Pi images
              pkgs.unixtools.fdisk
            ];
          };
          gh-actions = pkgs.mkShell {
            packages = [
              pkgs.nixos-rebuild
            ];
          };
        };
      }
    ));
}
