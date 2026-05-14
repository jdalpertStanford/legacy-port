module Library
  class CheckoutLog
    attr_accessor :entries

    def initialize(entries=nil)
      @entries = entries || []
    end

    def check_out(title, member_email, at=nil)
      at = at || Time.now.strftime("%Y-%m-%d")
      entry = { :title => title, :member => member_email, :out_at => at, :returned_at => nil }
      @entries.push(entry)
      return entry
    end

    def return_book(title)
      idx = nil
      @entries.each_with_index do |e, i|
        if e[:title] == title && e[:returned_at] == nil && idx == nil
          idx = i
        end
      end
      unless idx == nil
        @entries[idx][:returned_at] = Time.now.strftime("%Y-%m-%d")
        return @entries[idx]
      end
      return nil
    end

    def outstanding
      return @entries.select { |e| e[:returned_at] == nil }.map { |e| e[:title] }
    end

    def holder_of(title)
      @entries.each do |e|
        if e[:title] == title && e[:returned_at] == nil
          return e[:member]
        end
      end
      return nil
    end

    def history_for(title)
      results = []
      @entries.each_with_index do |e, i|
        if e[:title] == title
          results.push(e)
        end
      end
      return results
    end

    def count_by_member
      counts = Hash.new { |h, k| h[k] = 0 }
      @entries.each do |e|
        counts[e[:member]] = counts[e[:member]] + 1
      end
      return counts
    end

    def to_a
      return @entries.map { |e| e.dup }
    end

    def self.from_a(arr)
      entries = arr.map do |h|
        {
          :title => h[:title] || h["title"],
          :member => h[:member] || h["member"],
          :out_at => h[:out_at] || h["out_at"],
          :returned_at => h[:returned_at] || h["returned_at"]
        }
      end
      return new(entries)
    end
  end
end
