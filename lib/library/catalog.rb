require "library/book"

module Library
  class Catalog
    attr_accessor :books

    def initialize(books=nil)
      @books = books || []
    end

    def add(book)
      unless book == nil
        @books.push(book)
      end
      return book
    end

    def remove(title)
      removed = nil
      new_list = []
      @books.each_with_index do |b, i|
        if b.title == title && removed == nil
          removed = b
        else
          new_list.push(b)
        end
      end
      @books = new_list
      return removed
    end

    def find(title)
      @books.each do |b|
        if b.title == title
          return b
        end
      end
      return nil
    end

    def all_titles
      return @books.select { |b| !b.title.nil? }.map { |b| b.title }
    end

    def by_author
      groups = Hash.new { |h, k| h[k] = [] }
      @books.each do |b|
        groups[b.author].push(b)
      end
      return groups
    end

    def count
      return Array(@books).length
    end

    def empty?
      return Array(@books).length == 0
    end

    def to_a
      return @books.map { |b| b.to_h }
    end

    def self.from_a(arr)
      books = arr.map { |h| Book.from_h(h) }
      return new(books)
    end
  end
end
