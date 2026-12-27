defmodule Skeleton.Cast.Password do
  @moduledoc """
  Casting and complexity validation of password fields in an `Ecto.Changeset`.

  This module only validates the password format. It does **not** hash or
  securely store the password; that is the application's responsibility.

      iex> types = %{password: :string}
      iex> changeset = Ecto.Changeset.cast({%{}, types}, %{password: "Secret@123"}, [])
      iex> Skeleton.Cast.Password.cast_password(changeset, :password).valid?
      true

  When requirements are given, only those are enforced:

      iex> types = %{password: :string}
      iex> changeset = Ecto.Changeset.cast({%{}, types}, %{password: "abc123"}, [])
      iex> Skeleton.Cast.Password.cast_password(changeset, :password, number: true, size: 6).valid?
      true
  """

  import Ecto.Changeset

  # Default rule: lowercase, uppercase, digit, one of `@$!%*?&,-` and at least
  # 8 characters. Each `(?=...)` is an independent requirement.
  @password_regexp "^(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9])(?=.*[@$!%*?&,-])(?=.{8,})"

  @doc """
  Casts `field` from the changeset parameters and validates the password.

  The value is not changed (no trimming of its own and no case conversion);
  Ecto's casting rules apply.

  ## Default rule

  With no requirement option, the password must be at least 8 characters long,
  with one lowercase letter, one uppercase letter, one digit and one of these
  special characters: `@ $ ! % * ? & , -`. Other symbols (such as `.`, `#` or
  `_`) are allowed but do not count as special characters.

  ## Options

    * `:required` - when truthy, the field is required.
    * `:uppercase` - requires an uppercase letter (`A-Z`).
    * `:downcase` - requires a lowercase letter (`a-z`).
    * `:number` - requires a digit (`0-9`).
    * `:character` - requires one of the special characters `@ $ ! % * ? & , -`.
    * `:size` - integer with the minimum length (expression `.{n,}`).
    * `:regexp` - custom regular expression, as a `Regex` or a string. When
      given, the requirement options above are ignored.

  Giving any requirement (`:uppercase`, `:downcase`, `:number`, `:character` or
  `:size`) replaces the default rule entirely. For example, `number: true`
  requires only one digit, with no minimum length. Unknown options, such as
  `lowercase:`, are ignored.

  On an invalid password, the added error is
  `{"has invalid format", [validation: :format]}`. Validation only applies when
  the field has a change.

  Raises `Ecto.CastError` if `changeset.params` is `nil`, and
  `Regex.CompileError` if the string in `:regexp` is invalid.
  """
  @spec cast_password(Ecto.Changeset.t(), atom(), keyword()) :: Ecto.Changeset.t()
  def cast_password(changeset, field, opts \\ []) do
    changeset
    |> cast(changeset.params, [field])
    |> validate_required_field(field, opts)
    |> validate_password(field, opts)
  end

  defp validate_required_field(changeset, field, opts) do
    if opts[:required] do
      validate_required(changeset, [field])
    else
      changeset
    end
  end

  defp validate_password(changeset, field, opts) do
    if changeset.errors[field] do
      changeset
    else
      regexp = build_regexp(opts)

      validate_format(changeset, field, regexp)
    end
  end

  # Precedence: `:regexp` > given requirements > `@password_regexp`.
  defp build_regexp(opts), do: opts |> Enum.into(%{}) |> do_build_regexp()

  defp do_build_regexp(%{regexp: r}) when is_binary(r), do: Regex.compile!(r)
  defp do_build_regexp(%{regexp: r}), do: r

  defp do_build_regexp(opts) do
    regexp_list = []
    regexp_list = regexp_list ++ if opts[:uppercase], do: ["(?=.*[A-Z])"], else: []
    regexp_list = regexp_list ++ if opts[:downcase], do: ["(?=.*[a-z])"], else: []
    regexp_list = regexp_list ++ if opts[:number], do: ["(?=.*[0-9])"], else: []
    regexp_list = regexp_list ++ if opts[:character], do: ["(?=.*[@$!%*?&,-])"], else: []
    regexp_list = regexp_list ++ if size = opts[:size], do: ["(?=.{#{size},})"], else: []
    regexp_list = regexp_list ++ if regexp_list == [], do: [@password_regexp], else: regexp_list

    regexp_list |> Enum.join("") |> Regex.compile!()
  end
end
