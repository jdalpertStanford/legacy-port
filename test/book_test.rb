require "test_helper"

class BookTest < Minitest::Test
  def test_display_name
    b = Library::Book.new("1984", "Orwell")
    assert_equal "1984 by Orwell", b.display_name
  end

  def test_to_h_and_from_h_roundtrip
    b = Library::Book.new("Dune", "Herbert", "9780441172719")
    h = b.to_h
    assert_equal "Dune", h[:title]
    b2 = Library::Book.from_h(h)
    assert_equal b, b2
    assert_equal "9780441172719", b2.isbn
  end
end
