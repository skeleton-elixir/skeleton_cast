[English](api.md) | [Português (Brasil)](api.pt-BR.md)

# Referência das funções

Os exemplos usam um changeset sem schema, para poderem ser colados no `iex -S mix`:

```elixir
import Ecto.Changeset
import Skeleton.Cast.Email
import Skeleton.Cast.Password
import Skeleton.Cast.VideoUrl

tipos = %{email: :string, password: :string, video_url: :string}
novo = fn params -> cast({%{}, tipos}, params, []) end
```

As três funções retornam um `Ecto.Changeset`. As mensagens de erro são as do
Ecto, em inglês:

| Situação | Erro no campo |
| --- | --- |
| Obrigatório e vazio | `{"can't be blank", [validation: :required]}` |
| Formato inválido | `{"has invalid format", [validation: :format]}` |
| Tipo errado (ex.: número) | `{"is invalid", [type: :string, validation: :cast]}` |

Não há opção para trocar a mensagem. Traduza com `traverse_errors/2` ou com o
Gettext da aplicação.

Quando o campo já tem erro, as etapas seguintes da função são puladas.

## cast_email/3

Converte para minúsculas, remove espaços nas pontas e valida o formato: parte
local, `@` e domínio com pelo menos um ponto, sem caracteres acentuados.

| Opção | Efeito |
| --- | --- |
| `required: true` | Exige o campo |

```elixir
novo.(%{email: "  Pessoa@Exemplo.COM "}) |> cast_email(:email)
# válido; changes: %{email: "pessoa@exemplo.com"}

novo.(%{email: "pessoa@exemplo"}) |> cast_email(:email)
# inválido: has invalid format

novo.(%{email: "   "}) |> cast_email(:email, required: true)
# inválido: can't be blank

novo.(%{}) |> cast_email(:email)
# válido; sem mudanças
```

Se o campo não vier nos parâmetros e o valor atual estiver fora do padrão, a
versão normalizada vira uma mudança:

```elixir
cast({%{email: "A@B.COM"}, tipos}, %{}, []) |> cast_email(:email)
# changes: %{email: "a@b.com"}
```

## cast_password/3

Valida a senha sem transformá-la. A validação só roda quando há mudança no
campo, então uma edição sem `password` não revalida a senha.

| Opção | Exige |
| --- | --- |
| `required: true` | Campo presente |
| `uppercase: true` | Uma letra `A-Z` |
| `downcase: true` | Uma letra `a-z` |
| `number: true` | Um dígito `0-9` |
| `character: true` | Um de `@ $ ! % * ? & , -` |
| `size: n` | Tamanho mínimo `n` (expressão `.{n,}`) |
| `regexp: r` | Apenas a expressão `r` (`Regex` ou string) |

Precedência:

1. `regexp:` informada: só ela vale.
2. Algum requisito informado: só os informados valem.
3. Nenhum (mesmo que haja `required:`): regra padrão, com 8 ou mais caracteres,
   minúscula, maiúscula, número e um de `@ $ ! % * ? & , -`.

```elixir
# Regra padrão
novo.(%{password: "Senha@123"}) |> cast_password(:password)   # válido
novo.(%{password: "Senha.123"}) |> cast_password(:password)   # inválido: "." não conta

# Só os requisitos informados
novo.(%{password: "1"}) |> cast_password(:password, number: true)        # válido
novo.(%{password: "abc123"}) |> cast_password(:password, size: 8)        # inválido

# Política completa
politica = [required: true, size: 10, uppercase: true, downcase: true, number: true, character: true]
novo.(%{password: "Abcdefghi1-"}) |> cast_password(:password, politica)  # válido

# Expressão própria: ancore com ^ e $ (ou \A e \z) para validar o valor inteiro
novo.(%{password: "123456"}) |> cast_password(:password, regexp: ~r/\A\d{6}\z/)   # válido
novo.(%{password: "123456"}) |> cast_password(:password, regexp: "\\A\\d{6}\\z")  # válido
```

## cast_video_url/3

Converte para minúsculas, remove espaços nas pontas e valida o formato.

| Opção | Efeito |
| --- | --- |
| `sources: [...]` | **Obrigatória.** `:youtube`, `:vimeo` ou ambos |
| `required: true` | Exige o campo |

Informe sempre ao menos uma fonte e apenas esses dois valores.

```elixir
novo.(%{video_url: "https://vimeo.com/62092214"})
|> cast_video_url(:video_url, sources: [:vimeo])
# válido

novo.(%{video_url: "https://youtu.be/DFYRQ_zQ-gk"})
|> cast_video_url(:video_url, sources: [:youtube])
# válido; changes: %{video_url: "https://youtu.be/dfyrq_zq-gk"}

novo.(%{video_url: "youtu.be/DFYRQ_zQ-gk"})
|> cast_video_url(:video_url, sources: [:youtube])
# inválido: falta http:// ou https://

novo.(%{video_url: "https://vimeo.com/62092214"})
|> cast_video_url(:video_url, sources: [:youtube])
# inválido: fonte não aceita
```

Formatos do YouTube cobertos pelos testes: `watch?v=`, `/v/`, `/embed/` e
`youtu.be/`, com ou sem `www.`/`m.` conforme o host. Vimeo: `vimeo.com/<número>`,
com ou sem `www.`.
