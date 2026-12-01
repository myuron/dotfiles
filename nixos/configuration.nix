{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
  ];

  boot.loader.systemd-boot.enable = true;
  # /boot (ESP) が 300M しかなく、linux-t2 の initrd は 1 つ約 44M あるため世代数を絞る
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.efi.efiSysMountPoint = "/boot";

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  # enp230s0f1u1 は Apple T2 Controller の内部 USB イーサネットで外部には繋がらない。
  # NetworkManager が DHCP を永久に再試行し NetworkManager-wait-online が毎回タイムアウトするため管理対象から外す。
  networking.networkmanager.unmanaged = [ "interface-name:enp230s0f1u1" ];

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    # noctalia のデバイス一覧でバッテリー残量を表示するのに必要
    settings.General.Experimental = true;
  };

  time.timeZone = "Asia/Tokyo";

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  # services.pipewire = {
  #   enable = true;
  #   pulse.enable = true;
  # };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  users.users.myuron = {
    isNormalUser = true;
    extraGroups = [
      "wheel" # Enable ‘sudo’ for the user.
      "hermes"
      "docker"
    ];
    packages = with pkgs; [
      tree
    ];
    shell = pkgs.fish;
  };

  programs = {
    fish.enable = true;
    nix-ld.enable = true;
  };

  programs.niri.enable = true;
  programs.localsend = {
    enable = true;
    openFirewall = true;
  };
  programs.nano.enable = false;
  environment.systemPackages = with pkgs; [
    waybar
    fuzzel
    alacritty
    firefox
    swaylock
    swayidle
    brightnessctl
    xwayland-satellite
    git
    neovim
  ];

  services.displayManager.regreet = {
    enable = true;
    settings = {
      background = {
        path = "./wallpapers/wallpaper-000.jpg";
        fit = "Cover";
      };
      GTK.application_prefer_dark_theme = true;
    };
  };

  services.udisks2.enable = true;

  services.hermes-agent = {
    enable = true;
    addToSystemPackages = true;
  };

  # programs.firefox.enable = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  # environment.systemPackages = with pkgs; [
  #   vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #   wget
  # ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?

  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    };
  };

  fonts = {
    packages = with pkgs; [
      nerd-fonts.noto
      nerd-fonts.jetbrains-mono
      hackgen-nf-font
    ];
  };

  hardware.firmware = [
    (pkgs.stdenvNoCC.mkDerivation (final: {
      name = "brcm-firmware";
      src = ./firmware/brcm;
      installPhase = ''
        mkdir -p $out/lib/firmware/brcm
        cp ${final.src}/* "$out/lib/firmware/brcm"
      '';
    }))
  ];

  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;
    fcitx5 = {
      addons = with pkgs; [
        fcitx5-skk
        fcitx5-gtk
        qt6Packages.fcitx5-skk-qt
      ];
      settings = {
        globalOptions = {
          Behavior = {
            # 起動時から DefaultIM (skk) を有効にする。fcitx5 は各グループに
            # keyboard-us を自動で追加するため、既定では keyboard-us 側から
            # 始まってしまい Ctrl+Space を通さないと skk に入れない。
            # skk 側は InitialInputMode=Latin なので、常時有効でも入力は ASCII のまま。
            # 以降は SKK 本来の Ctrl+J (かな) / l (英数) だけで完結する。
            "ActiveByDefault" = "True";
            # IM の状態は共有しない (かな/英数モードはアプリごと)。
            # fcitx5-skk 5.1.11 は "All"/"Program" だと新しい InputContext を作るたびに
            # SkkState::copyTo -> notify::input-mode -> Instance::inputMethod で SEGV する
            # (2026-10-19 確認、上流未修正)。ActiveByDefault=True なので各アプリとも
            # skk で始まり、keyboard-us に取り残されることはない。
            "ShareInputState" = "No";
          };
        };
        inputMethod = {
          "Groups/0" = {
            "Name" = "Default";
            "Default Layout" = "us";
            "DefaultIM" = "skk";
          };
          "Groups/0/Items/0"."Name" = "skk";
          "GroupOrder"."0" = "Default";
        };
        addons = {
          skk.globalSection."InitialInputMode" = "Latin";
        };
      };
    };
  };

  virtualisation.docker.enable = true;
}
