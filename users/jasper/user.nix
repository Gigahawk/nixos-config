{
  config,
  pkgs,
  lib,
  inputs,
  desktop,
  ...
}:
{
  imports = [
    (import inputs.home-manager.nixosModules.home-manager)
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;

  users.users.jasper = {
    uid = 1000;
    isNormalUser = true;
    hashedPasswordFile = config.age.secrets.jasper.path;
    extraGroups = [
      "wheel" # Enable ‘sudo’ for the user.
      "docker"
      "input"
      "video" # Allow vcgencmd to work on rpi
      "networkmanager"
      "dialout"
      "tty"
      config.programs.ydotool.group
    ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      # JASPER-PC Ubuntu WSL
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIjA/h30yvAJQkkfMBncAKo2aY1dzb+2m/eWw3MLfV76 jasper"
      # veda
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFuW7/do+fI6PCEQdb+Ui0zBPlZvo/YKf5Nl6uujoPl2 jasper"
      # virtualbox
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILBoOvyE+sGI2jS1owqCXlHpqZcVOSrJwe6QPH5pnTpq jasper"
      # arios
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBSsOe84SBbBKRQwWuU1rl3SUeHArkWymY4PMqtaPPI3 jasper"
      # ptolemy
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBJbLOr4BdW+2IilSgP3M8RVvZ3TErl0TmY42Bcffsb9 jasper"
      # xperia
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOtVdsIbja/TY0AaFwTrDIB11ZF4DFMcjN+VtKRqKfBo jasper"
    ];
  };

  fonts.packages = [
  ]
  ++ (
    if desktop then
      with pkgs;
      [
        roboto
        nerd-fonts.symbols-only
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
      ]
    else
      [ ]
  );

  nixpkgs.config.permittedInsecurePackages = [
  ]
  ++ (
    if desktop then
      [
      ]
    else
      [ ]
  );

  services.ratbagd.enable = desktop;

  services.displayManager.ly = {
    enable = lib.mkDefault desktop;
    settings = {
      animation = "matrix";
      bigclock = "en";
      clock = "%c";
    };
  };

  # Fallback for when wayland breaks/virtualbox
  services.xserver.enable = lib.mkDefault desktop;
  services.xserver.windowManager.icewm.enable = lib.mkDefault desktop;

  programs.kdeconnect.enable = desktop;

  programs.hyprland = {
    enable = lib.mkDefault desktop;
    xwayland.enable = true;
  };

  programs.noctalia = {
    enable = lib.mkDefault desktop;
    systemd.enable = lib.mkDefault desktop;
    recommendedServices.enable = lib.mkDefault desktop;
  };

  programs.umbriel = {
    enable = lib.mkDefault desktop;
  };

  programs.obs-studio = {
    enable = lib.mkDefault desktop;
    enableVirtualCamera = true;
    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-backgroundremoval
      obs-pipewire-audio-capture
      obs-vaapi
      obs-gstreamer
      obs-vkcapture
    ];
  };

  home-manager.extraSpecialArgs = {
    inherit desktop;
    inherit inputs;
  };

  home-manager.users.jasper = ./home.nix;
}
