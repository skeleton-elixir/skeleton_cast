[English](CHANGELOG.md) | [Português (Brasil)](CHANGELOG.pt-BR.md)

# Changelog

Todas as mudanças relevantes deste projeto são registradas neste arquivo.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/).

## [Não lançado]

### Adicionado

- Documentação (`@moduledoc`, `@doc`, `@spec` e comentários) dos módulos de
  e-mail, senha e URL de vídeo.
- Doctests dos exemplos da documentação.
- Skill do Claude em `skills/skeleton-cast-lib`.
- ExDoc como dependência de desenvolvimento (`mix docs`).
- Versões em português (Brasil) do README, do changelog e dos documentos da
  skill. O inglês é o idioma principal.

### Alterado

- README reescrito, com instalação pelo GitHub e exemplos de uso.
- `mix.lock` atualizado (Ecto 3.4.5 → 3.15.0), pois a versão antiga não compila
  no Elixir 1.20. Os requisitos de versão em `mix.exs` não mudaram.
