{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    # KDE Plasma 3. parti widget ve ikon kaynakları (nxfl ile güncellenir)
    plasmoid-takbir = {
      url = "github:abdulrahman-103/takbir";
      flake = false;
    };
    plasmoid-advanced-indicator = {
      url = "github:DualityKyle/advanced-desktop-indicator";
      flake = false;
    };
    plasmoid-advanced-weather = {
      url = "github:pnedyalkov91/advanced-weather-widget";
      flake = false;
    };
    plasmoid-plasma-drawer = {
      url = "github:p-connor/plasma-drawer";
      flake = false;
    };
    yamis-icons = {
      url = "git+https://bitbucket.org/dirn-typo/yet-another-monochrome-icon-set.git";
      flake = false;
    };
  };

  outputs = { nixpkgs, home-manager, plasma-manager, ... }@inputs:
    let
      vars = import ./vars.nix;
    in
    {
      nixosConfigurations.${vars.hostName} = nixpkgs.lib.nixosSystem {
        system = vars.system;
        specialArgs = { inherit vars; };
        modules = [
          ./nxos/hardware-configuration.nix
          ./nxos/system.nix
          ./nxos/hardware.nix
          ./nxos/network.nix
          ./nxos/software.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-bak";
            home-manager.sharedModules = [ plasma-manager.homeModules.plasma-manager ];
            home-manager.extraSpecialArgs = { inherit vars inputs; };
            home-manager.users.${vars.username} = {
              imports = [
                ./home/shell.nix
                ./home/git.nix
                ./home/fastfetch.nix
                ./home/plasma.nix
              ];

              home.username = vars.username;
              home.homeDirectory = "/home/${vars.username}";
              home.stateVersion = vars.stateVersion;
              home.enableNixpkgsReleaseCheck = false;

              xdg.configFile."nixpkgs/config.nix".text = ''
                { allowUnfree = true; }
              '';
            };
          }
        ];
      };
    };
}
