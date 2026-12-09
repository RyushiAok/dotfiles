{ outputs, pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # aws
    aws-vault
    awscli2
    ssm-session-manager-plugin

    # gcp
    google-cloud-sdk

    # shell
    direnv
    mise
    starship
    zsh-autosuggestions
    zsh-syntax-highlighting

    # cli
    aria2
    fd
    fzf
    herdr
    jq
    ripgrep
    tree
    yazi
    zellij

    # git
    act
    delta
    gh
    ghq
    git
    git-lfs
    lazygit
    lefthook

    # terraform / infra
    outputs.packages.${pkgs.stdenv.hostPlatform.system}.atlas-standard
    tenv
    terraform-ls
    tflint

    # editors / language tools
    helix
    neovim
    tinymist

    # docs
    marp-cli
    mint

    # database
    mysql84
    redis

    # secrets
    sops

    # runtime
    dotnet-sdk_10
    elan
    pkg-config

    # nix
    nh
    nixd
    nixfmt

    # network
    # tailscale
  ];
}
