# frozen_string_literal: true

require_relative "picopack/version"

module Picopack
  class << self
    def load(buffer)
      DEFAULT.load(buffer)
    end
  end

  class Coder
    def initialize
      @registry = DEFAULT_REGISTRY.dup
    end

    def register(type, &block)
      unless type in (0..127)
        raise ArgumentError, "Type '#{type}' outside range 0 - 127"
      end

      @registry[type] = block
    end

    def load(buffer)
      read(buffer, 0) {}
    end

    def read(buffer, cursor)
      byte = buffer.getbyte(cursor)
      cursor += 1

      value = case byte
      when 0xc0 then nil
      when 0xc2 then false
      when 0xc3 then true
      # fixstr
      when 0xa0, 0xa1, 0xa2, 0xa3, 0xa4, 0xa5, 0xa6, 0xa7, 0xa8, 0xa9, 0xaa, 0xab, 0xac, 0xad, 0xae, 0xaf,
        0xb0, 0xb1, 0xb2, 0xb3, 0xb4, 0xb5, 0xb6, 0xb7, 0xb8, 0xb9, 0xba, 0xbb, 0xbc, 0xbd, 0xbe, 0xbf

        len = byte & 31

        str = buffer.byteslice(cursor, len)
        cursor += len
        str
      # fixmap
      when 0x80, 0x81, 0x82, 0x83, 0x84, 0x85, 0x86, 0x87, 0x88, 0x89, 0x8a, 0x8b, 0x8c, 0x8d, 0x8e, 0x8f
        len = byte & 15
        i = 0
        map = Hash.new(capacity: len)

        while i < len
          key = read(buffer, cursor) { |pos| cursor = pos }
          map[key] = read(buffer, cursor) { |pos| cursor = pos }

          i += 1
        end

        map
      # fixarray
      when 0x90, 0x91, 0x92, 0x93, 0x94, 0x95, 0x96, 0x97, 0x98, 0x99, 0x9a, 0x9b, 0x9c, 0x9d, 0x9e, 0x9f
        len = byte & 15
        i = 0
        array = Array.new(len)

        while i < len
          array[i] = read(buffer, cursor) { |pos| cursor = pos }

          i += 1
        end

        array
      # ext 8
      when 0xc7
        len = buffer.getbyte(cursor)
        type = buffer.getbyte(cursor + 1)

        ext = @registry[type].call(self, buffer, cursor + 2, len)
        cursor += (len + 2)
        ext
      # uint 16
      when 0xcd
        num = (buffer.getbyte(cursor) << 8) + buffer.getbyte(cursor + 1)
        cursor += 2
        num
      # uint 32
      when 0xce
        num = (((((buffer.getbyte(cursor) << 8) + buffer.getbyte(cursor + 1)) << 8) + buffer.getbyte(cursor + 2)) << 8) + buffer.getbyte(cursor + 3)
        cursor += 4
        num
      # str 8
      when 0xd9
        len = buffer.getbyte(cursor)
        cursor += 1

        str = buffer.byteslice(cursor, len)
        cursor += len
        str
      # str 16
      when 0xda
        len = (buffer.getbyte(cursor) << 8) + buffer.getbyte(cursor + 1)
        cursor += 2

        str = buffer.byteslice(cursor, len)
        cursor += len
        str
      # map 16
      when 0xde
        len = (buffer.getbyte(cursor) << 8) + buffer.getbyte(cursor + 1)
        cursor += 2
        i = 0
        map = Hash.new(capacity: len)

        while i < len
          key = read(buffer, cursor) { |pos| cursor = pos }
          map[key] = read(buffer, cursor) { |pos| cursor = pos }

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
      yield cursor
      value
    end

    DEFAULT_REGISTRY = 128.times.map do |i|
      ->(_, _, _, _) { raise "Unknown type '#{i}'!" }
    end.freeze
    private_constant :DEFAULT_REGISTRY
  end

  DEFAULT = Coder.new.freeze
end
