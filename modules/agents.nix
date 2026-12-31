{
  homeManager =
    { config, lib, ... }:
    {
      imports = [ ../agents ];

      options.agents.skills = lib.mkOption {
        type = lib.types.attrsOf lib.types.path;
        default = { };
        description = "Skill directories to link under ~/.agents/skills, keyed by discovery name.";
      };

      config.home.file = lib.mapAttrs' (
        name: source: lib.nameValuePair ".agents/skills/${name}" { inherit source; }
      ) config.agents.skills;
    };
}
