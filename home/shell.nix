{ pkgs, lib, ... }:
let
  # ==========================================
  # nx komutları: tek liste, hem alias'lar hem `nx` yardımı buradan üretilir.
  # cmd = null olanlar home/scripts.nix içindeki betiklerdir.
  # ==========================================
  nxCommands = [
    { name = "nxbt"; cmd = "git -C /etc/nixos add -A && nh os boot";   desc = "Yeni nesli derle ve bir sonraki açılışa hazırla (boot)"; }
    { name = "nxnw"; cmd = "git -C /etc/nixos add -A && nh os switch"; desc = "Yeni nesli derle ve hemen uygula (switch)"; }
    { name = "nxt";  cmd = "git -C /etc/nixos add -A && nh os test";   desc = "Yeni nesli boot girdisi oluşturmadan test et (test)"; }
    { name = "nxup"; cmd = null;                                       desc = "Değişiklikleri commit edip GitHub'a gönder (nxup \"mesaj\")"; }
    { name = "nxfl"; cmd = "nix flake update --flake /etc/nixos";      desc = "flake.lock içindeki tüm girdileri güncelle"; }
    { name = "nxgc"; cmd = "nh clean all --keep 5";                    desc = "Son 5 nesli koruyarak eski nesilleri temizle"; }
    { name = "nxls"; cmd = "nixos-rebuild list-generations";           desc = "Sistem nesillerini listele"; }
    { name = "ffbk"; cmd = null;                                       desc = "Firefox profilini /mnt/depo altına delta yedekle"; }
    { name = "ffrs"; cmd = null;                                       desc = "Firefox profilini /mnt/depo yedeğinden geri yükle"; }
  ];

  nxAliases = lib.listToAttrs (
    map (c: lib.nameValuePair c.name c.cmd) (lib.filter (c: c.cmd != null) nxCommands)
  );

  padRight = n: s: s + lib.concatStrings (lib.genList (_: " ") (n - lib.stringLength s));

  nx = pkgs.writeShellScriptBin "nx" ''
    cat <<'EOF'
    ${lib.concatMapStringsSep "\n" (c: "${padRight 5 c.name}: ${c.desc}") nxCommands}
    EOF
  '';
in
{
  imports = [ ./scripts.nix ];

  home.packages = [ nx ];

  programs.bash = {
    enable = true;
    shellAliases = nxAliases;
  };

  programs.fish = {
    enable = true;

    interactiveShellInit = ''
      set -g fish_greeting
    '';

    shellAliases = {
      ls = "eza --icons --group-directories-first";
      ll = "eza -l --icons --group-directories-first";
      la = "eza -la --icons --group-directories-first";
      cat = "bat --paging=never";
    } // nxAliases;

    shellAbbrs = {
      g = "git";
      gs = "git status";
      ga = "git add";
      gc = "git commit";
      gp = "git push";
    };
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      add_newline = false;
      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
      };
      directory.truncation_length = 3;
    };
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.eza.enable = true;
  programs.bat.enable = true;
  programs.btop.enable = true;
}
