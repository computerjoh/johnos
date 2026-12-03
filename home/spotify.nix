{pkgs, ...}: {
  programs.spotify-player = {
    enable = true;
    package = (pkgs.spotify-player.override {withAudioBackend = "alsa";}).overrideAttrs (old: {
      buildFeatures = old.buildFeatures ++ ["pixelate"];
    });

    settings = {
      theme = "default";
      playback_window_position = "Top";

      copy_command = {
        command = "wl-copy";
        args = [];
      };

      device = {
        audio_cache = false;
        normalization = false;
      };
    };
  };
}
