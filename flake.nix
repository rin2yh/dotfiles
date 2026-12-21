{
  description = "Home Manager configuration";

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      nix-homebrew,
      homebrew-core,
      homebrew-cask,
      ...
    }:
    let
      machine = import ./machine.nix;
    in
    {
      darwinConfigurations."default" = nix-darwin.lib.darwinSystem {
        specialArgs = {
          inherit
            self
            nix-homebrew
            homebrew-core
            homebrew-cask
            ;
          inherit (machine) username dotfilesDir;
        };
        modules = [
          ./darwin/configuration.nix
          home-manager.darwinModules.home-manager
          { networking.hostName = "default"; }
          nix-homebrew.darwinModules.nix-homebrew
        ];
      };

      apps."aarch64-darwin" =
        let
          pkgs = nixpkgs.legacyPackages."aarch64-darwin";
        in
        {
          switch = {
            type = "app";
            program = "${pkgs.writeShellScript "switch" ''
              set -euo pipefail
              sudo ${nix-darwin.packages.aarch64-darwin.darwin-rebuild}/bin/darwin-rebuild \
                switch --flake .#default
              echo ""
              echo "==> Run 'exec zsh -l' to reload the shell with the new configuration."
            ''}";
          };

          # mise は nixpkgs の更新を待たずに上げられるよう、公式インストーラで入れる。
          # nixpkgs 版は native-tls でビルドされ、TLS 1.3 のみのサーバに接続できない時期があった。
          mise = {
            type = "app";
            program = "${pkgs.writeShellScript "install-mise" ''
              set -euo pipefail
              mise_bin="''${MISE_INSTALL_PATH:-$HOME/.local/bin/mise}"
              if [ -x "$mise_bin" ]; then
                echo "==> mise is already installed: $("$mise_bin" --version)"
              else
                echo "==> Installing mise to $mise_bin..."
                ${pkgs.curl}/bin/curl -fsSL https://mise.run | MISE_INSTALL_PATH="$mise_bin" /bin/sh
              fi

              # zsh の補完関数を .zshrc の fpath に置く。中身が変わったときだけ差し替え、
              # 新しい補完関数を拾えるよう compinit のダンプを消す。
              comp_dir="''${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions"
              comp_file="$comp_dir/_mise"
              mkdir -p "$comp_dir"
              tmp=$(mktemp "$comp_dir/_mise.XXXXXX")
              trap 'rm -f "$tmp"' EXIT
              "$mise_bin" completion zsh >"$tmp"
              if cmp -s "$tmp" "$comp_file"; then
                echo "==> mise zsh completion is up to date: $comp_file"
              else
                mv -f "$tmp" "$comp_file"
                rm -f "''${ZDOTDIR:-$HOME}/.zcompdump"
                echo "==> Installed mise zsh completion to $comp_file"
              fi
            ''}";
          };

          # mise app に依存する。mise を入れてから、mise が管理するツールを入れる。
          tools = {
            type = "app";
            program = "${pkgs.writeShellScript "tools" ''
              set -euo pipefail
              ${self.apps.aarch64-darwin.mise.program}
              exec "''${MISE_INSTALL_PATH:-$HOME/.local/bin/mise}" install
            ''}";
          };

          clean = {
            type = "app";
            program = "${pkgs.writeShellScript "nh-clean" ''
              exec ${pkgs.nh}/bin/nh clean all --keep-since 30d --keep-one
            ''}";
          };
        };
    };
}
