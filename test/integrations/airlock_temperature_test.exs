defmodule OpenPlaatoKeg.AirlockTemperatureTest do
  use ExUnit.Case, async: true
  alias OpenPlaatoKeg.AirlockTemperature

  test "empty or missing offset means no offset" do
    assert AirlockTemperature.parse_offset(nil) == {:ok, 0.0}
    assert AirlockTemperature.parse_offset("") == {:ok, 0.0}
    assert AirlockTemperature.parse_offset("  ") == {:ok, 0.0}
  end

  test "accepts numbers and numeric strings, comma or dot" do
    assert AirlockTemperature.parse_offset(-3) == {:ok, -3.0}
    assert AirlockTemperature.parse_offset(-2.5) == {:ok, -2.5}
    assert AirlockTemperature.parse_offset("-3") == {:ok, -3.0}
    assert AirlockTemperature.parse_offset("1,5") == {:ok, 1.5}
  end

  test "rejects junk and out-of-range values" do
    assert AirlockTemperature.parse_offset("abc") == :error
    assert AirlockTemperature.parse_offset("-3C") == :error
    assert AirlockTemperature.parse_offset("25") == :error
    assert AirlockTemperature.parse_offset(-20.5) == :error
  end

  test "nil reading stays nil" do
    assert AirlockTemperature.correct("any", nil) == nil
  end
end
