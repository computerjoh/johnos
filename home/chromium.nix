{
  programs.chromium = {
    enable = true;
    extensions = [
      {id = "nngceckbapebfimnlniiiahkandclblb";} # bitwarden
    ];
  };

  # Signal, Vesktop and Claude rewrite this file; let home-manager win.
  xdg.configFile."mimeapps.list".force = true;

  xdg.mimeApps = {
    enable = true;
    associations.added = {
      "x-scheme-handler/claude-cli" = ["claude-code-url-handler.desktop"];
    };
    defaultApplications = {
      "text/html" = ["chromium.desktop"];
      "x-scheme-handler/http" = ["chromium.desktop"];
      "x-scheme-handler/https" = ["chromium.desktop"];
      "x-scheme-handler/claude-cli" = ["claude-code-url-handler.desktop"];
    };
  };
}
