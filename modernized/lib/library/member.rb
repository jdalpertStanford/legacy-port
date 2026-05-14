# frozen_string_literal: true

module Library
  Member = Data.define(:email, :name, :joined_on) do
    def self.from_h(hash)
      symbolized = hash.transform_keys(&:to_sym)
      new(
        email: symbolized[:email],
        name: symbolized[:name],
        joined_on: symbolized[:joined_on] || Time.now.strftime("%Y-%m-%d")
      )
    end

    def to_h = { email:, name:, joined_on: }

    def label = "#{name} <#{email}>"
  end
end
