# Laravel CLI para Nix

Flake para os [binários oficiais da Laravel CLI](https://github.com/laravel/cli-releases), com suporte a Linux e macOS em x86-64 e ARM64.

No Windows, use a versão Linux pelo WSL. Para Macs Intel, o flake fixa o nixpkgs 26.05, a última série com suporte a essa arquitetura.

## Uso

```sh
nix run github:FelipeMalacarne/laravel-cli-flake -- --version
nix shell github:FelipeMalacarne/laravel-cli-flake
```

Para usar em outro flake, adicione o input:

```nix
inputs.laravel-cli.url = "github:FelipeMalacarne/laravel-cli-flake";
```

Em um dev shell com flake-parts, `inputs'` já seleciona o pacote da plataforma.

```nix
perSystem = { inputs', pkgs, ... }: {
  devShells.default = pkgs.mkShell {
    packages = [ inputs'.laravel-cli.packages.default ];
  };
};
```

O overlay `inputs.laravel-cli.overlays.default` adiciona `pkgs.laravel-cli` ao conjunto de pacotes de configurações que já aplicam overlays, como NixOS e Home Manager.

O `flake.lock` fixa a versão usada pelo projeto. Para avançar essa versão, rode `nix flake update laravel-cli` no projeto que consome o pacote.

## Atualizações

O GitHub Actions consulta diariamente o último release estável, registra os SHA-256 de cada binário e executa `laravel --version` nas quatro plataformas antes de enviar a versão nova para `main`. A mesma verificação pode ser iniciada manualmente na aba Actions.

Em repositórios públicos, o GitHub desativa os workflows agendados após 60 dias sem atividade no repositório. Você pode reativar o workflow na aba Actions. [Documentação do GitHub](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule)
