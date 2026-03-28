# frozen_string_literal: true

require_relative "picopack/version"

module Picopack
  class Parser
    def initialize(buffer)
      @buffer = buffer
      @cursor = 0
    end

    def read
      case read_byte
      when 0xc0
        nil
      when 0xc2
        false
      when 0xc3
        true
      end
    end

    def read_byte
      b = @buffer.getbyte(@cursor)
      @cursor += 1
      b
    end
  end

  module_function

  def load(buffer)
    Parser.new(buffer).read
  end
end
