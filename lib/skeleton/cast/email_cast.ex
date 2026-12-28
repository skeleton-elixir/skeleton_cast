defmodule Skeleton.Cast.Email do
  @moduledoc """
  Casting, normalization and validation of email fields in an `Ecto.Changeset`.

  `cast_email/3` expects a changeset that has already been through
  `Ecto.Changeset.cast/4`, because it reads the value from `changeset.params`.

      iex> types = %{email: :string}
      iex> changeset =
      ...>   {%{}, types}
      ...>   |> Ecto.Changeset.cast(%{email: "  Person@Example.COM "}, [])
      ...>   |> Skeleton.Cast.Email.cast_email(:email, required: true)
      iex> changeset.valid?
      true
      iex> changeset.changes
      %{email: "person@example.com"}
  """

  import Ecto.Changeset

  @email_regexp ~r(^[\w!#$%&'*+\-/=?^`{|}~.]+@[\w!#$%&'*+\-/=?^`{|}~.]+\.[\w!#$%&'*+\-/=?^`{|}~]+$)

  @doc """
  Casts `field` from the changeset parameters, converts the value to lowercase,
  trims surrounding whitespace and validates the format.

  ## Options

    * `:required` - when truthy, the field is required. Default: not required.

  ## Behaviour

    * Format validation is deliberately simple: it requires a local part, an `@`
      and a domain with at least one dot. Accented characters are not accepted.
      It does not guarantee that the address exists.
    * If the field is not in the parameters but the current value is not
      normalized (for example, it is uppercase), the normalized version is
      recorded as a change and validated.
    * If the field already has an error (such as being required and empty),
      normalization and format validation are skipped.

  On an invalid format, the added error is
  `{"has invalid format", [validation: :format]}`.

  Raises `Ecto.CastError` if `changeset.params` is `nil`, that is, if the
  changeset has not been through `Ecto.Changeset.cast/4`.
  """
  @spec cast_email(Ecto.Changeset.t(), atom(), keyword()) :: Ecto.Changeset.t()
  def cast_email(changeset, field, opts \\ []) do
    changeset
    |> cast(changeset.params, [field])
    |> validate_required_field(field, opts)
    |> validate_email(field)
  end

  defp validate_required_field(changeset, field, opts) do
    if opts[:required] do
      validate_required(changeset, [field])
    else
      changeset
    end
  end

  defp validate_email(changeset, field) do
    if changeset.errors[field] do
      changeset
    else
      changeset
      |> format_email(field)
      |> validate_format(field, @email_regexp)
    end
  end

  # Uses `get_field/2` (change or current value), so an already stored value that
  # is not normalized gets normalized too.
  defp format_email(changeset, field) do
    if email = get_field(changeset, field) do
      email = email |> String.downcase() |> String.trim()
      put_change(changeset, field, email)
    else
      changeset
    end
  end
end
