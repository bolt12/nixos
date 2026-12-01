{ inputs, ... }:
{
  # Global overlays applied to all systems.
  # Machine-specific package overrides live in
  # system/machine/<name>/package-overrides.nix.
  nixpkgs.overlays = [
    (import ./unstable-overlay.nix { inherit inputs; })
    inputs.niri.overlays.niri
    (_final: prev: {
      # moonlight-qt 6.2.0's embedded QML bytecode cache was compiled for a
      # different V4 format version than Qt 6.11's runtime expects. The fallback
      # interpreter cannot resolve Session signal objects, crashing StreamSegue
      # on stream launch. Disabling the cache forces clean source interpretation.
      moonlight-qt = prev.moonlight-qt.overrideAttrs (old: {
        qtWrapperArgs = (old.qtWrapperArgs or [ ]) ++ [
          "--set"
          "QML_DISABLE_DISK_CACHE"
          "1"
        ];
      });
    })
  ];
}
