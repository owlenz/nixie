{
  flake.modules.nixos.fonts =
    { pkgs, ... }:
    {
      fonts.packages = with pkgs; [
        nerd-fonts.blex-mono
        nerd-fonts.departure-mono
        nerd-fonts.space-mono
        noto-fonts
        noto-fonts-cjk-sans
      ];
    };
}
