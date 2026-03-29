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
end
