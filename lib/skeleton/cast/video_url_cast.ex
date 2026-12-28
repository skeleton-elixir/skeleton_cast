defmodule Skeleton.Cast.VideoUrl do
  @moduledoc """
  Casting and format validation of video URLs (YouTube and Vimeo) in an
  `Ecto.Changeset`.

      iex> types = %{video_url: :string}
      iex> changeset =
      ...>   {%{}, types}
      ...>   |> Ecto.Changeset.cast(%{video_url: "https://vimeo.com/62092214"}, [])
      ...>   |> Skeleton.Cast.VideoUrl.cast_video_url(:video_url, sources: [:vimeo])
      iex> changeset.valid?
      true

  > #### Warning {: .warning}
  >
  > The **whole value is converted to lowercase**. YouTube video identifiers are
  > case sensitive, so the stored link may no longer point to the original
  > video.
  >
  > Validation only checks the format. Do not use it as a security check:
  > verify the scheme and host (for example, with `URI.parse/1`) before using
  > the URL in a sensitive context.
  """

  import Ecto.Changeset

  # One expression per supported source; they are joined with `|` according to
  # the `:sources` option.
  @videos_regexp %{
    youtube:
      ~S"^(https?:\/\/)((?:www|m)\.)?((?:youtube\.com|youtu.be))(\/(?:[\w\-]+\?v=|embed\/|v\/)?)([\w\-]+)(\S+)?$",
    vimeo:
      ~S"(http|https)?:\/\/(www\.)?vimeo.com\/(?:channels\/(?:\w+\/)?|groups\/([^\/]*)\/videos\/|)(\d+)(?:|\/\?)"
  }

  @doc """
  Casts `field` from the changeset parameters, converts the value to lowercase,
  trims surrounding whitespace and validates the format.

  ## Options

    * `:sources` - **required** (despite `opts` defaulting to `[]`). List of one
      or more accepted sources. The only supported values are `:youtube` and
      `:vimeo`; always give at least one of them.
    * `:required` - when truthy, the field is required.

  On an invalid format, the added error is
  `{"has invalid format", [validation: :format]}`.

  Without `:sources`, raises `Protocol.UndefinedError` (unless the field already
  has an error, in which case format validation is skipped). Raises
  `Ecto.CastError` if `changeset.params` is `nil`.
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

  # Warning: `downcase` also affects the video identifier in the URL.
  defp format_video_url(changeset, field) do
    if video_url = get_field(changeset, field) do
      video_url = video_url |> String.downcase() |> String.trim()
      put_change(changeset, field, video_url)
    else
      changeset
    end
  end
end
