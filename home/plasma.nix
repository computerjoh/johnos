{pkgs, ...}: let
  wallpaper = ../assets/wallpaper.jpg;
in {
  programs.plasma = {
    enable = true;
    overrideConfig = true;
    kscreenlocker = {
      autoLock = false;
      timeout = 0;
      lockOnResume = false;
      passwordRequired = false;
      lockOnStartup = false;
    };
    powerdevil.AC = {
      autoSuspend = {
        action = "nothing";
        idleTimeout = null;
      };
      dimDisplay = {
        enable = false;
        idleTimeout = null;
      };
      displayBrightness = 100;
      turnOffDisplay = {
        idleTimeout = "never";
        idleTimeoutWhenLocked = null;
      };
      powerProfile = "performance";
      whenSleepingEnter = null;
    };
    startup.startupScript = {
      "solaar" = {
        text = "${pkgs.solaar}/bin/solaar --window=hide &";
        priority = 5;
        runAlways = true;
      };
      # plasma-manager's wallpaper script can run before plasmashell is ready
      # on boot and silently no-op; re-apply after a delay.
      "fix-wallpaper-race" = {
        text = ''
          sleep 5
          qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
            let allDesktops = desktops();
            for (const d of allDesktops) {
              d.wallpaperPlugin = "org.kde.image";
              d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
              d.writeConfig("Image", "file://${wallpaper}");
            }
          '
        '';
        priority = 8;
        runAlways = true;
      };
    };
    workspace = {
      lookAndFeel = "org.kde.breezedark.desktop";
      theme = "breeze-dark";
      iconTheme = "Papirus";
      inherit wallpaper;
    };
    # Baloo crash-looped indexing node_modules; KDE file search isn't used.
    configFile.baloofilerc."Basic Settings"."Indexing-Enabled" = false;
    kwin.effects = {
      minimization.animation = "off";
      windowOpenClose.animation = "off";
    };
    input.mice = let
      mkMouse = {
        name,
        productId,
      }: {
        acceleration = 0.0;
        accelerationProfile = "none";
        enable = true;
        leftHanded = false;
        middleButtonEmulation = false;
        naturalScroll = false;
        scrollSpeed = 1;
        vendorId = "046d";
        inherit name productId;
      };
    in
      map mkMouse [
        {
          name = "Logitech USB Receiver";
          productId = "c547";
        }
        {
          name = "Logitech PRO X Wireless";
          productId = "c094";
        }
      ];
  };
}
