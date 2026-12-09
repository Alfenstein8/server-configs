{ pkgs, ... }:
{
  imports = [
    # ./quantumsurvivors.nix
    ./soundmachine.nix
    ./hyggr-proto.nix
    ./hyggr-next.nix
    ./hyggr2.nix
    # ./kajak.nix
  ];
}
