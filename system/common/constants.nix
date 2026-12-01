# =============================================================================
# Centralized constants: single source of truth for ports, IPs, paths.
# =============================================================================
#
# Imported via flake `specialArgs` and reachable in every system/HM module
# as `constants` (no need to `import` it manually).
#
# Two flavours of value live here:
#
#   1. INFRASTRUCTURE-SPECIFIC. LAN topology, ZFS pool layout, VPN IPs,
#      hostnames, public keys. **You almost certainly want to change these
#      when forking**: they describe my home network, not yours.
#
#   2. CONVENTIONAL. Port allocations, Wyoming TTS/STT port grid,
#      storage subdirectory names. Likely fine to keep as-is; pick
#      different ports only if you have a clash on your network.
#
# Each section below is annotated.
# =============================================================================
let
  # Tailscale addresses (auto-assigned by Headscale, stable per node key). These
  # are what every service URL and the DNS anchor resolve to. Read once from
  # `tailscale status`; only change if a node is deleted and re-registered.
  #
  # Re-enrolment does not give a host its old address back. Headscale allocates
  # sequentially (`prefixes.allocation`) and walks forward from the last address
  # it handed out, never backwards into ones a deleted node freed. A host whose
  # tailscaled.state is wiped presents a new machine key, so it lands as a fresh
  # node on a higher address. Reflashing the Pi moved it 100.64.0.1 -> 100.64.0.9
  # on 2026-08-20; the four IDs it burned through are still holes in the pool.
  ninhoVpnIp = "100.64.0.3";
  hubVpnIp = "100.64.0.5";
  rpiVpnIp = "100.64.0.9";
  headscaleHostname = "hetzner-nixos.ddns.net"; # Headscale control host (No-IP DDNS -> hub v4)
in
{
  # ---------------------------------------------------------------------------
  # Network: INFRASTRUCTURE-SPECIFIC
  # ---------------------------------------------------------------------------
  # `ninho` is my home server. `hub` is a Hetzner Cloud VM running the Headscale
  # control plane + tunnel adblock DNS resolver. `rpi` runs LAN adblock DNS +
  # Tang. All nodes reach each other over Tailscale (100.64.0.0/10, assigned by
  # Headscale).
  network = {
    lan = {
      subnet = "192.168.1.0/24";
      # ISP router. The subnet survived the 2026-08 provider swap; the gateway
      # did not (it was .254 on the old box).
      gateway = "192.168.1.1";
    };
    ninho = {
      vpnIp = ninhoVpnIp;
      hostname = "ninho.local";
      # DuckDNS name pointed at vpnIp. Every name under it resolves there too,
      # and services/tls.nix holds the wildcard certificate that covers them.
      domain = "ninho-bolt.duckdns.org";
      # Wired NIC (RTL8126A) + its MAC. Used to arm Wake-on-LAN on ninho and to
      # target the magic packet from the RPi so it can power ninho back on after
      # a mains outage.
      lanInterface = "enp11s0";
      lanMac = "a0:ad:9f:13:7e:80";
    };
    # Hetzner Cloud VM: Headscale control plane + tunnel adblock DNS resolver.
    hub = {
      publicHost = "2.28.9.140"; # rDNS static.140.9.28.2.clients.your-server.de
      ipv6 = "2a01:4f8:c015:61f9::1";
      vpnIp = hubVpnIp; # hub DNS resolver + service anchor address, over Tailscale
      externalInterface = "eth0"; # public NIC (usePredictableInterfaceNames = false)
    };
    # RPi: LAN adblock DNS + Tang. Also a tailnet node, but everything that
    # talks to it (ninho's clevis unlock, the DNS fallbacks, the ssh alias) uses
    # lanIp, because it is only ever reached from the LAN it serves.
    rpi = {
      lanIp = "192.168.1.110";
      vpnIp = rpiVpnIp; # 100.64.0.9, the RPi's tailscale address
    };
    # Tailscale/Headscale runs on the mandated 100.64.0.0/10 CGNAT range. The
    # subnet is used for trusted-network access control (e.g. home-assistant, the
    # hub adblock resolver ACL).
    tailscale = {
      subnet = "100.64.0.0/10";
    };

    # Self-hosted Headscale control plane (Tailscale coordinator) on the hub.
    # The DDNS name forward-resolves to hub.publicHost (2.28.9.140); clients dial
    # it as their --login-server, and headscale obtains its Let's Encrypt cert for
    # it. The adblock resolvers allowlist this name (see unbound-adblock.nix).
    headscale = {
      hostname = headscaleHostname;
      url = "https://${headscaleHostname}";
    };
  };

  # ---------------------------------------------------------------------------
  # Storage paths: INFRASTRUCTURE-SPECIFIC
  # ---------------------------------------------------------------------------
  # Mount points on the ninho server. `/storage` is a ZFS RAIDZ1 pool
  # (3× HDD); subdirectories are conventional but not enforced. Forks on
  # different layouts should rewrite these to wherever bulk data lives.
  storage = {
    root = "/storage";
    data = "/storage/data";
    media = "/storage/media";
    backup = "/storage/backup";
    torrents = "/storage/torrents";
  };

  # ---------------------------------------------------------------------------
  # Service ports: CONVENTIONAL
  # ---------------------------------------------------------------------------
  # Loose port-range conventions:
  #   2283        Immich (upstream default)
  #   3000        Grafana (upstream default)
  #   3333        Bitmagnet
  #   8080–8089   AI / inference / nix cache
  #   8090–8099   nix cache, *arr, dashboards
  #   8100–8199   media + tools (deluge, miniflux, etc.)
  #   8200–8299   media frontends
  #   8384        Syncthing (upstream default)
  #   8888        Atuin (upstream default)
  #   9090        Prometheus (upstream default)
  #  11987        CoolerControl
  #  19072        Supernote private cloud (upstream default, with 19443 and 18072)
  #  27701        Anki sync server
  ports = {
    nextcloud = 8081;
    immich = 2283;
    grafana = 3000;
    llamaswap = 8080;
    homepage = 8082;
    jellyfin = 8096;
    prowlarr = 8097;
    radarr = 8098;
    sonarr = 8099;
    lidarr = 8100;
    readarr = 8101;
    deluge = 8103;
    syncthing = 8384;
    coolercontrol = 11987;
    emanote = 7000;
    bitmagnet = 3333;
    miniflux = 8104;
    anki-sync-server = 27701;

    # New services
    ntfy = 8106;
    filebrowser = 8107;
    home-assistant = 8123;

    # Additional services
    redlib = 8108;
    agere-feed = 8109;
    searxng = 8110; # Metasearch: web search backend for the olaude wrappers
    owntracks = 8111; # OwnTracks: phone location intake + map, behind basic auth
    owntracks-recorder = 8117; # ...and the recorder itself, loopback only, behind that nginx
    frigate = 8114; # NVR (Docker stable-tensorrt): camera detection + clips + API
    pet-report = 8115; # Pet-activity journal over Frigate: web UI via nginx
    pet-report-backend = 8116; # ...and its API, loopback only, behind that nginx
    bazarr = 8112;
    open-webui = 8113;
    seerr = 5055;
    trek = 8120;
    wanderer = 8121; # Wanderer trail catalogue: web UI
    wanderer-db = 8122; # ...and its PocketBase admin, bound to 127.0.0.1 only
    comfy-ui = 8188;
    supernote = 19072; # Supernote private cloud: web UI and device sync over HTTP
    supernote-https = 19443; # ...the same behind the image's self-signed certificate
    supernote-sync = 18072; # ...and auto-sync, which upstream does not let you remap
    rabisco = 8234; # Supernote plugin's server; the tablet reaches it via nginx on 443

    # Monitoring
    prometheus = 9090;
    cadvisor = 9714; # upstream default is 8080, which llama-swap holds
    blackbox = 9115; # upstream default

    # Sync
    atuin = 8888;

    # Nix cache
    attic = 8090;

    # Tang (RPi): Clevis/LUKS auto-unlock key advertisement
    tang = 7654;
  };
}
