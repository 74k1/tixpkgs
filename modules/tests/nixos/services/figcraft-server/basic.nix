{ module, pkgs, ... }:
{
  name = "figcraft-server-nixos";

  nodes.machine = {
    imports = [ module ];

    environment.systemPackages = [ pkgs.curl ];

    services.figcraft-server = {
      enable = true;
      settings = {
        public_url = "wss://collab.example.com/";
        trusted_proxy = "127.0.0.1";
        open_publish = true;
        operator_contact = "abuse@example.com";
      };
    };
  };

  testScript = ''
    start_all()

    machine.wait_for_unit("figcraft-server.service")
    machine.wait_for_open_port(47900)

    machine.succeed("curl --fail --show-error http://127.0.0.1:47900/healthz")

    admin = "runuser -u figcraft-server -- figcraft-server --config /etc/figcraft-server/server.toml"
    machine.succeed(f"{admin} check")
    machine.succeed(f"{admin} healthcheck")
    machine.succeed(f"{admin} files list")

    machine.succeed("stat -c %a /var/lib/figcraft-server | grep -Fx 700")
    machine.succeed("test -f /var/lib/figcraft-server/server.key")

    # The endpoint is public: the unit must stay SAFE (exposure 0.9 or less).
    machine.succeed("systemd-analyze security --threshold=9 --no-pager figcraft-server.service")
  '';
}
