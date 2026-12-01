# TRaSH Guides quality profile sync for Sonarr and Radarr.
#
# Two profiles per app: 1080p (default) and 4K (assign to select content).
# Each custom_format_groups entry pulls in a group with its default CFs.
# To exclude a CF or select an optional one, add its trash_id under
# `exclude` or `select` for that group. Full lists at:
#   https://trash-guides.info/Sonarr/sonarr-setup-quality-profiles/
#   https://trash-guides.info/Radarr/radarr-setup-quality-profiles/
{
  pkgs,
  constants,
  ...
}:
let
  inherit (constants) ports;
  yaml = pkgs.formats.yaml { };

  sonarrUrl = "http://localhost:${toString ports.sonarr}";
  sonarrKey = "482ae55fc7f94b2386c5b8c883d817c5";
  radarrUrl = "http://localhost:${toString ports.radarr}";
  radarrKey = "150535e0e27d457f91b8f5c9082c0e78";

  configFile = yaml.generate "recyclarr.yml" {
    sonarr.sonarr = {
      base_url = sonarrUrl;
      api_key = sonarrKey;
      quality_definition.type = "series";
      quality_profiles = [
        {
          trash_id = "72dae194fc92bf828f32cde7744e51a1"; # WEB-1080p
          reset_unmatched_scores.enabled = true;
        }
        {
          trash_id = "d1498e7d189fbe6c7110ceaabb7473e6"; # WEB-2160p
          reset_unmatched_scores.enabled = true;
        }
      ];
      custom_format_groups.add = [
        { trash_id = "158188097a58d7687dee647e04af0da3"; } # Golden Rule HD
        { trash_id = "e3f37512790f00d0e89e54fe5e790d1c"; } # Golden Rule UHD
        { trash_id = "74aff4168620ed49dcc67e92b2c2a5b4"; } # Language Profiles
        { trash_id = "85fae4a2294965b75710ef2989c850eb"; } # Streaming Services HD/UHD boost
        { trash_id = "59c3af66780d08332fdc64e68297098f"; } # Unwanted Formats
      ];
    };
    radarr.radarr = {
      base_url = radarrUrl;
      api_key = radarrKey;
      quality_definition.type = "movie";
      quality_profiles = [
        {
          trash_id = "d1d67249d3890e49bc12e275d989a7e9"; # HD Bluray + WEB
          reset_unmatched_scores.enabled = true;
        }
        {
          trash_id = "64fb5f9858489bdac2af690e27c8f42f"; # UHD Bluray + WEB
          reset_unmatched_scores.enabled = true;
        }
      ];
      custom_format_groups.add = [
        { trash_id = "f8bf8eab4617f12dfdbd16303d8da245"; } # Golden Rule HD
        { trash_id = "ff204bbcecdd487d1cefcefdbf0c278d"; } # Golden Rule UHD
        { trash_id = "a3ac6af01d78e4f21fcb75f601ac96df"; } # Unwanted Formats
      ];
    };
  };
in
{
  systemd.services.recyclarr = {
    description = "Recyclarr TRaSH Guides sync";
    after = [
      "network-online.target"
      "sonarr.service"
      "radarr.service"
    ];
    wants = [ "network-online.target" ];
    environment.RECYCLARR_CONFIG_DIR = "%S/recyclarr";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.recyclarr}/bin/recyclarr sync --config ${configFile}";
      DynamicUser = true;
      StateDirectory = "recyclarr";
    };
  };

  systemd.timers.recyclarr = {
    description = "Daily Recyclarr sync";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "04:00";
      Persistent = true;
      RandomizedDelaySec = "30m";
    };
  };
}
