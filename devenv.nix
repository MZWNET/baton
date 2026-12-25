{pkgs, ...}: {
  languages.rust = {
    enable = true;
    channel = "nightly";
    components = [
      "rustc"
      "cargo"
      "clippy"
      "rustfmt"
      "rust-analyzer"
      "rust-src"
    ];
    cranelift.enable = pkgs.stdenv.hostPlatform.isLinux;
    mold.enable = pkgs.stdenv.hostPlatform.isLinux;
  };

  git-hooks.hooks = {
    alejandra = {
      enable = true;
      excludes = ["^Cargo\\.nix$"];
    };
    rustfmt.enable = true;
    clippy.enable = true;
  };

  packages = [
    pkgs.cargo-nextest
    pkgs.cargo-pretty
    pkgs.crate2nix
    pkgs.sccache
  ];

  files = let
    mcpServers.devenv = {
      command = "devenv";
      args = ["mcp"];
    };
  in {
    ".mcp.json".json = {inherit mcpServers;};
    ".agents/plugins/devenv/plugin.json".json.name = "devenv";
    ".agents/plugins/devenv/mcp_config.json".json = {inherit mcpServers;};
  };

  enterTest = ''
    rustc --version
    cargo --version
    cargo nextest --version
    sccache --version
    which cargo-pretty
    crate2nix --version
    alejandra --version
    rustfmt --version
    clippy-driver --version
    rust-analyzer --version
  '';
}
