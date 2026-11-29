{ pkgs, ... }:
{
  imports = [
    # ./quantumsurvivors.nix
    ./soundmachine.nix
    ./hyggr.nix
    ./hyggr-next.nix
    # ./kajak.nix
  ];
}
