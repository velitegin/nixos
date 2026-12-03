{
  programs.fastfetch = {
    enable = true;
    settings = {
      display = {
        separator = " 󰄾 ";
        color = { keys = "cyan"; title = "blue"; };
      };
      modules = [
        { type = "title";  format = "  {user-name-colored}  {host-name-colored}"; }
        { type = "custom"; format = "  ────────────────────────────"; }
        { type = "os";     key = "    OS";     keyColor = "blue"; format = "{name} {version-id}"; }
        { type = "kernel"; key = "  󰌽 kernel";  keyColor = "cyan"; format = "{release}"; }
        { type = "uptime"; key = "  󱫐 Uptime";  keyColor = "blue"; format = "{hours}h {minutes}m"; }
        { type = "de";     key = "  󱂬 UI";      keyColor = "cyan"; format = "{pretty-name}"; }
        { type = "shell";  key = "  󰞷 shell";   keyColor = "blue"; format = "{exe-name}"; }
        { type = "cpu";    key = "  󰍛 CPU";     keyColor = "cyan"; format = "{name}"; }
        { type = "gpu";    key = "  󰢮 GPU";     keyColor = "blue"; format = "{name}"; }
        { type = "memory"; key = "  󰑭 Memory";  keyColor = "cyan"; format = "{used} / {total}"; }
        { type = "custom"; format = "  ────────────────────────────"; }
        { type = "colors"; paddingLeft = 2; symbol = "circle"; }
      ];
    };
  };
}
