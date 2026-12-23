{
  programs.ghostty = {
    enable = true;
    settings = {
      theme = "0x96f";
      # Every tab is a tmux session, so the phone can attach to it over SSH.
      command = "tmux new-session";
      # performable: ctrl+c copies only with a selection, otherwise sends SIGINT
      keybind = [
        "performable:ctrl+c=copy_to_clipboard"
        "ctrl+v=paste_from_clipboard"
        "ctrl+t=new_tab"
        # tmux prefix (ctrl+b) then s: the session picker in tmux.nix
        "ctrl+shift+s=text:\\x02s"
      ];
    };
  };
}
