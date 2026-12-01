# frozen_string_literal: true

module DaemonsPeople
  # A picture as it is kept: a PNG or a JPEG, small, with nothing in it but the picture. Where and when a photo was
  # taken (EXIF), comments, text and anything after the picture's end are left out here, whatever the browser did or
  # did not do first. Nothing is decoded: the file's own parts are walked and the picture's are kept.
  #
  # Plain Ruby, no Rails: test/image_clean_test.rb runs it alone.
  module ImageClean
    Clean = Struct.new(:type, :bytes, :width, :height)

    MAX_SIDE = 1024
    PNG_MAGIC = "\x89PNG\r\n\x1A\n".b
    # what draws the picture, and what says how its colours are to be read
    PNG_KEEP = %w[IHDR PLTE IDAT IEND tRNS gAMA cHRM sRGB sBIT bKGD pHYs].freeze
    JPEG_START = "\xFF\xD8\xFF".b
    JPEG_END = "\xFF\xD9".b
    # start-of-frame markers: the ones that carry the picture's size
    JPEG_FRAMES = ((0xC0..0xCF).to_a - [0xC4, 0xC8, 0xCC]).freeze
    # APP1 to APP13 and APP15 (EXIF, XMP, ICC, Photoshop, maker's notes) and comments
    JPEG_DROP = ((0xE1..0xED).to_a + [0xEF, 0xFE]).freeze
    # inside a scan: the next marker that is not a stuffed byte, a restart or a fill byte
    JPEG_NEXT_MARKER = /\xFF[^\x00\xD0-\xD7\xFF]/n.freeze

    module_function

    # A Clean, or nil when +raw+ is not a PNG or JPEG this will keep.
    def clean(raw)
      raw = raw.to_s.b
      out =
        if raw.start_with?(PNG_MAGIC) then png(raw)
        elsif raw.start_with?(JPEG_START) then jpeg(raw)
        end
      return nil unless out && out.width.between?(1, MAX_SIDE) && out.height.between?(1, MAX_SIDE)

      out
    end

    def png(raw)
      pos = 8
      out = PNG_MAGIC.dup
      width = height = nil
      ended = false
      while pos + 12 <= raw.bytesize
        length = raw.byteslice(pos, 4).unpack1('N')
        type = raw.byteslice(pos + 4, 4)
        whole = length + 12
        return nil if pos + whole > raw.bytesize

        if pos == 8
          return nil unless type == 'IHDR' && length == 13

          width, height = raw.byteslice(pos + 8, 8).unpack('NN')
        end
        out << raw.byteslice(pos, whole) if PNG_KEEP.include?(type)
        pos += whole
        if type == 'IEND'
          ended = true
          break
        end
      end
      return nil unless width && ended

      Clean.new('image/png', out, width, height)
    end

    def jpeg(raw)
      pos = 2
      out = "\xFF\xD8".b
      width = height = nil
      scanned = false
      loop do
        return nil if pos + 2 > raw.bytesize || raw.getbyte(pos) != 0xFF

        marker = raw.getbyte(pos + 1)
        if marker == 0xFF # a fill byte before a marker
          pos += 1
          next
        end
        if marker == 0xD9
          out << JPEG_END
          break
        end
        if marker == 0x01 || (0xD0..0xD7).cover?(marker) # markers that stand alone
          out << raw.byteslice(pos, 2)
          pos += 2
          next
        end
        return nil if marker.zero? || marker == 0xD8 || pos + 4 > raw.bytesize

        length = raw.byteslice(pos + 2, 2).unpack1('n')
        return nil if length < 2 || pos + 2 + length > raw.bytesize

        part = raw.byteslice(pos, 2 + length)
        height, width = part.byteslice(5, 4).unpack('nn') if JPEG_FRAMES.include?(marker) && length >= 7
        out << part unless drop_jpeg_part?(marker, part)
        pos += 2 + length
        next unless marker == 0xDA

        # the picture itself follows a start of scan, up to the next marker
        scanned = true
        following = raw.index(JPEG_NEXT_MARKER, pos)
        return nil unless following

        out << raw.byteslice(pos, following - pos)
        pos = following
      end
      return nil unless width && scanned

      Clean.new('image/jpeg', out, width, height)
    end

    # APP0 is kept only as the plain JFIF header (its own thumbnail, JFXX, is not the picture).
    def drop_jpeg_part?(marker, part)
      return true if JPEG_DROP.include?(marker)
      return part.byteslice(4, 5) != "JFIF\x00".b if marker == 0xE0

      false
    end
  end
end
