{ tixpkgs }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib)
    literalExpression
    mkEnableOption
    mkIf
    mkOption
    mkPackageOption
    optionalAttrs
    types
    ;

  cfg = config.services.figcraft-server;

  settingsFormat = pkgs.formats.toml { };
  configFile = settingsFormat.generate "figcraft-server.toml" cfg.settings;

  # On a loopback address only a reverse proxy on this machine reaches the
  # server, so the unit refuses every other address.
  listenHost = builtins.match "(.*):[0-9]+" cfg.settings.listen;
  loopback =
    listenHost != null
    && lib.any (prefix: lib.hasPrefix prefix (lib.head listenHost)) [
      "127."
      "[::1]"
      "localhost"
    ];
in
{
  meta.maintainers = with lib.maintainers; [ _74k1 ];

  options.services.figcraft-server = {
    enable = mkEnableOption "figcraft-server, the collaboration server of FigCraft";

    package = mkPackageOption tixpkgs "figcraft-server" { };

    settings = mkOption {
      type = types.submodule {
        freeformType = settingsFormat.type;

        options = {
          listen = mkOption {
            type = types.str;
            default = "127.0.0.1:47900";
            example = "0.0.0.0:47900";
            description = ''
              Address and port the server listens on (plain WebSocket). On a
              loopback address the service accepts connections from this
              machine only, so put a TLS reverse proxy in front of it.
            '';
          };

          data = mkOption {
            type = types.str;
            default = "/var/lib/figcraft-server";
            readOnly = true;
            description = ''
              Data directory: the stored files, their links, the server key,
              blocked addresses and reports.
            '';
          };
        };
      };
      default = { };
      example = literalExpression ''
        {
          public_url = "wss://collab.example.com/";
          trusted_proxy = "127.0.0.1";
          open_publish = true;
          operator_contact = "abuse@example.com";
          terms_url = "https://example.com/figcraft-terms";
        }
      '';
      description = ''
        Settings written to `/etc/figcraft-server/server.toml`. The server
        refuses unknown keys. See the
        [configuration reference](https://github.com/storytold/figcraft/blob/main/docs/server.md#configuration).
      '';
    };
  };

  config = mkIf cfg.enable {
    # The admin commands (`key`, `files`, `links`, `block-ip`, `reports`) read
    # the same file: `sudo -u figcraft-server figcraft-server --config ... key`.
    environment.etc."figcraft-server/server.toml".source = configFile;
    environment.systemPackages = [ cfg.package ];

    systemd.services.figcraft-server = {
      description = "FigCraft collaboration server";
      documentation = [ "https://github.com/storytold/figcraft/blob/main/docs/server.md" ];
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];
      restartTriggers = [ configFile ];

      serviceConfig = {
        Type = "simple";
        User = "figcraft-server";
        Group = "figcraft-server";
        ExecStart = "${lib.getExe cfg.package} --config /etc/figcraft-server/server.toml";
        # On SIGTERM the server saves and compacts the open files first.
        TimeoutStopSec = 30;
        Restart = "on-failure";
        RestartSec = 2;
        # max_connections (512 by default) and the open files.
        LimitNOFILE = 4096;
        # Under memory pressure this service slows down, then it alone restarts.
        MemoryHigh = "60%";
        MemoryMax = "75%";
        StateDirectory = "figcraft-server";
        StateDirectoryMode = "0700";
        UMask = "0077";

        AmbientCapabilities = "";
        CapabilityBoundingSet = "";
        LockPersonality = true;
        MemoryDenyWriteExecute = true;
        NoNewPrivileges = true;
        PrivateDevices = true;
        PrivateIPC = true;
        PrivateMounts = true;
        PrivateTmp = true;
        PrivateUsers = true;
        ProcSubset = "pid";
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        ProtectSystem = "strict";
        RemoveIPC = true;
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        RestrictSUIDSGID = true;
        SystemCallArchitectures = "native";
        SystemCallErrorNumber = "EPERM";
        SystemCallFilter = [
          "@system-service"
          "~@privileged"
          "~@resources"
        ];
      }
      // optionalAttrs loopback {
        IPAddressAllow = "localhost";
        IPAddressDeny = "any";
      };
    };

    users.users.figcraft-server = {
      description = "figcraft-server service user";
      group = "figcraft-server";
      home = cfg.settings.data;
      isSystemUser = true;
    };

    users.groups.figcraft-server = { };
  };
}
