# Anthropic's .deb in an FHS env: Cowork expects QEMU, OVMF and virtiofsd at
# Debian paths. Bump with ./update.sh.
{
  lib,
  stdenvNoCC,
  fetchurl,
  dpkg,
  buildFHSEnv,
  runCommand,
  OVMF,
}: let
  pname = "claude-desktop";
  version = "6.28899.6";

  src = fetchurl {
    url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${version}_amd64.deb";
    hash = "sha256-fjgWAdhlcBSWQ9Uum4nCZXWrEvp4iqQf/dTMpbBjjPg=";
  };

  unpacked = stdenvNoCC.mkDerivation {
    pname = "${pname}-unpacked";
    inherit version src;
    nativeBuildInputs = [dpkg];
    # --no-same-permissions: the setuid bit on chrome-sandbox cannot exist in the store.
    unpackPhase = "dpkg-deb --fsys-tarfile $src | tar -x --no-same-permissions --no-same-owner";
    dontPatchELF = true;
    dontStrip = true;
    installPhase = ''
      mkdir -p $out
      cp -r usr/lib usr/share $out/
      substituteInPlace $out/share/applications/com.anthropic.Claude.desktop \
        --replace-fail "Exec=claude-desktop" "Exec=${pname}"
      mkdir -p $out/share/mime/packages
      cp $out/lib/claude-desktop/resources/linux-mime/com.anthropic.Claude.xml $out/share/mime/packages/
    '';
  };

  # Debian's firmware layout, which Cowork's VM launcher expects.
  ovmfDebianLayout = runCommand "ovmf-debian-layout" {} ''
    mkdir -p $out/share/OVMF
    ln -s ${OVMF.fd}/FV/OVMF_CODE.fd $out/share/OVMF/OVMF_CODE.fd
    ln -s ${OVMF.fd}/FV/OVMF_VARS.fd $out/share/OVMF/OVMF_VARS.fd
  '';
in
  buildFHSEnv {
    inherit pname version;

    targetPkgs = pkgs:
      (with pkgs; [
        # Electron runtime
        alsa-lib
        at-spi2-atk
        at-spi2-core
        atk
        cairo
        cups
        dbus
        expat
        glib
        gtk3
        libdrm
        libgbm
        libglvnd
        libnotify
        libpulseaudio
        libsecret
        libuuid
        libxkbcommon
        mesa
        nspr
        nss
        pango
        pipewire
        systemd
        vulkan-loader
        wayland
        libayatana-appindicator
        libx11
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxrandr
        libxtst
        libxcb
        libxshmfence
        # Tools the app shells out to
        xdg-utils
        cacert
        bubblewrap
        socat
        openssh
        git
        # Cowork VM
        qemu_kvm
        virtiofsd
      ])
      ++ [ovmfDebianLayout];

    runScript = "${unpacked}/lib/claude-desktop/claude-desktop";

    extraInstallCommands = ''
      mkdir -p $out/share
      cp -r ${unpacked}/share/{applications,icons,pixmaps,mime} $out/share/
    '';

    passthru = {inherit unpacked src;};

    meta = {
      description = "Claude desktop app (Linux beta), from Anthropic's .deb";
      homepage = "https://code.claude.com/docs/en/desktop-linux";
      license = lib.licenses.unfree;
      platforms = ["x86_64-linux"];
      mainProgram = pname;
    };
  }
