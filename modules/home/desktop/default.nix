{
  config,
  ...
}:
{
  flake-file.inputs.nixpkgs-vesktop = {
    url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  flake.modules.homeManager.desktop =
    {
      pkgs,
      inputs,
      ...
    }:
    {
      programs.obs-studio = {
        enable = true;
      };
      programs.zathura = {
        enable = true;
        options = {
          selection-clipboard = "clipboard";
        };
        mappings = {
          "d" = "scroll half-down";
          "u" = "scroll half-up";
        };
      };

      imports = [ config.flake.modules.homeManager.obsidian ];
      home.packages = with pkgs; [
        keepassxc
        krita
        # (discord.override {
        #   withOpenASAR = true;
        #   # withVencord = true;
        # })
        inputs.nixpkgs-vesktop.legacyPackages.${pkgs.stdenv.hostPlatform.system}.vesktop
        onlyoffice-desktopeditors
        corefonts
      ];
    };
}
