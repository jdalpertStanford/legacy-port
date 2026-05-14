# frozen_string_literal: true

module Library
  Book = Data.define(:title, :author, :isbn) do
    def self.from_h(hash)
      symbolized = hash.transform_keys(&:to_sym)
      new(title: symbolized[:title], author: symbolized[:author], isbn: symbolized[:isbn])
    end

    def to_h
      { title:, author:, isbn: }
    end

    def display_name = "#{title} by #{author}"
  end
end
