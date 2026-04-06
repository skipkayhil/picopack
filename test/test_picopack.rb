# frozen_string_literal: true

class TestPicopack < PicopackTestCase
  test "parses fixint" do
    buffer = "\x43".b

    assert_equal 67, Picopack.load(buffer)
  end

  test "parses fixmap" do
    buffer = "\x81\xA4pico\xC3".b

    assert_equal({"pico" => true}, Picopack.load(buffer))
  end

  test "parses fixarray" do
    buffer = "\x92\xA4pico\xA4pack".b

    assert_equal ["pico", "pack"], Picopack.load(buffer)
  end

  test "parses fixstr" do
    buffer = "\xA4pico".b

    assert_equal "pico", Picopack.load(buffer)
  end

  test "parses nil" do
    buffer = "\xC0".b

    assert_nil Picopack.load(buffer)
  end

  test "parses false" do
    buffer = "\xC2".b

    assert_equal false, Picopack.load(buffer)
  end

  test "parses true" do
    buffer = "\xC3".b

    assert_equal true, Picopack.load(buffer)
  end

  test "parses uint 16" do
    {
      "\xCD\x01\x00".b => 256,
      "\xCD\xFF\xFF".b => 65535
    }.each do |buffer, exp|
      assert_equal exp, Picopack.load(buffer)
    end
  end

  test "parses uint 32" do
    {
      "\xCE\x00\x01\x00\x00".b => 65536,
      "\xCE\xFF\xFF\xFF\xFF".b => 4294967295
    }.each do |buffer, exp|
      assert_equal exp, Picopack.load(buffer)
    end
  end

  test "parses str 8" do
    buffer = "\xD9\x20abcdefghijklmnopqrstuvwxyz012345".b

    assert_equal "abcdefghijklmnopqrstuvwxyz012345", Picopack.load(buffer)
  end

  test "parses str 16" do
    str = "abcdefghijklmnopqrstuvwxyz0123456789" * 10

    buffer = "\xDA\x01\x68#{str}".b

    assert_equal str, Picopack.load(buffer)
  end

  test "parses map 16" do
    buffer = "\xDE\x00\x10\xA1a\x01\xA1b\x02\xA1c\x03\xA1d\x04\xA1e\x05\xA1f\x06\xA1g\a\xA1h\b\xA1i\t\xA1j\n\xA1k\v\xA1l\f\xA1m\r\xA1n\x0E\xA1o\x0F\xA1p\x10".b

    assert_equal({"a" => 1, "b" => 2, "c" => 3, "d" => 4, "e" => 5, "f" => 6, "g" => 7, "h" => 8, "i" => 9, "j" => 10, "k" => 11, "l" => 12, "m" => 13, "n" => 14, "o" => 15, "p" => 16}, Picopack.load(buffer))
  end
end
