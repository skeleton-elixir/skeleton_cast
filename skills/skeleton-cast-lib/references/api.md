[English](api.md) | [Português (Brasil)](api.pt-BR.md)

# Function reference

The examples use a schemaless changeset, so they can be pasted into
`iex -S mix`:

```elixir
import Ecto.Changeset
import Skeleton.Cast.Email
import Skeleton.Cast.Password
import Skeleton.Cast.VideoUrl

types = %{email: :string, password: :string, video_url: :string}
new = fn params -> cast({%{}, types}, params, []) end
```

All three functions return an `Ecto.Changeset`. The error messages are Ecto's, in
English:

| Situation | Error on the field |
| --- | --- |
| Required and empty | `{"can't be blank", [validation: :required]}` |
| Invalid format | `{"has invalid format", [validation: :format]}` |
| Wrong type (e.g. a number) | `{"is invalid", [type: :string, validation: :cast]}` |

There is no option to change the message. Translate it with `traverse_errors/2`
or with the application's Gettext.

When the field already has an error, the function's remaining steps are skipped.

## cast_email/3

Converts to lowercase, trims surrounding whitespace and validates the format:
local part, `@` and a domain with at least one dot, with no accented characters.

| Option | Effect |
| --- | --- |
| `required: true` | Requires the field |

```elixir
new.(%{email: "  Person@Example.COM "}) |> cast_email(:email)
# valid; changes: %{email: "person@example.com"}

new.(%{email: "person@example"}) |> cast_email(:email)
# invalid: has invalid format

new.(%{email: "   "}) |> cast_email(:email, required: true)
# invalid: can't be blank

new.(%{}) |> cast_email(:email)
# valid; no changes
```

If the field is not in the parameters and the current value is not normalized, the
normalized version becomes a change:

```elixir
cast({%{email: "A@B.COM"}, types}, %{}, []) |> cast_email(:email)
# changes: %{email: "a@b.com"}
```

## cast_password/3

Validates the password without transforming it. Validation only runs when the
field has a change, so an edit without `password` does not revalidate the
password.

| Option | Requires |
| --- | --- |
| `required: true` | Field present |
| `uppercase: true` | One `A-Z` letter |
| `downcase: true` | One `a-z` letter |
| `number: true` | One `0-9` digit |
| `character: true` | One of `@ $ ! % * ? & , -` |
| `size: n` | Minimum length `n` (expression `.{n,}`) |
| `regexp: r` | Only the expression `r` (`Regex` or string) |

Precedence:

1. `regexp:` given: only it applies.
2. Some requirement given: only the given ones apply.
3. None (even if `required:` is there): default rule, with 8 or more characters,
   lowercase, uppercase, digit and one of `@ $ ! % * ? & , -`.

```elixir
# Default rule
new.(%{password: "Secret@123"}) |> cast_password(:password)   # valid
new.(%{password: "Secret.123"}) |> cast_password(:password)   # invalid: "." does not count

# Only the given requirements
new.(%{password: "1"}) |> cast_password(:password, number: true)        # valid
new.(%{password: "abc123"}) |> cast_password(:password, size: 8)        # invalid

# Full policy
policy = [required: true, size: 10, uppercase: true, downcase: true, number: true, character: true]
new.(%{password: "Abcdefghi1-"}) |> cast_password(:password, policy)  # valid

# Custom expression: anchor it with ^ and $ (or \A and \z) to validate the whole value
new.(%{password: "123456"}) |> cast_password(:password, regexp: ~r/\A\d{6}\z/)   # valid
new.(%{password: "123456"}) |> cast_password(:password, regexp: "\\A\\d{6}\\z")  # valid
```

## cast_video_url/3

Converts to lowercase, trims surrounding whitespace and validates the format.

| Option | Effect |
| --- | --- |
| `sources: [...]` | **Mandatory.** `:youtube`, `:vimeo` or both |
| `required: true` | Requires the field |

Always give at least one source, and only those two values.

```elixir
new.(%{video_url: "https://vimeo.com/62092214"})
|> cast_video_url(:video_url, sources: [:vimeo])
# valid

new.(%{video_url: "https://youtu.be/DFYRQ_zQ-gk"})
|> cast_video_url(:video_url, sources: [:youtube])
# valid; changes: %{video_url: "https://youtu.be/dfyrq_zq-gk"}

new.(%{video_url: "youtu.be/DFYRQ_zQ-gk"})
|> cast_video_url(:video_url, sources: [:youtube])
# invalid: http:// or https:// is missing

new.(%{video_url: "https://vimeo.com/62092214"})
|> cast_video_url(:video_url, sources: [:youtube])
# invalid: source not accepted
```

YouTube formats covered by the tests: `watch?v=`, `/v/`, `/embed/` and
`youtu.be/`, with or without `www.`/`m.` depending on the host. Vimeo:
`vimeo.com/<number>`, with or without `www.`.
