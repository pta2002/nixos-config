{
  boot.kernelParams = [ "nvidia.rm_firmware_active=all" ];

  boot.initrd.availableKernelModules = [
    "xhci-tegra"
    "ucsi_ccg"
    "typec_ucsi"
    "typec"
    "nvme"
    "phy-tegra-xusb"
    "i2c-tegra"
    "phy_tegra194_p2u"
    "pcie_tegra194"
    "pwm-fan"
    "uas"
    "r8152"
    "phy-tegra194-p2u"
    "nvme-core"
    "tegra-bpmp-thermal"
    "pwm-tegra"
  ];
}
