# A second instance of the real Hyggr (./hyggr-next.nix), at hyggr2.zam.dk, to
# test federation for real: joining an event on one with an account on the other
# (Hyggr/Hyggr#226), and rooms shared between the two homeservers. Same module,
# same deploys (every green commit on main), its own Synapse, databases and
# accounts. No email and no backups: it holds nothing worth keeping.
#
# Federation needs each server to reach the other at a public address. Synapse
# (and Hyggr's OpenID check) refuse private ones, so both names must resolve to
# the WAN address, also from this host; the router hairpins that back in. So:
#   - hyggr2.zam.dk needs a public A record at Simply.com pointing at the WAN
#     address, like hyggr.zam.dk. The *.zam.dk wildcard answers 192.168.0.188.
#   - AdGuard (../adguardhome.nix) must not rewrite either name to the LAN
#     address.
#
# Off until secrets/hyggr2.age exists: Synapse's registration shared secret, one
# line (openssl rand -hex 32). The server name is the host below and can never
# change once accounts exist; to start over, stop both units and drop the
# hyggr2 and hyggr2-synapse databases and /var/lib/private/hyggr2-synapse.
{
  config,
  lib,
  inputs,
  ...
}:
let
  name = "hyggr2";
  ready =
    builtins.pathExists ../secrets/github-token.age && builtins.pathExists ../secrets/hyggr2.age;
in
{
  imports = lib.optional ready (inputs.hyggr-next.lib.mkModule { inherit name; });

  config = lib.mkMerge [
    {
      warnings =
        lib.optional (!ready)
          "Hyggr (hyggr2) is off until secrets/github-token.age and secrets/hyggr2.age exist (see services/hyggr2.nix)";

      shlam.services.${name} = {
        oldHost = null;
        # No port: the module's site (web app, API, Synapse) is the whole vhost.
        extraConfig = lib.mkIf ready config.services.${name}.caddySite;
        vhost = ready;
        # Public, for federation: the router's WAN 443/80 reach 8443/8880.
        publicPort = if ready then 8443 else null;
        publicHttpPort = if ready then 8880 else null;
        dashboard = lib.mkIf ready {
          title = "Hyggr 2";
          group = "Productivity & Utilities";
          order = 92;
          icon = "mdi-calendar-account";
          description = "Second Hyggr, for testing federation";
        };
      };
    }

    (lib.optionalAttrs ready {
      age.secrets.hyggr2.file = ../secrets/hyggr2.age;

      services.${name} = {
        enable = true;
        domain = config.shlam.services.${name}.host;
        # hyggr-next has 3871 and 8018, the prototype 3870 and 8008.
        port = 3872;
        synapsePort = 8028;
        sharedSecretFile = config.age.secrets.hyggr2.path;
        # The registry serves the site (above), with the wildcard certificate.
        configureCaddy = false;
        autoDeploy = {
          enable = true;
          # The token Nix fetches the repository with (./hyggr-next.nix).
          tokenFile = config.age.secrets.github-token.path;
        };
      };
    })
  ];
}
