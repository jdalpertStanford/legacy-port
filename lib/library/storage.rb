require "yaml"
require "library/catalog"
require "library/checkout_log"

module Library
  class Storage
    attr_accessor :path

    def initialize(path)
      @path = path
    end

    def load
      unless File.exist?(@path)
        return { :catalog => Catalog.new, :log => CheckoutLog.new }
      end
      raw = File.read(@path)
      data = YAML.load(raw) || {}
      books_arr = data[:books] || data["books"] || []
      entries_arr = data[:entries] || data["entries"] || []
      catalog = Catalog.from_a(books_arr)
      log = CheckoutLog.from_a(entries_arr)
      return { :catalog => catalog, :log => log }
    end

    def save(catalog, log)
      data = { :books => catalog.to_a, :entries => log.to_a }
      File.open(@path, 'w') { |f| f.write(YAML.dump(data)) }
      return true
    end
  end
end
