# frozen_string_literal: true

require "library/book"

module Library
  class Catalog
    attr_reader :books

    def initialize(books: [])
      @books = books
    end

    def add(book)
      return nil if book.nil?

      @books = @books + [book]
      book
    end

    def remove(title)
      index = @books.index { |b| b.title == title }
      return nil unless index

      removed = @books[index]
      @books = @books.take(index) + @books.drop(index + 1)
      removed
    end

    def find(title) = @books.find { |b| b.title == title }

    def all_titles = @books.filter_map(&:title)

    def by_author = @books.group_by(&:author)

    def count = @books.size

    def empty? = @books.empty?

    def to_a = @books.map(&:to_h)

    def self.from_a(arr)
      new(books: arr.map { |hash| Book.from_h(hash) })
    end
  end
end
