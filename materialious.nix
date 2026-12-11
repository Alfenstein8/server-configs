# Materialious account server at materialious.<domain>: the "Materialious
# Instance" in the app's settings. It keeps its own users, and syncs watch
# history, progress, subscriptions and settings between the phone and the
# desktop app. Invidious (invidious.nix) stays the video backend.
#
# Like invidious.nix, LAN and tailnet only (no publicPort).
#
# In each app, set Materialious Instance to https://materialious.<domain> and
# log in, or use Quick Connect from a device that already is. Registration is
# closed; to add an account, set PUBLIC_REGISTRATION_ALLOWED = "true", deploy,
# sign up, and close it again.
#
# State is one SQLite file under /mnt/storage/data/materialious, so the nightly
# restic snapshot carries it; backup.nix also takes a consistent copy with
# sqlite3 .backup first.
#
#   secrets/materialious.age   COOKIE_SECRET=<openssl rand -hex 32>
{ config, ... }:
let
  port = 3045; # the container's own 3000 is Forgejo's on the host
  dataDir = "/mnt/storage/data/materialious";
in
{
  # Read by podman, which runs as root: the default root-only mode is enough.
  age.secrets.materialious.file = ./secrets/materialious.age;

  virtualisation.oci-containers.containers.materialious = {
    # The "full" image, with the account backend; plain materialious is the
    # frontend alone. Pinned: bump-images.sh moves it along with the rest.
    image = "docker.io/wardpearce/materialious-full:1.19.12";
    environment = {
      ORIGIN = config.shlam.services.materialious.url;
      DATABASE_CONNECTION_URI = "sqlite:///materialious-data/materialious.db";
      PUBLIC_INTERNAL_AUTH = "true";
      PUBLIC_REQUIRE_AUTH = "true";
      # Closed; see the top of this file for adding an account.
      PUBLIC_REGISTRATION_ALLOWED = "false";
      # Sign in on another device with a short code from a signed-in one.
      PUBLIC_QUICK_CONNECT = "true";
      PUBLIC_DEFAULT_INVIDIOUS_INSTANCE = config.shlam.services.invidious.url;
      # Behind Caddy: rate limiting by the client's address, not Caddy's.
      ADDRESS_HEADER = "X-Forwarded-For";
      XFF_DEPTH = "1";
    };
    environmentFiles = [ config.age.secrets.materialious.path ];
    volumes = [ "${dataDir}:/materialious-data" ];
    # Loopback only; Caddy is the way in.
    ports = [ "127.0.0.1:${toString port}:3000" ];
    log-driver = "journald";
  };

  systemd.tmpfiles.rules = [ "d ${dataDir} 0750 root root -" ];

  shlam.services.materialious = {
    inherit port;
    dashboard = {
      title = "Materialious";
      group = "Media";
      order = 46;
      icon = "mdi-sync";
      description = "Sync for the YouTube apps";
    };
  };
}
