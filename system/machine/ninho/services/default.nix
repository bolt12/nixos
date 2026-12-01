{ ... }:
{
  imports = [
    ./permissions.nix # Centralized permission management
    ./databases.nix # PostgreSQL
    ./nextcloud.nix # File sync
    ./immich.nix # Photo backup
    ./llama-cpp.nix # LLM inference with CUDA
    ./homepage.nix # Dashboard
    ./monitoring # Grafana + Prometheus + exporters
    ./jellyfin.nix # Jellyfin
    ./servarr.nix # *Arr services
    ./gaming.nix # Game streaming (Steam + Sunshine)
    ./supernote.nix # Supernote private cloud
    ./miniflux.nix # RSS reader
    ./anki-sync-server.nix # Anki flashcard sync server
    ./ntfy.nix # Push notification service
    ./home-assistant.nix # Home automation platform
    ./frigate.nix # NVR: camera detection (LibreYOLO YOLOv9), clips + API
    ./pet-report.nix # Pet-activity journal: Frigate events + the vision model

    # New services
    ./bazarr.nix # Automatic subtitles for Sonarr/Radarr
    ./seerr.nix # Media request frontend (Jellyseerr successor)
    ./recyclarr.nix # TRaSH Guides quality profile sync for Sonarr/Radarr
    ./atuin.nix # Shell history sync server
    ./attic.nix # Nix binary cache server
    ./open-webui.nix # Multimodal chat UI for llama-swap
    ./morning-brief.nix # Daily LLM-summarized overnight brief → ntfy
    ./redlib.nix # Privacy-respecting Reddit frontend
    ./rss-bridge.nix # Atom feed scraped from Agere water-cut notices
    ./syncoid.nix # ZFS replication rpool → storage/backup (tier-2 backup)
    ./postgres-backup.nix # Daily pg_dumpall → /storage/data/postgres-backups
    ./trek.nix # Self-hosted collaborative travel planner
    ./wanderer.nix # Self-hosted trail catalogue (GPX tracks, lists)
    ./searxng.nix # Metasearch: web search for the local-model Claude wrappers
    ./owntracks.nix # Location history from the phone (recorder + map)
    ./tls.nix # Wildcard Let's Encrypt cert for the tailnet HTTPS names
    ./rabisco.nix # HTTPS front for the Supernote plugin's server
  ];
}
