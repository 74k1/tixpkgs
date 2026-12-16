> [!IMPORTANT]
> This module might not cover everything you need. If you run into missing options or rough edges, please [open an issue](https://github.com/74k1/tixpkgs/issues) or send a PR. :)
>
> Contributions are always welcome!

# `nixosModules'.services.figcraft-server`

figcraft-server is the collaboration server of [FigCraft](https://github.com/storytold/figcraft).
It keeps shared files, serves their live sessions and gives out share links to edit, comment or
view. The app's **Share ▸ Online** talks to it. `wss://collab.craftapps.dev/` is the public
instance of the FigCraft team; this module runs your own.

Of the Crafting Apps, only FigCraft has live collaboration at the moment.

## Info

- Project Website: `https://getartcraft.com/apps/figcraft`
- Project Source: `https://github.com/storytold/figcraft`
- Project Docs: `https://github.com/storytold/figcraft/blob/main/docs/server.md`

## Quick start

```nix
{
  inputs,
  ...
}: {
  imports = [
    inputs.tixpkgs.nixosModules'.services.figcraft-server
    # or
    inputs.tixpkgs.nixosModules."services/figcraft-server"
  ];

  services.figcraft-server = {
    enable = true;
    settings = {
      public_url = "wss://collab.example.com/";
      trusted_proxy = "127.0.0.1";
    };
  };
}
```

The server listens on `127.0.0.1:47900` and speaks plain WebSocket. Put a TLS reverse proxy in
front of it (see below), then set `wss://collab.example.com/` as the server in FigCraft's
Preferences.

## Behind a reverse proxy

nginx, with a certificate from Let's Encrypt:

```nix
services.nginx = {
  enable = true;
  recommendedProxySettings = true; # Host and X-Forwarded-For
  recommendedTlsSettings = true;
  virtualHosts."collab.example.com" = {
    enableACME = true;
    forceSSL = true;
    locations."/" = {
      proxyPass = "http://127.0.0.1:47900";
      proxyWebsockets = true;
      # Above the server's 45-second idle limit (apps ping every 15 seconds).
      extraConfig = ''
        proxy_read_timeout 120s;
        proxy_send_timeout 120s;
      '';
    };
  };
};
```

Caddy gets the certificate and passes WebSocket upgrades through on its own:

```nix
services.caddy = {
  enable = true;
  virtualHosts."collab.example.com".extraConfig = ''
    reverse_proxy 127.0.0.1:47900
  '';
};
```

Two settings belong with the proxy:

- `public_url`: how share links name the server. Without it, links name `127.0.0.1:47900`.
- `trusted_proxy`: the proxy's address. The server then counts each client by the last address
  in `X-Forwarded-For` and believes that header from no one else. Without it, every client counts
  as the proxy, so the limits per address of one person stop everyone.

To serve it under a path, forward the prefix unchanged (`locations."/figcraft/"`) and set
`public_url = "wss://example.com/figcraft/"`.

## Running a public server

With `open_publish = true`, anyone can publish files without the server key, within limits per
address. Upstream's values for a small public server (2 GB of memory, a 25 to 50 GB disk):

```nix
services.figcraft-server.settings = {
  public_url = "wss://collab.example.com/";
  trusted_proxy = "127.0.0.1";
  open_publish = true;
  operator_contact = "abuse@example.com"; # shown where people publish
  terms_url = "https://example.com/figcraft-terms";
  idle_days = 30; # unopened files published without the key are deleted after this
  max_file_mb = 8;
  max_plugin_mb = 8;
  max_total_mb = 6144;
  max_files = 50000;
  max_files_per_ip = 20;
  max_mb_per_ip = 256;
  messages_per_second = 600;
  connects_per_minute = 60;
};
```

You answer for what people publish on your server: read the reports and remove what breaks your
terms. Files are not end-to-end encrypted. Whoever runs the server can read every file, link and
report, and the server keeps the address each file came from. Say so in your terms.

## Administration

The admin commands run as the service user and read the same settings. While the server runs,
they talk to it over its port with the server key:

```sh
sudo -u figcraft-server figcraft-server --config /etc/figcraft-server/server.toml key           # publish address and key
sudo -u figcraft-server figcraft-server --config /etc/figcraft-server/server.toml files list --sort size
sudo -u figcraft-server figcraft-server --config /etc/figcraft-server/server.toml files remove FILE
sudo -u figcraft-server figcraft-server --config /etc/figcraft-server/server.toml reports
sudo -u figcraft-server figcraft-server --config /etc/figcraft-server/server.toml block-ip 203.0.113.7
```

`key --rotate` needs the server stopped (`systemctl stop figcraft-server`).

## Data and backups

Everything lives in `/var/lib/figcraft-server` (mode `0700`): the files, their links, the server
key in plain text, blocked addresses and reports. To keep it on another disk, mount that disk
there.

If you copy the directory while the server runs, the copy can catch a file between its snapshot
and its log, and that file loses its changes since its last compaction. So stop the service for
the copy, or take an atomic snapshot of the filesystem (ZFS, Btrfs, LVM). Keep the backups as
private as the server: they contain the server key.

## Hardening

On a loopback `listen` address (the default), the unit accepts connections from this machine only
(`IPAddressAllow=localhost`) and scores 0.9 (SAFE) on `systemd-analyze security`. The module test
fails if the score rises above 0.9.

On any other address, the address restriction is off (score 1.1, OK). Open the port in
`networking.firewall` yourself, and know that the server then speaks unencrypted WebSocket.

## All options

```nix
services.figcraft-server = {
  enable = true;
  package = inputs.tixpkgs.packages.${pkgs.stdenv.hostPlatform.system}.figcraft-server; # default
  settings = { # written to /etc/figcraft-server/server.toml, unknown keys stop the server
    listen = "127.0.0.1:47900"; # default
    # data = "/var/lib/figcraft-server"; # fixed, read-only option
    public_url = "wss://collab.example.com/";
    trusted_proxy = "127.0.0.1";
    open_publish = false; # default
    team_files = "edit"; # everyone who reaches the server sees the team list: edit, comment or view
    max_files = 1000; # default
    max_file_mb = 64; # default (16 with open_publish)
    max_connections = 512; # default
    # ...every key of the configuration reference:
    # https://github.com/storytold/figcraft/blob/main/docs/server.md#configuration
  };
};
```
