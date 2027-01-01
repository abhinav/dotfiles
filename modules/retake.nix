{ moduleWithSystem, ... }:
{
  homeManager = moduleWithSystem (
    { self', ... }:
    { pkgs, ... }:
    let
      inherit (self'.packages) retake;
    in
    {
      home.packages = [ retake ];

      agents.skills.retake = pkgs.runCommand "retake-skill" { } ''
        mkdir -p "$out"
        ${retake}/bin/retake skill --retake-bin ${retake}/bin/retake > "$out/SKILL.md"
      '';
    }
  );
}
