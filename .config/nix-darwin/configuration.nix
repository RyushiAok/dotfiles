{ pkgs, user, ... }:
let
  gitIgnore = pkgs.writeText "git-ignore" ''
    **/.claude/settings.local.json
    **/.envrc
    **/.direnv/
    **/.tmp/
    **/.serena/
    **/.DS_STORE
  '';

  dotfilesDir = "/Users/${user}/repo/ryushiaok/dotfiles";
in
{
  imports = [
    ./packages.nix
    ./shell.nix
    ./homebrew.nix
  ];

  system.stateVersion = 5;

  nixpkgs.config.allowUnfree = true;

  nix = {
    enable = true;
    optimise.automatic = true;
    settings = {
      experimental-features = "nix-command flakes";
      max-jobs = 8;
    };
  };

  system = {
    startup.chime = false;
    defaults = {
      NSGlobalDomain.AppleShowAllExtensions = true;
      finder = {
        AppleShowAllFiles = true;
        AppleShowAllExtensions = true;
      };
      dock = {
        autohide = true;
        show-recents = false;
        orientation = "bottom";
      };
    };
  };

  fonts = {
    packages = with pkgs; [
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
    ];
  };

  system.activationScripts.postActivation.text = ''
    mkdir -p /Users/${user}/.config/git
    install -m 644 ${gitIgnore} /Users/${user}/.config/git/ignore
    chown ${user}:staff /Users/${user}/.config/git/ignore

    if [ -d /Users/${user}/.config/direnv ] && [ ! -L /Users/${user}/.config/direnv ]; then
      rm -rf /Users/${user}/.config/direnv
    fi
    ln -sfn ${dotfilesDir}/.config/direnv /Users/${user}/.config/direnv
    if [ -L /Users/${user}/.config/secrets ]; then
      rm /Users/${user}/.config/secrets
    fi
    ln -sfn ${dotfilesDir}/.config/.env.op /Users/${user}/.config/.env.op
    ln -sfn ${dotfilesDir}/.config/.env /Users/${user}/.config/.env

    mkdir -p /Users/${user}/.config/herdr
    chown ${user}:staff /Users/${user}/.config/herdr
    ln -sfn ${dotfilesDir}/.config/herdr/config.toml /Users/${user}/.config/herdr/config.toml

    cursorUserDir="/Users/${user}/Library/Application Support/Cursor/User"
    mkdir -p "$cursorUserDir"
    chown ${user}:staff "$cursorUserDir/.." "$cursorUserDir"
    ln -sfn ${dotfilesDir}/.config/cursor/darwin/settings.json "$cursorUserDir/settings.json"
    ln -sfn ${dotfilesDir}/.config/cursor/darwin/keybindings.json "$cursorUserDir/keybindings.json"
  '';
}
