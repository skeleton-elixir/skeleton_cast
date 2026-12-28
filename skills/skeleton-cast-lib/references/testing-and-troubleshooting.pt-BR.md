[English](testing-and-troubleshooting.md) | [Português (Brasil)](testing-and-troubleshooting.pt-BR.md)

# Testes, erros comuns e limitações

## Testes

Os changesets não precisam de banco. Exemplo para o schema do `SKILL.pt-BR.md`:

```elixir
defmodule MinhaApp.UsuarioTest do
  use ExUnit.Case, async: true

  alias MinhaApp.Usuario

  @validos %{
    "nome" => "Pessoa",
    "email" => " Pessoa@Exemplo.com ",
    "password" => "Senha@123",
    "video_url" => "https://vimeo.com/62092214"
  }

  defp changeset(mudancas \\ %{}) do
    Usuario.changeset(%Usuario{}, Map.merge(@validos, mudancas))
  end

  defp erros(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {mensagem, _opts} -> mensagem end)
  end

  test "aceita dados válidos e normaliza o e-mail" do
    changeset = changeset()

    assert changeset.valid?
    assert changeset.changes.email == "pessoa@exemplo.com"
  end

  test "exige e-mail" do
    assert erros(changeset(%{"email" => ""})) == %{email: ["can't be blank"]}
  end

  test "rejeita senha fraca" do
    assert erros(changeset(%{"password" => "123"})) == %{password: ["has invalid format"]}
  end

  test "rejeita vídeo de outra origem" do
    assert erros(changeset(%{"video_url" => "https://exemplo.com/1"})) ==
             %{video_url: ["has invalid format"]}
  end
end
```

Para testar a própria biblioteca: `mix deps.get && mix test` no repositório dela.

## Erros comuns

| Sintoma | Causa | Correção |
| --- | --- | --- |
| `Ecto.CastError` | Changeset sem `cast/4` (ex.: `change/2` ou struct puro) | `cast(struct, params, [])` antes |
| `Protocol.UndefinedError` em `cast_video_url` | `:sources` ausente | Passe `sources: [:youtube]` e/ou `[:vimeo]` |
| Senha curta aceita | Um requisito informado substitui a regra padrão | Informe também `size:` e os demais |
| `lowercase: true` sem efeito | O nome da opção é `:downcase` | Use `downcase: true` |
| Senha com `.`, `#` ou `_` rejeitada | Não são caracteres especiais da regra | Use `regexp:` própria |
| Link do YouTube não abre | O valor foi convertido para minúsculas | Ver limitações |
| Campo opcional não é exigido | O padrão é opcional | `required: true` |
| `undefined function cast_email/3` | Faltou o import | `import Skeleton.Cast.Email` |

## Limitações

- **URL de vídeo em minúsculas.** IDs do YouTube diferenciam maiúsculas. Se o
  link precisa continuar funcionando, não use `cast_video_url/3` para esse campo:
  faça o cast e a validação na aplicação.
- Apenas YouTube e Vimeo; não dá para registrar outras fontes.
- Não extrai o ID do vídeo.
- Mensagens de erro fixas, em inglês.
- A validação de e-mail é simples e não aceita caracteres acentuados.
- Senha: não há verificação de senhas vazadas, hash nem confirmação.
- As validações são de formato, não verificações de segurança.
