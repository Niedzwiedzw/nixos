{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/home-manager/release-26.05";
    };
    musnix = {
      url = "github:musnix/musnix";
    };
    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";
    catppuccin = {
      url = "github:catppuccin/nix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helix.url = "github:helix-editor/helix/master";
    # nix index provides up-to-date binary cache
    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
    nil-lsp = {
      url = "github:oxalica/nil/main";
    };
    niri.url = "github:epireyn/niri-flake";
    yazi-plugins = {
      url = "github:yazi-rs/plugins";
      flake = false;
    };
  };
  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      catppuccin,
      helix,
      nix-index-database,
      nil-lsp,
      niri,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgsWithNiri = import nixpkgs {
        inherit system;
        overlays = [ niri.overlays.niri ];
      };

      startupPrograms = [
        "nm-applet"
        # "blueman-applet"
        "signal-desktop"
        # "betterbird"
        "slack"
        "discord"
        # "keepassxc"
        # "xrandr --output DP-1 --primary"
        # "thunderbird"
        # "autotiling"
        # "/home/niedzwiedz/nixos/scripts/tablet-follow-focus.sh"
        # "kdeconnectd --replace &"
        # "kdeconnect-app"
        # "waybar"
      ];
    in
    {
      # nixos`
      nixosConfigurations.niedzwiedz = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          catppuccin.nixosModules.catppuccin
          inputs.musnix.nixosModules.musnix

          ./configuration.nix

          nix-index-database.nixosModules.nix-index
        ];
        specialArgs = { inherit inputs; };
      };
      nixosConfigurations.vivobook = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          catppuccin.nixosModules.catppuccin
          # inputs.musnix.nixosModules.musnix

          ./configuration--vivobook.nix

          nix-index-database.nixosModules.nix-index
        ];
        specialArgs = { inherit inputs; };
      };
      nixosConfigurations.thinkpad = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          catppuccin.nixosModules.catppuccin
          inputs.musnix.nixosModules.musnix

          ./configuration--thinkpad.nix

          nix-index-database.nixosModules.nix-index
        ];
        specialArgs = { inherit inputs; };
      };

      # home
      homeConfigurations.niedzwiedz = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgsWithNiri;
        extraSpecialArgs = {
          helix-flake = helix;
          nil-lsp = nil-lsp;
          startupPrograms = startupPrograms;
          niri = niri;
          yaziPluginsSource = inputs.yazi-plugins;
        };
        modules = [
          (import ./home-manager.nix "niedzwiedz")
          ./home-manager/display-setups/pc-gpu.nix
          catppuccin.homeModules.catppuccin
          # NIX INDEX
          nix-index-database.homeModules.nix-index
          # optional to also wrap and install comma
          { programs.nix-index-database.comma.enable = true; }
          niri.homeModules.niri
        ];
      };
      homeConfigurations.vivobook = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgsWithNiri;
        extraSpecialArgs = {
          helix-flake = helix;
          nil-lsp = nil-lsp;
          startupPrograms = startupPrograms;
          niri = niri;
          yaziPluginsSource = inputs.yazi-plugins;
        };
        modules = [
          (import ./home-manager.nix "niedzwiedz")
          catppuccin.homeManagerModules.catppuccin
          # NIX INDEX
          nix-index-database.homeModules.nix-index
          # optional to also wrap and install comma
          { programs.nix-index-database.comma.enable = true; }
          niri.homeModules.niri
        ];
      };
      homeConfigurations.thinkpad = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgsWithNiri;
        extraSpecialArgs = {
          helix-flake = helix;
          nil-lsp = nil-lsp;
          startupPrograms = startupPrograms;
          niri = niri;
          yaziPluginsSource = inputs.yazi-plugins;
        };
        modules = [
          (import ./home-manager.nix "niedzwiedz")
          ./home-manager/display-setups/docking-station.nix
          catppuccin.homeManagerModules.catppuccin
          # NIX INDEX
          nix-index-database.homeModules.nix-index
          # optional to also wrap and install comma
          { programs.nix-index-database.comma.enable = true; }
          niri.homeModules.niri
        ];
      };
      homeConfigurations.thinkpad-clanker = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgsWithNiri;
        extraSpecialArgs = {
          helix-flake = helix;
          nil-lsp = nil-lsp;
          startupPrograms = startupPrograms;
          niri = niri;
          yaziPluginsSource = inputs.yazi-plugins;
        };
        modules = [
          (import ./home-manager.nix "clanker")
          ./home-manager/display-setups/docking-station.nix
          catppuccin.homeManagerModules.catppuccin
          # NIX INDEX
          nix-index-database.homeModules.nix-index
          # optional to also wrap and install comma
          { programs.nix-index-database.comma.enable = true; }
          niri.homeModules.niri
        ];
      };
    };
}
