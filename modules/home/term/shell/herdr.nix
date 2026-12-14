{ ... }:
{
  flake-file.inputs.llm-agents.url = "github:numtide/llm-agents.nix";

  flake.modules.homeManager.herdr =
    { pkgs, inputs, ... }:
    {
      programs.herdr = {
        enable = true;
        settings = { };
      };

      home.packages = with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
        herdr-app
        herdr-core
      ];
    };
}
