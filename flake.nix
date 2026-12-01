{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak?ref=v0.7.0";
  };

  outputs = { nixpkgs, home-manager, nix-flatpak, ... }@inputs:
    let
      vars = import ./vars.nix;
    in
    {
      nixosConfigurations.${vars.hostName} = nixpkgs.lib.nixosSystem {
        system = vars.system;
        specialArgs = { inherit inputs vars; };
        modules = [
          ./nxos/hardware-configuration.nix
          ./nxos/system.nix
          ./nxos/hardware.nix
          ./nxos/network.nix
          ./nxos/software.nix
          nix-flatpak.nixosModules.nix-flatpak
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-bak";
            home-manager.extraSpecialArgs = { inherit inputs vars; };
            home-manager.users.${vars.username} = { lib, ... }: {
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

              # Steam/XWayland için başlangıçta yazılabilir default imleç dosyası oluşturur;
              # KDE Sistem Ayarları'ndan imleç değiştirildiğinde KDE bu dosyayı özgürce günceller.
              home.activation.initDefaultCursor = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
                if [ ! -e "$HOME/.icons/default/index.theme" ]; then
                  mkdir -p "$HOME/.icons/default"
                  printf '[Icon Theme]\nInherits=breeze_cursors\n' > "$HOME/.icons/default/index.theme"
                fi
              '';

              programs.home-manager.enable = true;
            };
          }
        ];
      };
    };
}
