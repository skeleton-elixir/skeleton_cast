defmodule Skeleton.Cast.VideoUrl do
  @moduledoc """
  Cast e validação de formato de URLs de vídeo (YouTube e Vimeo) em um
  `Ecto.Changeset`.

      iex> tipos = %{video_url: :string}
      iex> changeset =
      ...>   {%{}, tipos}
      ...>   |> Ecto.Changeset.cast(%{video_url: "https://vimeo.com/62092214"}, [])
      ...>   |> Skeleton.Cast.VideoUrl.cast_video_url(:video_url, sources: [:vimeo])
      iex> changeset.valid?
      true

  > #### Atenção {: .warning}
  >
  > O valor é convertido **inteiro para minúsculas**. Os identificadores de
  > vídeo do YouTube diferenciam maiúsculas de minúsculas, então o link salvo
  > pode deixar de apontar para o vídeo original.
  >
  > A validação é apenas de formato. Não a use como verificação de segurança:
  > confira esquema e host (por exemplo, com `URI.parse/1`) antes de usar a URL
  > em um contexto sensível.
  """

  import Ecto.Changeset

  # Uma expressão por fonte suportada; são combinadas com `|` conforme a opção
  # `:sources`.
  @videos_regexp %{
    youtube:
      ~S"^(https?:\/\/)((?:www|m)\.)?((?:youtube\.com|youtu.be))(\/(?:[\w\-]+\?v=|embed\/|v\/)?)([\w\-]+)(\S+)?$",
    vimeo:
      ~S"(http|https)?:\/\/(www\.)?vimeo.com\/(?:channels\/(?:\w+\/)?|groups\/([^\/]*)\/videos\/|)(\d+)(?:|\/\?)"
  }

  @doc """
  Faz o cast de `field` a partir dos parâmetros do changeset, converte o valor
  para minúsculas, remove espaços nas pontas e valida o formato.

  ## Opções

    * `:sources` - **obrigatória** (apesar do padrão `[]` de `opts`). Lista com
      uma ou mais fontes aceitas. Os únicos valores suportados são `:youtube` e
      `:vimeo`; informe sempre pelo menos um deles.
    * `:required` - quando verdadeira, o campo é obrigatório.

  Em caso de formato inválido, o erro adicionado é
  `{"has invalid format", [validation: :format]}`.

  Sem `:sources`, levanta `Protocol.UndefinedError` (a menos que o campo já
  tenha um erro, caso em que a validação de formato é pulada). Levanta
  `Ecto.CastError` se `changeset.params` for `nil`.
  """
  @spec cast_video_url(Ecto.Changeset.t(), atom(), keyword()) :: Ecto.Changeset.t()
  def cast_video_url(changeset, field, opts \\ []) do
    changeset
    |> cast(changeset.params, [field])
    |> validate_required_field(field, opts)
    |> validate_video_urls(field, opts)
  end

  defp validate_required_field(changeset, field, opts) do
    if opts[:required] do
      validate_required(changeset, [field])
    else
      changeset
    end
  end

  defp validate_video_urls(changeset, field, opts) do
    if changeset.errors[field] do
      changeset
    else
      regexp =
        opts[:sources]
        |> Enum.map(&Map.get(@videos_regexp, &1))
        |> Enum.join("|")
        |> Regex.compile!()

      changeset
      |> format_video_url(field)
      |> validate_format(field, regexp)
    end
  end

  # Atenção: o `downcase` também afeta o identificador do vídeo na URL.
  defp format_video_url(changeset, field) do
    if video_url = get_field(changeset, field) do
      video_url = video_url |> String.downcase() |> String.trim()
      put_change(changeset, field, video_url)
    else
      changeset
    end
  end
end
