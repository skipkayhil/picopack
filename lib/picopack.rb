# frozen_string_literal: true

require_relative "picopack/version"

module Picopack
  class Parser
    def initialize(buffer)
      @buffer = buffer
      @cursor = 0
    end

    def read
      byte = read_byte

      case byte
      when 0xc0 then nil
      when 0xc2 then false
      when 0xc3 then true
      # fixstr
      when 0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xab, 0xac, 0xad, 0xae, 0xaf,
        0xb0, 0xb1, 0xb2, 0xb3, 0xb4, 0xb5, 0xb6, 0xb7, 0xb8, 0xb9, 0xba, 0xbb, 0xbc, 0xbd, 0xbe, 0xbf

        len = byte & 31

        str = @buffer.byteslice(@cursor, len)
        @cursor += len
        str
      # fixmap
      when 0x80, 0x81, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89, 0x8a, 0x8b, 0x8c, 0x8d, 0x8e, 0x8f
        len = byte & 15
        i = 0
        map = Hash.new(capacity: len)

        while i < len
          map[read] = read

          i += 1
        end

        map
      # fixarray
      when 0x90, 0x91, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9a, 0x9b, 0x9c, 0x9d, 0x9e, 0x9f
        len = byte & 15
        i = 0
        array = Array.new(len)

        while i < len
          array[i] = read

          i += 1
        end

        array
      # uint 16
      when 0xcd
        (read_byte << 8) + read_byte
      # uint 32
      when 0xce
        (((((read_byte << 8) + read_byte) << 8) + read_byte) << 8) + read_byte
      # str 8
      when 0xd9
        len = read_byte

        str = @buffer.byteslice(@cursor, len)
        @cursor += len
        str
      # str 16
      when 0xda
        len = (read_byte << 8) + read_byte

        str = @buffer.byteslice(@cursor, len)
        @cursor += len
        str
      # map 16
      when 0xde
        len = (read_byte << 8) + read_byte
        i = 0
        map = Hash.new(capacity: len)

        while i < len
          map[read] = read

          i += 1
        end

        map
      else
        # only literals above for opt_case_dispatch

        # positive fixint
        if byte <= 0x7f
          byte & 127
        else
          # TODO: once all the other bytes are covered, this else will only be
          # negative fixint
          raise "Unimplemented type: 0x#{byte.to_s(16)}"
        end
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
