[English](README.md) | [Português (Brasil)](README.pt-BR.md)

# SkeletonCast

Funções de cast e validação para `Ecto.Changeset`, usadas nos projetos
Skeleton: e-mail, senha e URL de vídeo.

| Módulo | Função | O que faz |
| --- | --- | --- |
| `Skeleton.Cast.Email` | `cast_email/3` | Normaliza (minúsculas e sem espaços nas pontas) e valida o formato |
| `Skeleton.Cast.Password` | `cast_password/3` | Valida os requisitos de complexidade |
| `Skeleton.Cast.VideoUrl` | `cast_video_url/3` | Normaliza e valida URLs do YouTube e do Vimeo |

## Instalação

O pacote não está publicado no Hex. Adicione a dependência pelo GitHub no seu
`mix.exs`:

```elixir
def deps do
  [
    {:skeleton_cast, github: "skeleton-elixir/skeleton_cast"}
  ]
end
```

Requer Elixir `~> 1.10` e Ecto `~> 3.0` (versões recentes do Ecto exigem um
Elixir mais novo).

## Uso

Todas as funções recebem o changeset, o nome do campo e uma lista de opções. O
changeset precisa ter passado por `Ecto.Changeset.cast/4` antes, pois o valor é
lido de `changeset.params`. Não é preciso incluir o campo na lista desse cast.

```elixir
defmodule MinhaApp.Usuario do
  use Ecto.Schema

  import Ecto.Changeset
  import Skeleton.Cast.Email
  import Skeleton.Cast.Password
  import Skeleton.Cast.VideoUrl

  schema "usuarios" do
    field :nome, :string
    field :email, :string
    field :password, :string
    field :video_url, :string
  end

  def changeset(usuario, params) do
    usuario
    |> cast(params, [:nome])
    |> cast_email(:email, required: true)
    |> cast_password(:password, required: true)
    |> cast_video_url(:video_url, sources: [:youtube, :vimeo])
  end
end
```

### E-mail

```elixir
cast_email(changeset, :email, required: true)
```

`"  Pessoa@Exemplo.COM "` é salvo como `"pessoa@exemplo.com"`.

### Senha

Sem opções de requisito, exige pelo menos 8 caracteres, com minúscula,
maiúscula, número e um de `@ $ ! % * ? & , -`.

```elixir
# Regra padrão
cast_password(changeset, :password)

# Apenas os requisitos informados (a regra padrão deixa de valer)
cast_password(changeset, :password, number: true, size: 10)

# Expressão regular própria
cast_password(changeset, :password, regexp: ~r/^\d{6}$/)
```

Opções: `:required`, `:uppercase`, `:downcase`, `:number`, `:character`,
`:size` e `:regexp`. O módulo não gera hash da senha.

### URL de vídeo

```elixir
cast_video_url(changeset, :video_url, sources: [:youtube])
```

A opção `:sources` é obrigatória e aceita `:youtube` e `:vimeo`. A URL precisa
do protocolo no caso do YouTube (`https://youtu.be/...`).

> **Atenção:** o valor é convertido inteiro para minúsculas, o que pode quebrar
> links do YouTube. A validação é apenas de formato e não substitui uma
> verificação de segurança da URL.

## Skill para o Claude

A skill `skeleton-cast-lib` ensina o Claude a instalar, configurar e usar a
biblioteca. Depois de `mix deps.get`, rode na raiz do seu projeto:

```sh
mkdir -p .claude/skills

# Link simbólico: acompanha as atualizações da dependência
ln -s ../../deps/skeleton_cast/skills/skeleton-cast-lib .claude/skills/skeleton-cast-lib

# Ou cópia, se preferir versionar os arquivos no seu projeto
cp -R deps/skeleton_cast/skills/skeleton-cast-lib .claude/skills/
```

## Desenvolvimento

O `mix.lock` atual requer um Elixir recente para desenvolver a biblioteca.

```sh
mix deps.get
mix test
mix docs
```
