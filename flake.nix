{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }:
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
            home-manager.extraSpecialArgs = { inherit vars; };
            home-manager.users.${vars.username} = {
              imports = [
                ./home/shell.nix
                ./home/git.nix
                ./home/fastfetch.nix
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
