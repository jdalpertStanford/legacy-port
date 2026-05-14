module Library
  class Member
    attr_accessor :email, :name, :joined_on

    def initialize(email, name, joined_on=nil)
      @email = email
      @name = name
      @joined_on = joined_on || Time.now.strftime("%Y-%m-%d")
    end

    def to_h
      { :email => @email, :name => @name, :joined_on => @joined_on }
    end

    def self.from_h(h)
      return new(h[:email] || h["email"], h[:name] || h["name"], h[:joined_on] || h["joined_on"])
    end

    def label
      return @name + " <" + @email + ">"
    end
  end
end
