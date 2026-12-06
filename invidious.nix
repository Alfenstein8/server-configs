# Invidious: a YouTube frontend at yt.<domain>. Subscriptions, history and
# playlists live in Invidious's own accounts (in the local Postgres, so
# backup.nix's pg_dumpall covers them), not in a Google account.
#
# Invidious has no OIDC, so Authelia stands in front of it as a gate
# (sso.forward) and the Invidious account is a second, local login behind it.
# Registration is left open on purpose: only Authelia's admins reach the page.
# Make your account at yt.<domain>/login, then import subscriptions from
# Settings > Import/export (Google Takeout CSV, NewPipe, FreeTube).
#
# The gate also means apps that use an instance's API (FreeTube, Clipious) can't
# point at this one -- they don't carry the Authelia cookie.
#
# Playback needs invidious-companion, which does the YouTube-facing work that
# breaks whenever YouTube changes something (it replaced inv-sig-helper). It is
# not in nixpkgs, so it runs as a Podman container. Invidious talks to it on
# loopback and proxies its streams itself (no public_url), so the browser only
# ever talks to yt.<domain>.
#
# The two share a 16-character key, kept twice since each wants its own format:
#   secrets/invidious-companion.age      SERVER_SECRET_KEY=<key>   (podman env file)
#   secrets/invidious-companion-key.age  {"invidious_companion_key":"<key>"}
# To rotate it, write both with the same new key (e.g. from `pwgen 16 1`).
{ config, ... }:
let
  port = 3040; # 3000 Forgejo, 3001 uptime-kuma, 3002 dawarich, 3005-3007 adguard/headscale/headplane, 3010 Grafana, 3030 umami
  companionPort = 8282;
in
{
  age.secrets = {
    # Read by podman, which runs as root: the default root-only mode is enough.
    invidious-companion.file = ./secrets/invidious-companion.age;
    # Handed to the DynamicUser invidious.service with LoadCredential below,
    # so root-only is enough here too.
    invidious-companion-key.file = ./secrets/invidious-companion-key.age;
  };

  services.invidious = {
    enable = true;
    inherit port;
    address = "127.0.0.1";
    domain = config.shlam.services.invidious.host;
    database.createLocally = true;
    # Merged over settings by the module's start script, which runs as the
    # service's dynamic user -- hence the credential rather than the agenix path.
    extraSettingsFile = "/run/credentials/invidious.service/companion-key";
    settings = {
      # Behind Caddy's TLS: build https://<domain>/ links, not :3040 ones.
      https_only = true;
      external_port = 443;

      invidious_companion = [ { private_url = "http://127.0.0.1:${toString companionPort}/companion"; } ];

      registration_enabled = true;
      login_enabled = true;
      # Only Authelia-authenticated admins reach the form; a captcha adds nothing.
      captcha_enabled = false;
      statistics_enabled = false;

      default_user_preferences = {
        # Stream video through the server, so devices never contact Google.
        local = true;
        quality = "dash";
      };
    };
  };

  systemd.services.invidious = {
    after = [ "podman-invidious-companion.service" ];
    wants = [ "podman-invidious-companion.service" ];
    serviceConfig.LoadCredential = [
      "companion-key:${config.age.secrets.invidious-companion-key.path}"
    ];
  };

  virtualisation.oci-containers.containers.invidious-companion = {
    # :latest on purpose, the one image here that isn't pinned. Upstream only
    # publishes `latest` and `master-<sha>` tags, the latter expire from quay
    # after 12 weeks, and bump-images.sh won't move a tag with no version in it.
    # And this is the part that has to keep up with YouTube: an old one simply
    # stops playing videos. So it pulls a newer image on every (re)start, and
    # restarts daily below.
    image = "quay.io/invidious/invidious-companion:latest";
    pull = "newer";
    environmentFiles = [ config.age.secrets.invidious-companion.path ];
    ports = [ "127.0.0.1:${toString companionPort}:8282" ];
    volumes = [ "invidious-companion-cache:/var/tmp/youtubei.js:rw" ];
    # As upstream's compose.
    extraOptions = [
      "--cap-drop=ALL"
      "--read-only"
      "--security-opt=no-new-privileges"
    ];
  };

  systemd.services.podman-invidious-companion.serviceConfig = {
    RuntimeMaxSec = "1d";
    RuntimeRandomizedExtraSec = "1h";
  };

  shlam.services.invidious = {
    subdomain = "yt";
    inherit port;
    sso.forward = true;
    dashboard = {
      title = "Invidious";
      group = "Media";
      order = 45;
      icon = "invidious.svg";
      description = "YouTube, privately";
    };
  };
}
