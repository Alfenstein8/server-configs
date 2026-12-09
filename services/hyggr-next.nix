# Hyggr, the group's real project (github.com/Hyggr/Hyggr), next to the prototype
# in ./hyggr-proto.nix. Its NixOS module comes from the flake input `hyggr-next`, named
# services.hyggr-next so it doesn't clash with the prototype's services.hyggr. It
# runs the Go server and its own Synapse on this host's PostgreSQL, which
# ../backup.nix already dumps.
#
# Hyggr/Hyggr is private, so Nix needs a GitHub token to fetch it: here, and
# wherever flake.lock gets updated. Two steps, each followed by a switch:
#   1. secrets/github-token.age (ageGen secrets/github-token.age), one line:
#        access-tokens = github.com=<token>
#      A fine-grained token with read access to Hyggr/Hyggr's contents.
#   2. secrets/hyggr-next.age: Synapse's registration shared secret, one line
#      (openssl rand -hex 32). The bot's and guests' passwords derive from it, so
#      keep it.
# Until both exist Hyggr stays off with a warning, and the input isn't fetched.
#
# Email (confirming an address, a forgotten password) goes through Brevo, like the
# prototype's, from hyggr@<host>, so Brevo must have that domain (with its SPF/DKIM
# records). The login is the prototype's secrets/hyggr-smtp-user.age, and the
# password is an SMTP key of its own in secrets/hyggr-next-smtp-password.age, just
# the key (Brevo, SMTP & API, "Generate a new SMTP key"; ageGen it). Until that
# file exists Hyggr runs without email, with a warning. The module's `smtp` option
# needs a hyggr-next input from after Hyggr/Hyggr#201: `nix flake update hyggr-next`
# before adding the key.
#
# The Matrix server name is the host below. It can never change once accounts
# exist, so settle the name before step 2.
#
# Deploys: every commit on Hyggr/Hyggr's main whose CI passed goes live within
# minutes (autoDeploy below, no rebuild here). `journalctl -u hyggr-next-deploy`
# shows them; `nix-env --rollback --profile /nix/var/nix/profiles/hyggr-next`
# undoes one. Changes to the module itself still need
# `nix flake update hyggr-next` and a rebuild.
{
  config,
  lib,
  inputs,
  ...
}:
let
  name = "hyggr-next";
  tokenReady = builtins.pathExists ../secrets/github-token.age;
  ready = tokenReady && builtins.pathExists ../secrets/hyggr-next.age;
  smtpReady = builtins.pathExists ../secrets/hyggr-next-smtp-password.age;
in
{
  imports = lib.optional ready (inputs.hyggr-next.lib.mkModule { inherit name; });

  config = lib.mkMerge [
    {
      warnings =
        lib.optional (!ready)
          "Hyggr (hyggr-next) is off until secrets/github-token.age and secrets/hyggr-next.age exist (see services/hyggr-next.nix)"
        ++
          lib.optional (ready && !smtpReady)
            "Hyggr (hyggr-next) sends no email until secrets/hyggr-next-smtp-password.age exists (see services/hyggr-next.nix)";

      shlam.services.${name} = {
        subdomain = "hyggr";
        # hyggr.shlambert.top is the prototype's.
        oldHost = null;
        # No port: the module's site (web app, API, Synapse) is the whole vhost.
        extraConfig = lib.mkIf ready config.services.${name}.caddySite;
        vhost = ready;
        # Public, like the prototype: the router's WAN 443/80 reach 8443/8880.
        publicPort = if ready then 8443 else null;
        publicHttpPort = if ready then 8880 else null;
        dashboard = lib.mkIf ready {
          title = "Hyggr";
          group = "Productivity & Utilities";
          shared = true;
          order = 91;
          icon = "mdi-calendar-account";
          description = "Make plans with friends (new version)";
        };
      };
    }

    (lib.mkIf tokenReady {
      age.secrets.github-token.file = ../secrets/github-token.age;
      # Lets Nix fetch the private repository.
      nix.extraOptions = "!include ${config.age.secrets.github-token.path}";
    })

    (lib.optionalAttrs ready {
      age.secrets.hyggr-next.file = ../secrets/hyggr-next.age;

      services.${name} = {
        enable = true;
        domain = config.shlam.services.${name}.host;
        # The prototype has 3870 and 8008.
        port = 3871;
        synapsePort = 8018;
        sharedSecretFile = config.age.secrets.hyggr-next.path;
        # The registry serves the site (above), with the wildcard certificate.
        configureCaddy = false;
        autoDeploy = {
          enable = true;
          # The same token Nix fetches the repository with (see the top).
          tokenFile = config.age.secrets.github-token.path;
        };
      };

      # Synapse's signing key and uploaded media. Its database and the Go
      # server's are in PostgreSQL, which ../backup.nix dumps.
      services.restic.backups.storagebox.paths = [ "/var/lib/private/${name}-synapse" ];
    })

    (lib.optionalAttrs (ready && smtpReady) {
      age.secrets.hyggr-next-smtp-user.file = ../secrets/hyggr-smtp-user.age;
      age.secrets.hyggr-next-smtp-password.file = ../secrets/hyggr-next-smtp-password.age;

      services.${name}.smtp = {
        host = "smtp-relay.brevo.com";
        port = 587;
        # hyggr.zam.dk: Brevo needs its SPF/DKIM records.
        from = "hyggr@${config.shlam.services.${name}.host}";
        userFile = config.age.secrets.hyggr-next-smtp-user.path;
        passwordFile = config.age.secrets.hyggr-next-smtp-password.path;
      };
    })
  ];
}
