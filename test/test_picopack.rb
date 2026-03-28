# frozen_string_literal: true

class TestPicopack < PicopackTestCase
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
