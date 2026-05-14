# frozen_string_literal: true

require "library/book"
require "library/member"
require "library/catalog"
require "library/checkout_log"
require "library/storage"

module Library
  class CLI
    COMMANDS = %w[add list checkout return history help].freeze

    def initialize(storage:, out: $stdout)
      @storage = storage
      @out = out
    end

    def run(argv)
      cmd, *rest = argv
      return usage if cmd.nil?

      case cmd
      when "add"       then add(rest)
      when "list"      then list
      when "checkout"  then checkout(rest)
      when "return"    then return_book(rest)
      when "history"   then history(rest)
      when "help"      then usage
      else
        @out.puts("Unknown command: #{cmd}")
        usage
      end
    end

    private

    def usage
      @out.puts <<~USAGE
        Usage: bin/library <command> [args]
          add <title> <author>           Add a book
          list                           List all books
          checkout <title> <email>       Check a book out
          return <title>                 Return a book
          history <title>                Show title history
      USAGE
      0
    end

    def add(args)
      return arg_error("add requires <title> <author>") if args.size < 2

      state = @storage.load
      book = Book.new(title: args[0], author: args[1], isbn: nil)
      state[:catalog].add(book)
      @storage.save(state[:catalog], state[:log])
      @out.puts("Added: #{book.display_name}")
      0
    end

    def list
      state = @storage.load
      catalog = state[:catalog]
      log = state[:log]

      if catalog.empty?
        @out.puts("(catalog is empty)")
        return 0
      end

      catalog.books.each_with_index do |book, i|
        holder = log.holder_of(book.title)
        line = "#{i + 1}. #{book.display_name}"
        line += " [out to #{holder}]" if holder
        @out.puts(line)
      end
      0
    end

    def checkout(args)
      return arg_error("checkout requires <title> <email>") if args.size < 2

      title, email = args
      state = @storage.load
      catalog = state[:catalog]
      log = state[:log]

      return fail_msg("No such book: #{title}") unless catalog.find(title)

      if (holder = log.holder_of(title))
        return fail_msg("Already checked out to #{holder}")
      end

      log.check_out(title:, member_email: email)
      @storage.save(catalog, log)
      @out.puts("Checked out #{title} to #{email}")
      0
    end

    def return_book(args)
      return arg_error("return requires <title>") if args.size < 1

      state = @storage.load
      entry = state[:log].return_book(args[0])
      return fail_msg("No outstanding checkout for: #{args[0]}") unless entry

      @storage.save(state[:catalog], state[:log])
      @out.puts("Returned: #{args[0]}")
      0
    end

    def history(args)
      return arg_error("history requires <title>") if args.size < 1

      entries = @storage.load[:log].history_for(args[0])
      if entries.empty?
        @out.puts("(no history for #{args[0]})")
        return 0
      end

      entries.each_with_index do |entry, i|
        status = entry[:returned_at] || "out"
        @out.puts("#{i + 1}. #{entry[:member]} on #{entry[:out_at]} (#{status})")
      end
      0
    end

    def arg_error(message)
      @out.puts(message)
      1
    end

    def fail_msg(message)
      @out.puts(message)
      1
    end
  end
end
