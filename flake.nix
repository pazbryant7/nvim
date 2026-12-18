{
  description = "Full-stack dev environment (takes precedence over Mason tools)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
      in
      {
        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            # ── lua ──────────────────────────────
            stylua
            selene
            luaPackages.luacheck
            lua-language-server

            # ── node ────────────────
            nodejs-slim
            nodejs-slim.npm

            # ── json ────────────────
            oxfmt

            # ── language agnostic ────────────────
            typos
            just

            # ── compilers ────────────────
            gcc
            cargo
          ];

          shellHook = ''
            echo "⚡ Dev environment ready"
            echo "Lua: $(lua -v)"
            echo "NodeJS: $(node --version)"
          '';
        };

        formatter = pkgs.nixfmt-tree;
      }
    );
}
