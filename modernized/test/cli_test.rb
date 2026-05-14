# frozen_string_literal: true

require "test_helper"
require "stringio"

class CLITest < Minitest::Test
  def setup
    @dir = Dir.mktmpdir
    @path = File.join(@dir, "cli.tmp.yml")
    @storage = Library::Storage.new(@path)
    @out = StringIO.new
    @cli = Library::CLI.new(storage: @storage, out: @out)
  end

  def teardown
    FileUtils.remove_entry(@dir) if @dir && File.exist?(@dir)
  end

  def test_add_then_list_reports_book
    assert_equal 0, @cli.run(["add", "1984", "Orwell"])
    @out.truncate(0)
    @out.rewind
    @cli.run(["list"])
    assert_match(/1984 by Orwell/, @out.string)
  end

  def test_checkout_then_return_flow
    @cli.run(["add", "Dune", "Herbert"])
    @out.truncate(0)
    @out.rewind
    assert_equal 0, @cli.run(["checkout", "Dune", "alice@example.com"])
    assert_match(/Checked out Dune to alice/, @out.string)

    @out.truncate(0)
    @out.rewind
    assert_equal 0, @cli.run(["return", "Dune"])
    assert_match(/Returned: Dune/, @out.string)
  end
end
