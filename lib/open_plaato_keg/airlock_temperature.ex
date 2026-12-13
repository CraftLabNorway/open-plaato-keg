defmodule OpenPlaatoKeg.AirlockTemperature do
  @moduledoc """
  Per-airlock temperature offset.

  The Plaato Airlock's sensor sits next to its own electronics, so it often
  reads a few degrees warmer than the wort. Users can store an offset (in the
  same unit the device reports, normally °C) that is added to every new
  reading before it is stored, logged, charted or forwarded to
  Grainfather/Brewfather. The original reading is kept as `temperature_raw`.

  Only new readings are affected; history already logged is left as it was.
  """

  alias OpenPlaatoKeg.Models.AirlockData

  @max_abs_offset 20.0

  def max_abs_offset, do: @max_abs_offset

  @doc """
  Parses a user-supplied offset. Accepts numbers or strings ("-3", "-2.5",
  "1,5"); an empty string or nil means "no offset" (0.0). Returns
  `{:ok, float}` or `:error` for junk or values outside ±#{@max_abs_offset}.
  """
  def parse_offset(nil), do: {:ok, 0.0}
  def parse_offset(v) when is_integer(v), do: parse_offset(v * 1.0)

  def parse_offset(v) when is_float(v) do
    if abs(v) <= @max_abs_offset, do: {:ok, Float.round(v, 2)}, else: :error
  end

  def parse_offset(v) when is_binary(v) do
    case v |> String.trim() |> String.replace(",", ".") do
      "" ->
        {:ok, 0.0}

      s ->
        case Float.parse(s) do
          {f, ""} -> parse_offset(f)
          _ -> :error
        end
    end
  end

  def parse_offset(_), do: :error

  @doc "Stored offset for an airlock as a float (0.0 when unset or invalid)."
  def offset_for(nil), do: 0.0

  def offset_for(id) do
    case parse_offset(AirlockData.get(id)[:temperature_offset]) do
      {:ok, f} -> f
      :error -> 0.0
    end
  end

  @doc """
  Applies the airlock's offset to a raw temperature string.
  Returns the raw value unchanged when there is no offset or the reading
  is not a number.
  """
  def correct(_id, nil), do: nil

  def correct(id, raw) do
    offset = offset_for(id)

    case Float.parse(to_string(raw)) do
      {t, _} when offset != 0.0 -> format(t + offset)
      _ -> raw
    end
  end

  defp format(f), do: f |> Float.round(2) |> :erlang.float_to_binary(decimals: 2) |> trim_zeros()

  defp trim_zeros(s) do
    s |> String.trim_trailing("0") |> String.trim_trailing(".")
  end
end
