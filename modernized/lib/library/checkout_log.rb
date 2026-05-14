# frozen_string_literal: true

module Library
  class CheckoutLog
    attr_reader :entries

    def initialize(entries: [])
      @entries = entries
    end

    def check_out(title:, member_email:, at: nil)
      entry = {
        title:,
        member: member_email,
        out_at: at || Time.now.strftime("%Y-%m-%d"),
        returned_at: nil
      }
      @entries = @entries + [entry]
      entry
    end

    def return_book(title)
      index = @entries.index { |e| e[:title] == title && e[:returned_at].nil? }
      return nil unless index

      updated = @entries[index].merge(returned_at: Time.now.strftime("%Y-%m-%d"))
      @entries = @entries.take(index) + [updated] + @entries.drop(index + 1)
      updated
    end

    def outstanding
      @entries.filter_map { |e| e[:title] if e[:returned_at].nil? }
    end

    def holder_of(title)
      match = @entries.find { |e| e[:title] == title && e[:returned_at].nil? }
      match&.dig(:member)
    end

    def history_for(title)
      @entries.select { |e| e[:title] == title }
    end

    def count_by_member = @entries.map { |e| e[:member] }.tally

    def to_a = @entries.map(&:dup)

    def self.from_a(arr)
      entries = arr.map do |hash|
        symbolized = hash.transform_keys(&:to_sym)
        {
          title: symbolized[:title],
          member: symbolized[:member],
          out_at: symbolized[:out_at],
          returned_at: symbolized[:returned_at]
        }
      end
      new(entries:)
    end
  end
end
