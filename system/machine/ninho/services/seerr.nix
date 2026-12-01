# Media request frontend (Jellyseerr successor).
{ constants, ... }:
let
  inherit (constants) ports;
in
{
  services.seerr = {
    enable = true;
    port = ports.seerr;
    openFirewall = true;
  };
}
