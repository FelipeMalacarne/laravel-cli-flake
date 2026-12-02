# Laravel CLI para Nix

Flake para os [binários oficiais da Laravel CLI](https://github.com/laravel/cli-releases), com suporte a Linux e macOS em x86-64 e ARM64.

No Windows, use a versão Linux pelo WSL. Para Macs Intel, o flake fixa o nixpkgs 26.05, a última série com suporte a essa arquitetura.

## Executar a CLI

```sh
nix run github:FelipeMalacarne/laravel-cli-flake -- --version
nix shell github:FelipeMalacarne/laravel-cli-flake
```

## Usar em um dev shell

Adicione o input ao seu flake.

```nix
inputs.laravel-cli.url = "github:FelipeMalacarne/laravel-cli-flake";
```

### Flake Nix

Use a mesma plataforma para o shell e o pacote da Laravel CLI. Ajuste a lista de plataformas de acordo com o seu projeto.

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

### Flake com flake-parts

Em `perSystem`, `inputs'` seleciona o pacote para a plataforma do shell.

```nix
perSystem = { inputs', pkgs, ... }: {
  devShells.default = pkgs.mkShell {
    packages = [ inputs'.laravel-cli.packages.default ];
  };
};
```

O `flake.lock` fixa a versão usada pelo projeto. Para avançar essa versão, rode `nix flake update laravel-cli` no projeto que consome o pacote.

## Usar como overlay

Aplique o overlay se quiser usar `pkgs.laravel-cli` no seu conjunto de pacotes.

```nix
pkgs = import inputs.nixpkgs {
  inherit system;
  overlays = [ inputs.laravel-cli.overlays.default ];
};
```

## Atualizações

O GitHub Actions consulta diariamente o último release estável, registra os SHA-256 de cada binário e executa `laravel --version` nas quatro plataformas antes de enviar a versão nova para `main`. A mesma verificação pode ser iniciada manualmente na aba Actions.

Em repositórios públicos, o GitHub desativa os workflows agendados após 60 dias sem atividade no repositório. Você pode reativar o workflow na aba Actions. [Documentação do GitHub](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule)
