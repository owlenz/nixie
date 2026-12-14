{ config, ... }:
{
  flake.modules.homeManager.media =
    { inputs, pkgs, ... }:
    {
      imports = [
        # config.flake.modules.homeManager.kopuz
      ];
      home.packages = with pkgs; [
        cider-2
        pavucontrol
        open-scq30
        spotify
        ffmpeg
        qbittorrent
        nicotine-plus
        picard
        lrcget
        vlc
      ];
      programs.mpv.enable = true;
    };
}
