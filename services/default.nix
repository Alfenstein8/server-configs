{ pkgs, ... }:
{
  imports = [
    # ./quantumsurvivors.nix
    ./soundmachine.nix
    ./hyggr.nix
    ./hyggr-next.nix
    ./hyggr2.nix
    # ./kajak.nix
  ];
}
