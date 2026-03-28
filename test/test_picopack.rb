# frozen_string_literal: true

class TestPicopack < PicopackTestCase
  def test_that_it_has_a_version_number
    refute_nil ::Picopack::VERSION
  end
end
