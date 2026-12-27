---
name: skeleton-cast-lib
description: Instala, configura e usa a biblioteca Elixir skeleton_cast (casts e validações de e-mail, senha e URL de vídeo em Ecto.Changeset). Use quando o usuário pedir para adicionar ou configurar o skeleton_cast, usar cast_email, cast_password ou cast_video_url, validar e-mail, senha ou link do YouTube/Vimeo em um changeset, testar esses campos, ou depurar erros como "has invalid format", Ecto.CastError ou Protocol.UndefinedError vindos dessas funções. Acione também com "/skeleton-cast-lib".
---

# skeleton_cast

Biblioteca com três funções que fazem cast e validação de um campo em um
`Ecto.Changeset`:

| Import | Função |
| --- | --- |
| `Skeleton.Cast.Email` | `cast_email(changeset, field, opts \\ [])` |
| `Skeleton.Cast.Password` | `cast_password(changeset, field, opts \\ [])` |
| `Skeleton.Cast.VideoUrl` | `cast_video_url(changeset, field, opts \\ [])` |

Referências:

- [references/api.md](references/api.md): cada opção, com exemplos e resultados.
- [references/testes-e-problemas.md](references/testes-e-problemas.md): como
  testar, erros comuns e limitações.

## Instalação

1. O pacote não está no Hex. Em `mix.exs`, use o GitHub:

   ```elixir
   defp deps do
     [
       {:ecto, "~> 3.0"},
       {:skeleton_cast, github: "skeleton-elixir/skeleton_cast"}
     ]
   end
   ```

   Projetos com `ecto_sql` já trazem o Ecto. Para builds reproduzíveis, mantenha
   o `mix.lock` versionado ou fixe um commit com `ref: "<sha>"`.

2. Baixe e compile:

   ```sh
   mix deps.get
   mix compile
   ```

Requisitos declarados: Elixir `~> 1.10` e Ecto `~> 3.0`. Em Elixir recente, use
também um Ecto recente (o Ecto 3.4.5 não compila no Elixir 1.20).

## Configuração

Não há configuração: nada em `config/`, nenhum processo para supervisionar e
nenhuma migration. Basta importar o módulo no schema que vai usar.

## Uso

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
    field :password, :string, virtual: true, redact: true
    field :video_url, :string
  end

  def changeset(usuario, params) do
    usuario
    |> cast(params, [:nome])
    |> validate_required([:nome])
    |> cast_email(:email, required: true)
    |> cast_password(:password, required: is_nil(usuario.id))
    |> cast_video_url(:video_url, sources: [:youtube, :vimeo])
  end
end
```

Regras que valem para as três funções:

1. **Chame `Ecto.Changeset.cast/4` antes.** O valor é lido de
   `changeset.params`; sem isso ocorre `Ecto.CastError`. A lista do `cast/4`
   pode ser vazia: `cast(usuario, params, [])`.
2. **Não repita o campo na lista do `cast/4`.** A própria função faz o cast.
3. **`required: true`** é a forma de exigir o campo. O padrão é opcional.
4. **Unicidade, hash e confirmação** ficam por conta da aplicação:

   ```elixir
   usuario
   |> changeset(params)
   |> unique_constraint(:email)
   |> validate_confirmation(:password, required: true)
   ```

   `unique_constraint/3` exige um índice único no banco. O hash da senha deve
   ser gerado pela aplicação, somente quando `changeset.valid?`.

## Segurança

Essas funções validam **formato**. Elas não são verificações de segurança: não
confirmam que um e-mail existe, não medem se uma senha é forte contra ataques e
não garantem que uma URL seja segura. Valide o que for sensível na aplicação.

## Ao aplicar esta skill

1. Confira se a dependência já está no `mix.exs`.
2. Identifique o schema e os campos, e importe só os módulos necessários.
3. Remova esses campos da lista do `cast/4`.
4. Para URLs do YouTube, avise o usuário sobre a conversão para minúsculas
   (ver limitações) antes de adotar `cast_video_url/3`.
5. Escreva testes e rode `mix test`.
