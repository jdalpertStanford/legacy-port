require "test_helper"

class CatalogTest < Minitest::Test
  def setup
    @cat = Library::Catalog.new
    @cat.add(Library::Book.new("1984", "Orwell"))
    @cat.add(Library::Book.new("Animal Farm", "Orwell"))
    @cat.add(Library::Book.new("Dune", "Herbert"))
  end

  def test_count_and_find
    assert_equal 3, @cat.count
    assert_equal "Orwell", @cat.find("1984").author
    assert_nil @cat.find("Missing")
  end

  def test_remove
    removed = @cat.remove("Dune")
    assert_equal "Dune", removed.title
    assert_equal 2, @cat.count
    assert_nil @cat.find("Dune")
  end

  def test_by_author_groups_correctly
    groups = @cat.by_author
    assert_equal 2, groups["Orwell"].length
    assert_equal 1, groups["Herbert"].length
  end

  def test_all_titles
    assert_equal ["1984", "Animal Farm", "Dune"], @cat.all_titles
  end
end
