# frozen_string_literal: true

require "test_helper"

class BookTest < Minitest::Test
  def test_display_name
    book = Library::Book.new(title: "1984", author: "Orwell", isbn: nil)
    assert_equal "1984 by Orwell", book.display_name
  end

  def test_to_h_and_from_h_roundtrip
    book = Library::Book.new(title: "Dune", author: "Herbert", isbn: "9780441172719")
    hash = book.to_h
    assert_equal "Dune", hash[:title]
    rebuilt = Library::Book.from_h(hash)
    assert_equal book, rebuilt
    assert_equal "9780441172719", rebuilt.isbn
  end
end
