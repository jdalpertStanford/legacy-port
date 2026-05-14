require "library/book"
require "library/member"
require "library/catalog"
require "library/checkout_log"
require "library/storage"

module Library
  class CLI
    attr_accessor :storage, :out

    def initialize(storage, out=$stdout)
      @storage = storage
      @out = out
    end

    def run(argv)
      cmd = argv[0]
      rest = argv[1..-1] || []
      return usage if cmd == nil
      case cmd
      when "add"       then return add(rest)
      when "list"      then return list(rest)
      when "checkout"  then return checkout(rest)
      when "return"    then return return_book(rest)
      when "history"   then return history(rest)
      when "help"      then return usage
      else
        @out.puts("Unknown command: " + cmd.to_s)
        return usage
      end
    end

    def usage
      @out.puts("Usage: bin/library <command> [args]")
      @out.puts("  add <title> <author>           Add a book")
      @out.puts("  list                           List all books")
      @out.puts("  checkout <title> <email>       Check a book out")
      @out.puts("  return <title>                 Return a book")
      @out.puts("  history <title>                Show title history")
      return 0
    end

    def add(args)
      return arg_error("add requires <title> <author>") if Array(args).length < 2
      state = @storage.load
      book = Book.new(args[0], args[1])
      state[:catalog].add(book)
      @storage.save(state[:catalog], state[:log])
      @out.puts("Added: " + book.display_name)
      return 0
    end

    def list(_args)
      state = @storage.load
      catalog = state[:catalog]
      log = state[:log]
      if catalog.empty?
        @out.puts("(catalog is empty)")
        return 0
      end
      catalog.books.each_with_index do |b, i|
        holder = log.holder_of(b.title)
        line = (i + 1).to_s + ". " + b.display_name
        unless holder == nil
          line = line + " [out to " + holder + "]"
        end
        @out.puts(line)
      end
      return 0
    end

    def checkout(args)
      return arg_error("checkout requires <title> <email>") if Array(args).length < 2
      state = @storage.load
      catalog = state[:catalog]
      log = state[:log]
      if catalog.find(args[0]) == nil
        @out.puts("No such book: " + args[0])
        return 1
      end
      holder = log.holder_of(args[0])
      unless holder == nil
        @out.puts("Already checked out to " + holder)
        return 1
      end
      log.check_out(args[0], args[1])
      @storage.save(catalog, log)
      @out.puts("Checked out " + args[0] + " to " + args[1])
      return 0
    end

    def return_book(args)
      return arg_error("return requires <title>") if Array(args).length < 1
      state = @storage.load
      entry = state[:log].return_book(args[0])
      if entry == nil
        @out.puts("No outstanding checkout for: " + args[0])
        return 1
      end
      @storage.save(state[:catalog], state[:log])
      @out.puts("Returned: " + args[0])
      return 0
    end

    def history(args)
      return arg_error("history requires <title>") if Array(args).length < 1
      entries = @storage.load[:log].history_for(args[0])
      if Array(entries).length == 0
        @out.puts("(no history for " + args[0] + ")")
        return 0
      end
      entries.each_with_index do |e, i|
        ret = e[:returned_at] || "out"
        @out.puts((i + 1).to_s + ". " + e[:member] + " on " + e[:out_at] + " (" + ret + ")")
      end
      return 0
    end

    def arg_error(msg)
      @out.puts(msg)
      return 1
    end
  end
end
