{
  programs.fastfetch = {
    enable = true;
    settings = {
      display = {
        separator = " 󰄾 ";
        color = {
          keys = "cyan";
          title = "blue";
        };
      };
      modules = [
        {
          type = "title";
          format = "  {user-name-colored}  {host-name-colored}";
        }
        {
          type = "custom";
          format = "  ────────────────────────────";
        }
        {
          type = "os";
          key = "    OS";
          format = "{name} {version-id}";
          keyColor = "blue";
        }
        {
          type = "kernel";
          key = "  󰌽 kernel";
          format = "{release}";
          keyColor = "cyan";
        }
        {
          type = "uptime";
          key = "  󱫐 Uptime";
          format = "{hours}h {minutes}m";
          keyColor = "blue";
        }
        {
          type = "de";
          key = "  󱂬 UI";
          format = "{pretty-name}";
          keyColor = "cyan";
        }
        {
          type = "shell";
          key = "  󰞷 shell";
          format = "{exe-name}";
          keyColor = "blue";
        }
        {
          type = "cpu";
          key = "  󰍛 CPU";
          format = "{name}";
          keyColor = "cyan";
        }
        {
          type = "gpu";
          key = "  󰢮 GPU";
          format = "{name}";
          keyColor = "blue";
        }
        {
          type = "memory";
          key = "  󰑭 Memory";
          format = "{used} / {total}";
          keyColor = "cyan";
        }
        {
          type = "custom";
          format = "  ────────────────────────────";
        }
        {
          type = "colors";
          paddingLeft = 2;
          symbol = "circle";
        }
      ];
    };
  };
}
