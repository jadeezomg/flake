# AMD GPU trait (dotfiles.hardware.gpu = "amd").
{
  config,
  lib,
  ...
}:
{
  config = lib.mkIf (config.dotfiles.hardware.gpu == "amd") {
    services = {
      xserver.videoDrivers = [ "amdgpu" ];
      lact.enable = true;
    };
  };
}
