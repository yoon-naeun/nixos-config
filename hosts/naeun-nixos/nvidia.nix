{ ... }:

{
  hardware.graphics.enable = true;

  # Intel 核显负责日常桌面渲染，NVIDIA 独显按需使用。
  services.xserver.videoDrivers = [
    "modesetting"
    "nvidia"
  ];

  hardware.nvidia = {
    branch = "stable";
    open = true;
    modesetting.enable = true;

    # 混合显卡笔记本空闲时允许独显进入低功耗状态。
    powerManagement.finegrained = true;

    prime = {
      intelBusId = "PCI:0@0:2:0";
      nvidiaBusId = "PCI:1@0:0:0";

      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
    };
  };
}
