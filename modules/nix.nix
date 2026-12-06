
{ ... }:

{
  # 允许所有非自由软件
  nixpkgs.config.allowUnfree = true;

  # Nix 实验特性
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };
}

