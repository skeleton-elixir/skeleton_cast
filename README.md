[English](README.md) | [Português (Brasil)](README.pt-BR.md)

# SkeletonCast

Cast and validation functions for `Ecto.Changeset`, used in Skeleton projects:
email, password and video URL.

| Module | Function | What it does |
| --- | --- | --- |
| `Skeleton.Cast.Email` | `cast_email/3` | Normalizes (lowercase, no surrounding whitespace) and validates the format |
| `Skeleton.Cast.Password` | `cast_password/3` | Validates complexity requirements |
| `Skeleton.Cast.VideoUrl` | `cast_video_url/3` | Normalizes and validates YouTube and Vimeo URLs |

## Installation

The package is not published on Hex. Add the dependency from GitHub in your
`mix.exs`:

```elixir
def deps do
  [
    {:skeleton_cast, github: "skeleton-elixir/skeleton_cast"}
  ]
end
```

Requires Elixir `~> 1.10` and Ecto `~> 3.0` (recent Ecto versions require a newer
Elixir).

## Usage

Every function takes the changeset, the field name and a list of options. The
changeset must have been through `Ecto.Changeset.cast/4` first, because the value
is read from `changeset.params`. The field does not need to be in the list of
that cast.

```elixir
defmodule MyApp.User do
  use Ecto.Schema

  import Ecto.Changeset
  import Skeleton.Cast.Email
  import Skeleton.Cast.Password
  import Skeleton.Cast.VideoUrl

  schema "users" do
    field :name, :string
    field :email, :string
    field :password, :string
    field :video_url, :string
  end

  def changeset(user, params) do
    user
    |> cast(params, [:name])
    |> cast_email(:email, required: true)
    |> cast_password(:password, required: true)
    |> cast_video_url(:video_url, sources: [:youtube, :vimeo])
  end
end
```

### Email

```elixir
cast_email(changeset, :email, required: true)
```

`"  Person@Example.COM "` is stored as `"person@example.com"`.

### Password

With no requirement options, it requires at least 8 characters, with a lowercase
letter, an uppercase letter, a digit and one of `@ $ ! % * ? & , -`.

```elixir
# Default rule
cast_password(changeset, :password)

# Only the given requirements (the default rule no longer applies)
cast_password(changeset, :password, number: true, size: 10)

# Custom regular expression
cast_password(changeset, :password, regexp: ~r/^\d{6}$/)
```

Options: `:required`, `:uppercase`, `:downcase`, `:number`, `:character`,
`:size` and `:regexp`. The module does not hash the password.

### Video URL

```elixir
cast_video_url(changeset, :video_url, sources: [:youtube])
```

The `:sources` option is mandatory and accepts `:youtube` and `:vimeo`. YouTube
URLs need the protocol (`https://youtu.be/...`).

> **Warning:** the whole value is converted to lowercase, which can break YouTube
> links. Validation only checks the format and is not a substitute for a security
> check of the URL.

## Claude skill

The `skeleton-cast-lib` skill teaches Claude how to install, configure and use
the library. After `mix deps.get`, run this at the root of your project:

```sh
mkdir -p .claude/skills

# Symbolic link: follows updates to the dependency
ln -s ../../deps/skeleton_cast/skills/skeleton-cast-lib .claude/skills/skeleton-cast-lib

# Or a copy, if you prefer to version the files in your project
cp -R deps/skeleton_cast/skills/skeleton-cast-lib .claude/skills/
```

## Development

The current `mix.lock` requires a recent Elixir to develop the library.

```sh
mix deps.get
mix test
mix docs
```
