{
  homeManager =
    { config, lib, ... }:
    let
      skillsDir = ../../agents/skills;
      directories = lib.filterAttrs (_: type: type == "directory") (builtins.readDir skillsDir);
    in
    {
      options.agents.skills = lib.mkOption {
        type = lib.types.attrsOf lib.types.path;
        default = { };
        description = "Skill directories to link under ~/.agents/skills, keyed by discovery name.";
      };

      config = {
        agents.skills = lib.mapAttrs (name: _: skillsDir + "/${name}") directories;

        home.file = lib.mapAttrs' (
          name: source: lib.nameValuePair ".agents/skills/${name}" { inherit source; }
        ) config.agents.skills;
      };
    };
}
