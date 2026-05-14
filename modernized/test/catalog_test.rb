# frozen_string_literal: true

require "test_helper"

class CatalogTest < Minitest::Test
  def setup
    @catalog = Library::Catalog.new
    @catalog.add(Library::Book.new(title: "1984", author: "Orwell", isbn: nil))
    @catalog.add(Library::Book.new(title: "Animal Farm", author: "Orwell", isbn: nil))
    @catalog.add(Library::Book.new(title: "Dune", author: "Herbert", isbn: nil))
  end

  def test_count_and_find
    assert_equal 3, @catalog.count
    assert_equal "Orwell", @catalog.find("1984").author
    assert_nil @catalog.find("Missing")
  end

  def test_remove
    removed = @catalog.remove("Dune")
    assert_equal "Dune", removed.title
    assert_equal 2, @catalog.count
    assert_nil @catalog.find("Dune")
  end

  def test_by_author_groups_correctly
    groups = @catalog.by_author
    assert_equal 2, groups["Orwell"].length
    assert_equal 1, groups["Herbert"].length
  end

  def test_all_titles
    assert_equal ["1984", "Animal Farm", "Dune"], @catalog.all_titles
  end
end
