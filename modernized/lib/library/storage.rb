# frozen_string_literal: true

require "yaml"
require "library/catalog"
require "library/checkout_log"

module Library
  class Storage
    attr_reader :path

    def initialize(path)
      @path = path
    end

    def load
      return { catalog: Catalog.new, log: CheckoutLog.new } unless File.exist?(@path)

      data = YAML.safe_load(File.read(@path), permitted_classes: [Symbol], aliases: true) || {}
      normalized = data.transform_keys(&:to_sym)

      {
        catalog: Catalog.from_a(normalized[:books] || []),
        log: CheckoutLog.from_a(normalized[:entries] || [])
      }
    end

    def save(catalog, log)
      File.write(@path, YAML.dump({ books: catalog.to_a, entries: log.to_a }))
      true
    end
  end
end
