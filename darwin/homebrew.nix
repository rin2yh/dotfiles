{
  nix-homebrew,
  homebrew-core,
  homebrew-cask,
  username,
  ...
}:
{
  nix-homebrew = {
    enable = true;
    # ~/.zprofile already runs `brew shellenv` for login shells
    enableZshIntegration = false;
    user = username;
    autoMigrate = true;
    mutableTaps = true;
    taps = {
      "homebrew/homebrew-core" = homebrew-core;
      "homebrew/homebrew-cask" = homebrew-cask;
    };
  };

  homebrew = {
    enable = true;
    onActivation = {
      upgrade = true;
      autoUpdate = false;
      cleanup = "none";
    };
    global.autoUpdate = false;
    casks = [
      "claude"
      "discord"
      "fuwari"
      "ghostty"
      "notion"
      "orbstack"
      "raycast"
      "rex-app"
      "slack"
    ];
  };
}
