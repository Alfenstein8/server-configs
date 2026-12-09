let
  homeserver = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIbSz/PgJO5EEYmyKSuFMZZczqlrfJ/NSXDUritstkN/";
in
{
  "spaceship.age".publicKeys = [ homeserver ];
  "simply.age".publicKeys = [ homeserver ];
  "restic.age".publicKeys = [ homeserver ];
  "backblaze.age".publicKeys = [ homeserver ];
  "immich.age".publicKeys = [ homeserver ];
  "airvpn.age".publicKeys = [ homeserver ];
  "wireguard.age".publicKeys = [ homeserver ];
  "grafana.age".publicKeys = [ homeserver ];
  "ntfy.age".publicKeys = [ homeserver ];
  "ntfy-homeserver.age".publicKeys = [ homeserver ];
  "claude-ops.age".publicKeys = [ homeserver ];
  "claude-ops-grafana.age".publicKeys = [ homeserver ];
  "restic-htpasswd.age".publicKeys = [ homeserver ];
  "restic-client-backup.age".publicKeys = [ homeserver ];
  "restic-client-laptop-backup.age".publicKeys = [ homeserver ];
  "freshrss.age".publicKeys = [ homeserver ];
  "headplane.age".publicKeys = [ homeserver ];
  "tailscale-authkey.age".publicKeys = [ homeserver ];
  "qbit-manage.age".publicKeys = [ homeserver ];
  "homepage.age".publicKeys = [ homeserver ];
  "forgejo-runner.age".publicKeys = [ homeserver ];
  "radicale-users.age".publicKeys = [ homeserver ];
  "adguardhome-password.age".publicKeys = [ homeserver ];
  "storagebox-ssh.age".publicKeys = [ homeserver ];
  "umami.age".publicKeys = [ homeserver ];
  "samba-shares.age".publicKeys = [ homeserver ];
  "grafana-oidc.age".publicKeys = [ homeserver ];
  # Authelia (authelia.nix)
  "authelia-jwt.age".publicKeys = [ homeserver ];
  "authelia-session.age".publicKeys = [ homeserver ];
  "authelia-storage.age".publicKeys = [ homeserver ];
  "authelia-oidc-hmac.age".publicKeys = [ homeserver ];
  "authelia-oidc-issuer.age".publicKeys = [ homeserver ];
  "authelia-users.age".publicKeys = [ homeserver ];
  "authelia-grafana-digest.age".publicKeys = [ homeserver ];
  "authelia-headplane-digest.age".publicKeys = [ homeserver ];
  "authelia-smtp-user.age".publicKeys = [ homeserver ];
  "authelia-smtp-password.age".publicKeys = [ homeserver ];
  "headplane-oidc.age".publicKeys = [ homeserver ];
  "authelia-immich-digest.age".publicKeys = [ homeserver ];
  "immich-oidc.age".publicKeys = [ homeserver ];
  "authelia-forgejo-digest.age".publicKeys = [ homeserver ];
  "forgejo-oidc.age".publicKeys = [ homeserver ];
  # The Hyggr prototype (services/hyggr-proto.nix)
  "hyggr.age".publicKeys = [ homeserver ];
  "hyggr-firebase.age".publicKeys = [ homeserver ];
  "hyggr-google-services.age".publicKeys = [ homeserver ];
  "hyggr-smtp-user.age".publicKeys = [ homeserver ];
  # Hyggr, the real project (services/hyggr-next.nix)
  "hyggr-next.age".publicKeys = [ homeserver ];
  "hyggr-next-smtp-password.age".publicKeys = [ homeserver ];
  # Hyggr's second instance, for testing federation (services/hyggr2.nix)
  "hyggr2.age".publicKeys = [ homeserver ];
  # Nix's GitHub token, for the private Hyggr/Hyggr input (services/hyggr-next.nix)
  "github-token.age".publicKeys = [ homeserver ];
  # TubeArchivist (tubearchivist/docker-compose.nix)
  "tubearchivist.age".publicKeys = [ homeserver ];
  # Invidious (invidious.nix)
  "invidious-companion.age".publicKeys = [ homeserver ];
  "invidious-companion-key.age".publicKeys = [ homeserver ];
  # Materialious (materialious.nix)
  "materialious.age".publicKeys = [ homeserver ];
  # RomM (romm.nix)
  "romm.age".publicKeys = [ homeserver ];
  "romm-db.age".publicKeys = [ homeserver ];
  "authelia-romm-digest.age".publicKeys = [ homeserver ];

  # GameVault (gamevault.nix)
  "gamevault.age".publicKeys = [ homeserver ];
  "authelia-gamevault-digest.age".publicKeys = [ homeserver ];
}
