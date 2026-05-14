module Library
  class Book
    attr_accessor :title, :author, :isbn

    def initialize(title, author, isbn=nil)
      @title = title
      @author = author
      @isbn = isbn
    end

    def to_h
      { :title => @title, :author => @author, :isbn => @isbn }
    end

    def self.from_h(h)
      return new(h[:title] || h["title"], h[:author] || h["author"], h[:isbn] || h["isbn"])
    end

    def display_name
      return @title + " by " + @author
    end

    def ==(other)
      return false unless other.is_a?(Book)
      return @title == other.title && @author == other.author
    end

    def eql?(other)
      return self == other
    end

    def hash
      return [@title, @author].hash
    end
  end
end
