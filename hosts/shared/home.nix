{
  pkgs,
  inputs,
  ...
}:

let
  # script to interactively select and activate a dev shell
  devshell = pkgs.writeShellScriptBin "shl" ''
    SEL=$(nix flake show --json ~/nix | jq '.devShells."x86_64-linux" | keys | .[]' -r | fzf)
    if [ -z "$SEL" ]; then
      exit
    fi;
    nix develop ~/nix#$SEL
  '';

  # https://github.com/nazdridoy/kokoro-tts
  # deps (kokoro-onnx etc.) aren't in nixpkgs, so run the PyPI release via uvx
  kokoro-tts = pkgs.writeShellScriptBin "kokoro-tts" ''
    export UV_PYTHON_DOWNLOADS=never
    export LD_LIBRARY_PATH=${
      pkgs.lib.makeLibraryPath [
        pkgs.stdenv.cc.cc.lib
        pkgs.portaudio
        pkgs.zlib
      ]
    }''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}

    # input file must stay the first arg, and the last --model/--voices wins
    models="$HOME/code/llm/tts"
    args=("$@")
    [[ " $* " == *" --model "* ]] || args+=(--model "$models/kokoro-v1.0.onnx")
    [[ " $* " == *" --voices "* ]] || args+=(--voices "$models/voices-v1.0.bin")

    exec ${pkgs.uv}/bin/uvx --python ${pkgs.python312}/bin/python3 kokoro-tts "''${args[@]}"
  '';

  llm-packages = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  #paseo = inputs.paseo.packages.${pkgs.stdenv.hostPlatform.system};

  # nix-alien to run non-NixOS binaries in a compatible FHS environment with
  # all needed shared dependencies
  #nix-alien-pkgs = import (
  #  builtins.fetchTarball "https://github.com/thiagokokada/nix-alien/tarball/master"
  #) { };
in
{
  imports = [
    ../../modules/vim
    ../../modules/bash
    ../../modules/tmux
    ../../modules/todo
    #../../modules/sway
    ../../modules/niri
    ../../modules/keepassxc
    ../../modules/git.nix
    ../../modules/fzf.nix
    ../../modules/rio.nix
    ../../modules/mpv.nix
    ../../modules/pass.nix
    ../../modules/broot.nix
    ../../modules/ghostty.nix
    ../../modules/herdr.nix
    #../../modules/wezterm.nix
    ../../modules/starship.nix
    #../../modules/vscodium.nix
    ../../modules/tridactyl.nix
    ../../modules/syncthing.nix
    ../../modules/halloy
  ];
  home.username = "saud";
  home.homeDirectory = "/home/saud";

  home.packages = with pkgs; [
    # nix utils
    nixd
    cachix
    steam-run
    appimage-run
    nixfmt
    #nix-alien-pkgs.nix-alien
    nix-index

    # dev
    xh
    jq
    wget
    curl
    foot
    delta
    emacs
    helix
    jless
    ugrep
    lazygit
    github-cli
    gnumake
    pandoc
    neovide
    moreutils
    difftastic
    shellcheck
    devshell
    lua-language-server
    stylua
    llm-packages.claude-code
    llm-packages.grok
    llm-packages.grok-bot
    llm-packages.opencode
    #paseo.paseo
    code-cursor
    zed-editor-fhs
    psmisc
    android-tools
    android-cli
    #mtkclient
    ast-grep
    ldtk
    kokoro-tts
    ghidra

    # langs
    janet
    clang
    mold
    luajit

    # terminal
    ueberzugpp
    #alacritty
    fbterm
    contour

    # filesystem
    fd
    bat
    nnn
    lsd
    zip
    tio
    yazi
    file
    unrar
    unzip
    p7zip
    zathura
    caligula
    bk

    # crypto
    pinentry-gnome3
    cryptsetup

    # containerization
    distrobox
    bubblewrap
    gnome-boxes

    # hardware
    macchina
    bottom
    htop
    btop
    mangohud
    #blueman
    bluetui
    impala
    usbutils
    smartmontools
    nvme-cli
    solaar
    inputs.owl.packages.${pkgs.stdenv.hostPlatform.system}.default

    # web
    ungoogled-chromium
    google-chrome
    yt-dlp
    gallery-dl
    streamlink
    qbittorrent
    freetube
    tor-browser
    signal-desktop

    # networkinag
    wireguard-tools
    openvpn
    mosh
    localsend
    tigervnc

    # multimedia
    jamesdsp
    nuclear
    musikcube
    #vcv-rack
    pwvucontrol
    sox
    coppwr
    imagemagick
    ffmpeg
    flac
    vlc
    feh
    gimp
    losslesscut-bin
    obs-studio
    blender
    inkscape
    easyeffects
    openutau
    carla
    lmms
    yoshimi
    yabridge
    yabridgectl
    rapidraw
    davinci-resolve

    # accounting
    ledger
    visidata
    libreoffice-stable

    # window manager
    notify-desktop
    wdisplays
    wf-recorder
    wl-clipboard
    wev
    tofi
    dunst
    grim
    slurp
    #kanshi
    brightnessctl
    quickshell

    # wine utils
    dwarfs
    # disabled due to https://github.com/NixOS/nixpkgs/issues/513245
    #bottles
    protonup-qt
    fuse-overlayfs
    gst_all_1.gst-libav
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-ugly
    wine-staging
    winetricks
    protontricks
    gamescope

    # games
    lutris
    umu-launcher
    #heroic
    dolphin-emu
    pcsx2
    rpcs3
    mame
    mame-tools
    cemu
    ppsspp
    godot
    unciv
    nethack
    ruffle
    unnethack
    moonlight-qt
    parsec-bin

    # llm
    llama-cpp
    stable-diffusion-cpp

    # Non-free
    anydesk
    #telegram-desktop
  ];

  programs.ripgrep = {
    enable = true;
    arguments = [
      "--smart-case"
      #"--hidden"
      "--glob"
      "!.git"
    ];
  };

  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    nix-direnv.enable = true;
  };

}

# vim: fdm=marker:fdl=0:et:sw=2
