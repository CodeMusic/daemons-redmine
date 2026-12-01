# frozen_string_literal: true

# Runs alone, with no Rails:  ruby plugins/redmine_daemons_people/test/image_clean_test.rb
require 'minitest/autorun'
require 'zlib'
require_relative '../lib/daemons_people/image_clean'

class ImageCleanTest < Minitest::Test
  Clean = DaemonsPeople::ImageClean

  def chunk(type, data)
    type = type.b
    data = data.b
    [data.bytesize].pack('N') + type + data + [Zlib.crc32(type + data)].pack('N')
  end

  def png(width: 2, height: 2, extra: [])
    row = "\x00".b + ("\xFF\x00\x00".b * width)
    Clean::PNG_MAGIC + chunk('IHDR', [width, height, 8, 2, 0, 0, 0].pack('NNCCCCC')) + extra.join +
      chunk('IDAT', Zlib::Deflate.deflate(row * height)) + chunk('IEND', '')
  end

  def part(marker, data)
    data = data.b
    [0xFF, marker, data.bytesize + 2].pack('CCn') + data
  end

  def jpeg(width: 4, height: 3, extra: [], tail: '')
    "\xFF\xD8".b + part(0xE0, "JFIF\x00\x01\x01\x00\x00\x01\x00\x01\x00\x00".b) + extra.join +
      part(0xDB, "\x00".b + ("\x01".b * 64)) +
      part(0xC0, [8, height, width, 1, 1, 0x11, 0].pack('CnnCCCC')) +
      part(0xC4, "\x00".b + ("\x00".b * 16)) +
      part(0xDA, "\x01\x01\x00\x00\x3F\x00".b) + "\x12\x34\xFF\x00\x56\xFF\xD0\x78".b + "\xFF\xD9".b + tail.b
  end

  def test_a_png_keeps_its_picture_and_loses_its_text_and_exif
    secret = 'GPS 0.0000N 0.0000E'
    dirty = png(extra: [chunk('tEXt', "Comment\x00#{secret}"), chunk('eXIf', secret), chunk('tIME', "\x07\xEA\x0B\x1E\x00\x00\x00")])
    clean = Clean.clean(dirty)
    assert_equal 'image/png', clean.type
    assert_equal [2, 2], [clean.width, clean.height]
    refute_includes clean.bytes, secret
    refute_includes clean.bytes, 'tEXt'
    refute_includes clean.bytes, 'tIME'
    assert_equal png, clean.bytes
  end

  def test_a_clean_png_is_kept_byte_for_byte
    assert_equal png, Clean.clean(png).bytes
  end

  def test_a_jpeg_keeps_its_picture_and_loses_its_exif_comment_and_tail
    secret = 'GPS 0.0000N 0.0000E'
    dirty = jpeg(extra: [part(0xE1, "Exif\x00\x00#{secret}"), part(0xFE, secret), part(0xED, "Photoshop #{secret}")],
                 tail: "hidden after the end #{secret}")
    clean = Clean.clean(dirty)
    assert_equal 'image/jpeg', clean.type
    assert_equal [4, 3], [clean.width, clean.height]
    refute_includes clean.bytes, secret
    assert_equal jpeg, clean.bytes
  end

  def test_a_jpeg_thumbnail_header_is_left_out
    clean = Clean.clean(jpeg(extra: [part(0xE0, "JFXX\x00\x10thumbnail".b)]))
    refute_includes clean.bytes, 'JFXX'
    assert_equal jpeg, clean.bytes
  end

  def test_what_is_not_a_picture_is_refused
    assert_nil Clean.clean('')
    assert_nil Clean.clean('GIF89a' + ('x' * 40))
    assert_nil Clean.clean('<svg xmlns="http://www.w3.org/2000/svg"><script>alert(1)</script></svg>')
    assert_nil Clean.clean(Clean::PNG_MAGIC + 'not a chunk at all')
    assert_nil Clean.clean(png[0, 30])                       # cut short
    assert_nil Clean.clean(jpeg[0, jpeg.bytesize - 2])       # no end
    assert_nil Clean.clean("\xFF\xD8\xFF\xD9".b)             # no picture in it
  end

  def test_a_picture_too_large_on_a_side_is_refused
    assert_nil Clean.clean(png(width: 1025, height: 1))
    assert_nil Clean.clean(jpeg(width: 4, height: 2000))
    refute_nil Clean.clean(jpeg(width: 1024, height: 1024))
  end
end
