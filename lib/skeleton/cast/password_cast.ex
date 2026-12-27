defmodule Skeleton.Cast.Password do
  @moduledoc """
  Cast e validação de complexidade de campos de senha em um `Ecto.Changeset`.

  Este módulo apenas valida o formato da senha. Ele **não** gera hash nem
  armazena a senha com segurança; isso é responsabilidade da aplicação.

      iex> tipos = %{password: :string}
      iex> changeset = Ecto.Changeset.cast({%{}, tipos}, %{password: "Senha@123"}, [])
      iex> Skeleton.Cast.Password.cast_password(changeset, :password).valid?
      true

  Informando requisitos, apenas os informados são exigidos:

      iex> tipos = %{password: :string}
      iex> changeset = Ecto.Changeset.cast({%{}, tipos}, %{password: "abc123"}, [])
      iex> Skeleton.Cast.Password.cast_password(changeset, :password, number: true, size: 6).valid?
      true
  """

  import Ecto.Changeset

  # Regra padrão: minúscula, maiúscula, número, um caractere de `@$!%*?&,-` e
  # pelo menos 8 caracteres. Cada `(?=...)` é um requisito independente.
  @password_regexp "^(?=.*[a-z])(?=.*[A-Z])(?=.*[0-9])(?=.*[@$!%*?&,-])(?=.{8,})"

  @doc """
  Faz o cast de `field` a partir dos parâmetros do changeset e valida a senha.

  O valor não é alterado (sem `trim` próprio nem mudança de caixa); valem as
  regras de cast do Ecto.

  ## Regra padrão

  Sem nenhuma opção de requisito, a senha precisa ter pelo menos 8 caracteres,
  com uma letra minúscula, uma maiúscula, um número e um destes caracteres
  especiais: `@ $ ! % * ? & , -`. Outros símbolos (como `.`, `#` ou `_`) são
  permitidos, mas não contam como caractere especial.

  ## Opções

    * `:required` - quando verdadeira, o campo é obrigatório.
    * `:uppercase` - exige uma letra maiúscula (`A-Z`).
    * `:downcase` - exige uma letra minúscula (`a-z`).
    * `:number` - exige um número (`0-9`).
    * `:character` - exige um dos caracteres especiais `@ $ ! % * ? & , -`.
    * `:size` - inteiro com o tamanho mínimo (expressão `.{n,}`).
    * `:regexp` - expressão regular própria, como `Regex` ou string. Quando
      informada, as opções de requisito acima são ignoradas.

  Ao informar qualquer requisito (`:uppercase`, `:downcase`, `:number`,
  `:character` ou `:size`), a regra padrão deixa de valer por inteiro. Por
  exemplo, `number: true` exige apenas um número, sem tamanho mínimo. Opções
  desconhecidas, como `lowercase:`, são ignoradas.

  Em caso de senha inválida, o erro adicionado é
  `{"has invalid format", [validation: :format]}`. A validação só se aplica
  quando há mudança no campo.

  Levanta `Ecto.CastError` se `changeset.params` for `nil`, e
  `Regex.CompileError` se a string em `:regexp` for inválida.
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

  # Precedência: `:regexp` > requisitos informados > `@password_regexp`.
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
