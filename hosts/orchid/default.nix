{ config, ... }:
let
  nfsOpts = "x-systemd.automount,x-systemd.idle-timeout=60,x-systemd.device-timeout=175,x-systemd.mount-timeout=5s,noauto,soft";
in
{
  imports = [
  ];

  boot.loader.grub.device = "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_drive-scsi0";
  networking.hostId = "22c6e578";

  boot.supportedFilesystems = [ "zfs" ];
  boot.kernelParams = [ "zfs.zfs_arc_max=0" ];
  boot.zfs.extraPools = [ "orchid" ];
  services.zfs = {
    autoScrub.enable = true;
  };

  services.sanoid = {
    enable = true;
    datasets = {
      "orchid" = {
        autoprune = true;
        daily = 3;
        hourly = 24;
        recursive = true;
      };
    };
  };

  # fileSystems."/orchid" = {
  #   device = "orchid";
  #   fsType = "virtiofs";
  #   options = [
  #     "nofail"
  #   ];
  # };
  #
  # systemd.services.docker.after = [ "orchid.mount"];
  # systemd.services.docker.requires = [ "orchid.mount"];

  services.rpcbind.enable = true; # needed for NFS

  fileSystems."/rendon/orchidbackups" = {
    device = "192.168.1.146:/mnt/rendon/orchidbackups";
    fsType = "nfs";
    options = [
      "${nfsOpts}"
      "user"
    ];
  };
  fileSystems."/rendon/Books" = {
    device = "192.168.1.146:/mnt/rendon/Books";
    fsType = "nfs";
    options = [ "${nfsOpts}" ];
  };
}
