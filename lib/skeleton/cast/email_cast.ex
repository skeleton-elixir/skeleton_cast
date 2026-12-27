defmodule Skeleton.Cast.Email do
  @moduledoc """
  Cast, normalização e validação de campos de e-mail em um `Ecto.Changeset`.

  A função `cast_email/3` espera um changeset que já passou por
  `Ecto.Changeset.cast/4`, pois lê o valor de `changeset.params`.

      iex> tipos = %{email: :string}
      iex> changeset =
      ...>   {%{}, tipos}
      ...>   |> Ecto.Changeset.cast(%{email: "  Pessoa@Exemplo.COM "}, [])
      ...>   |> Skeleton.Cast.Email.cast_email(:email, required: true)
      iex> changeset.valid?
      true
      iex> changeset.changes
      %{email: "pessoa@exemplo.com"}
  """

  import Ecto.Changeset

  @email_regexp ~r(^[\w!#$%&'*+\-/=?^`{|}~.]+@[\w!#$%&'*+\-/=?^`{|}~.]+\.[\w!#$%&'*+\-/=?^`{|}~]+$)

  @doc """
  Faz o cast de `field` a partir dos parâmetros do changeset, converte o valor
  para minúsculas, remove espaços nas pontas e valida o formato.

  ## Opções

    * `:required` - quando verdadeira, o campo é obrigatório. Padrão: não
      obrigatório.

  ## Comportamento

    * A validação de formato é propositalmente simples: exige uma parte local,
      um `@` e um domínio com pelo menos um ponto. Caracteres acentuados não
      são aceitos. Ela não garante que o endereço exista.
    * Se o campo não vier nos parâmetros, mas o valor atual não estiver
      normalizado (por exemplo, em maiúsculas), a versão normalizada é
      registrada como mudança e validada.
    * Se o campo já tiver um erro (como ser obrigatório e estar vazio), a
      normalização e a validação de formato são puladas.

  Em caso de formato inválido, o erro adicionado é
  `{"has invalid format", [validation: :format]}`.

  Levanta `Ecto.CastError` se `changeset.params` for `nil`, isto é, se o
  changeset não tiver passado por `Ecto.Changeset.cast/4`.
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

  # Usa `get_field/2` (mudança ou valor atual), por isso um valor já salvo e
  # fora do padrão também é normalizado.
  defp format_email(changeset, field) do
    if email = get_field(changeset, field) do
      email = email |> String.downcase() |> String.trim()
      put_change(changeset, field, email)
    else
      changeset
    end
  end
end
