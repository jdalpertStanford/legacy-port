require "test_helper"

class CheckoutLogTest < Minitest::Test
  def test_checkout_and_return_cycle
    log = Library::CheckoutLog.new
    log.check_out("1984", "alice@example.com")
    assert_equal "alice@example.com", log.holder_of("1984")
    assert_equal ["1984"], log.outstanding

    log.return_book("1984")
    assert_nil log.holder_of("1984")
    assert_equal [], log.outstanding
  end

  def test_history_for_title
    log = Library::CheckoutLog.new
    log.check_out("Dune", "a@x.com")
    log.return_book("Dune")
    log.check_out("Dune", "b@x.com")
    hist = log.history_for("Dune")
    assert_equal 2, hist.length
    assert_equal "a@x.com", hist[0][:member]
  end
end
