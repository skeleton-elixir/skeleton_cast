[English](testing-and-troubleshooting.md) | [Português (Brasil)](testing-and-troubleshooting.pt-BR.md)

# Testing, common errors and limitations

## Testing

The changesets do not need a database. Example for the schema in `SKILL.md`:

```elixir
defmodule MyApp.UserTest do
  use ExUnit.Case, async: true

  alias MyApp.User

  @valid %{
    "name" => "Person",
    "email" => " Person@Example.com ",
    "password" => "Secret@123",
    "video_url" => "https://vimeo.com/62092214"
  }

  defp changeset(changes \\ %{}) do
    User.changeset(%User{}, Map.merge(@valid, changes))
  end

  defp errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {message, _opts} -> message end)
  end

  test "accepts valid data and normalizes the email" do
    changeset = changeset()

    assert changeset.valid?
    assert changeset.changes.email == "person@example.com"
  end

  test "requires email" do
    assert errors(changeset(%{"email" => ""})) == %{email: ["can't be blank"]}
  end

  test "rejects a weak password" do
    assert errors(changeset(%{"password" => "123"})) == %{password: ["has invalid format"]}
  end

  test "rejects a video from another source" do
    assert errors(changeset(%{"video_url" => "https://example.com/1"})) ==
             %{video_url: ["has invalid format"]}
  end
end
```

To test the library itself: `mix deps.get && mix test` in its repository.

## Common errors

| Symptom | Cause | Fix |
| --- | --- | --- |
| `Ecto.CastError` | Changeset without `cast/4` (e.g. `change/2` or a bare struct) | `cast(struct, params, [])` first |
| `Protocol.UndefinedError` in `cast_video_url` | `:sources` missing | Pass `sources: [:youtube]` and/or `[:vimeo]` |
| Short password accepted | A given requirement replaces the default rule | Also give `size:` and the others |
| `lowercase: true` has no effect | The option is called `:downcase` | Use `downcase: true` |
| Password with `.`, `#` or `_` rejected | They are not special characters in the rule | Use a custom `regexp:` |
| YouTube link does not open | The value was converted to lowercase | See limitations |
| Optional field is not required | The default is optional | `required: true` |
| `undefined function cast_email/3` | The import is missing | `import Skeleton.Cast.Email` |

## Limitations

- **Video URL in lowercase.** YouTube IDs are case sensitive. If the link has to
  keep working, do not use `cast_video_url/3` for that field: cast and validate
  in the application.
- Only YouTube and Vimeo; other sources cannot be registered.
- It does not extract the video ID.
- Fixed error messages, in English.
- Email validation is simple and does not accept accented characters.
- Password: no leaked-password check, hashing or confirmation.
- The validations check format; they are not security checks.
