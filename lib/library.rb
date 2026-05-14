require "library/book"
require "library/member"
require "library/catalog"
require "library/checkout_log"
require "library/storage"
require "library/cli"

module Library
  DEFAULT_DB = "library.yml"

  def self.run(argv, db_path=nil)
    path = db_path || ENV["LIBRARY_DB"] || DEFAULT_DB
    storage = Storage.new(path)
    cli = CLI.new(storage)
    return cli.run(argv)
  end
end
