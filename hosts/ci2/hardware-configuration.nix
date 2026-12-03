# Ryzen 5 7600X, 32 GB, 990 PRO 2 TB shared with Windows
# (p1 ESP, p3 Windows, p5 BOOT, p6 nixos).
{
  config,
  lib,
  modulesPath,
  ...
}: {
  imports = [(modulesPath + "/installer/scan/not-detected.nix")];

  boot.initrd.availableKernelModules = ["nvme" "xhci_pci_prom21" "ahci" "xhci_pci" "usb_storage" "usbhid" "sd_mod"];
  boot.kernelModules = ["kvm-amd"];

  fileSystems = {
    "/" = {
      device = "/dev/disk/by-label/nixos";
      fsType = "ext4";
    };
    # XBOOTLDR
    "/boot" = {
      device = "/dev/disk/by-label/BOOT";
      fsType = "vfat";
      options = ["fmask=0077" "dmask=0077"];
    };
    # Windows' ESP
    "/efi" = {
      device = "/dev/disk/by-uuid/EC63-4AC0";
      fsType = "vfat";
      options = ["fmask=0077" "dmask=0077"];
    };
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
