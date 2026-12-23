{
  programs.tmux = {
    enable = true;
    # Claude Code interrupts on Esc; tmux's default holds it back 500ms.
    escapeTime = 0;
    mouse = true;
    focusEvents = true;
    terminal = "tmux-256color";
    historyLimit = 50000;
    extraConfig = ''
      # Size to whichever client (desk or phone) was used last, not the smallest.
      set -g window-size latest
      # Closing a Ghostty tab ends its session, as before tmux; detached
      # sessions otherwise kept Claude Code running for days.
      set -g destroy-unattached on
      # Session picker (Ctrl+Shift+S in Ghostty). Switching away would otherwise
      # destroy the session being left, because of destroy-unattached above.
      bind s choose-tree -Zs -O activity -F '#{pane_title}  (#{pane_current_command}, #{b:pane_current_path})#{?session_attached, open,}' { set destroy-unattached off ; switch-client -t '%%' }
      set -g status off
      # Pass the pane's title (set by fish or Claude Code) through to Ghostty's tab.
      set -g set-titles on
      set -g set-titles-string '#T'
      set -g set-clipboard on
      set -s extended-keys on
      set -as terminal-features 'xterm-ghostty:RGB:extkeys:clipboard'
    '';
  };
}
