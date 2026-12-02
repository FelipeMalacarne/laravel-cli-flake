# Laravel CLI for Nix

This flake packages the official standalone Laravel CLI, introduced alongside the Laravel Rust beta in December 2026. The same `laravel` command supports both Laravel Rust and Laravel PHP applications. [Launch announcement](https://laravel.com/blog/introducing-laravel-for-rust) · [Upstream CLI releases](https://github.com/laravel/cli-releases)

The flake supports Linux and macOS on x86-64 and ARM64. On Windows, use the Linux package through WSL. Intel Macs use nixpkgs 26.05, the last release series to support that architecture.

## Run the CLI

```sh
nix run github:FelipeMalacarne/laravel-cli-flake -- --version
nix shell github:FelipeMalacarne/laravel-cli-flake
```

With the required project toolchain available, choose the framework explicitly when creating an application. [Laravel Rust setup](https://laravel.com/rust/docs/installation) · [Laravel PHP setup](https://laravel.com/php/docs/installation)

```sh
laravel new rust-app --rust
laravel new php-app --php
```

## Use in a dev shell

Add this input to your flake.

```nix
inputs.laravel-cli.url = "github:FelipeMalacarne/laravel-cli-flake";
```

### Plain Nix flake

Use the same platform for the shell and the Laravel CLI package. Adjust the system list to match your project.

```nix
outputs =
  { nixpkgs, laravel-cli, ... }:
  let
    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
  in
  {
    devShells = nixpkgs.lib.genAttrs systems (system: {
      default = nixpkgs.legacyPackages.${system}.mkShell {
        packages = [ laravel-cli.packages.${system}.default ];
      };
    });
  };
```

### With flake-parts

Inside `perSystem`, `inputs'` selects the package for the shell's platform.

```nix
perSystem = { inputs', pkgs, ... }: {
  devShells.default = pkgs.mkShell {
    packages = [ inputs'.laravel-cli.packages.default ];
  };
};
```

Your project's `flake.lock` pins the CLI version. Run `nix flake update laravel-cli` in the consuming project to update it.

## Use as an overlay

Apply the overlay to make `pkgs.laravel-cli` available in your package set.

```nix
pkgs = import inputs.nixpkgs {
  inherit system;
  overlays = [ inputs.laravel-cli.overlays.default ];
};
```

## Automated updates

GitHub Actions checks the latest stable upstream release daily. It records the SHA-256 digest for each binary and runs `laravel --version` on all four platforms before pushing an update to `main`. You can also run the workflow manually from the Actions tab.

GitHub disables scheduled workflows in public repositories after 60 days of inactivity. You can re-enable the workflow from the Actions tab. [GitHub documentation](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule)
