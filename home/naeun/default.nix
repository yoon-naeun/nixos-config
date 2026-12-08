
{ ... }:

{
  imports = [
    ./desktop.nix
    ./input-method.nix
    ./packages.nix
  ];

  home.stateVersion = "26.11";
}

