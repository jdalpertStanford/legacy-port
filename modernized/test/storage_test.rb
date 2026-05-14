# frozen_string_literal: true

require "test_helper"

class StorageTest < Minitest::Test
  def setup
    @dir = Dir.mktmpdir
    @path = File.join(@dir, "store.tmp.yml")
  end

  def teardown
    FileUtils.remove_entry(@dir) if @dir && File.exist?(@dir)
  end

  def test_save_and_load_roundtrip
    storage = Library::Storage.new(@path)
    catalog = Library::Catalog.new
    catalog.add(Library::Book.new(title: "1984", author: "Orwell", isbn: nil))
    log = Library::CheckoutLog.new
    log.check_out(title: "1984", member_email: "alice@example.com")
    storage.save(catalog, log)

    loaded = storage.load
    assert_equal 1, loaded[:catalog].count
    assert_equal "Orwell", loaded[:catalog].find("1984").author
    assert_equal "alice@example.com", loaded[:log].holder_of("1984")
  end

  def test_load_missing_file_returns_empty_state
    storage = Library::Storage.new(File.join(@dir, "does_not_exist.tmp.yml"))
    state = storage.load
    assert state[:catalog].empty?
    assert_empty state[:log].outstanding
  end
end
