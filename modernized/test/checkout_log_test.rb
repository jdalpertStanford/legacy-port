# frozen_string_literal: true

require "test_helper"

class CheckoutLogTest < Minitest::Test
  def test_checkout_and_return_cycle
    log = Library::CheckoutLog.new
    log.check_out(title: "1984", member_email: "alice@example.com")
    assert_equal "alice@example.com", log.holder_of("1984")
    assert_equal ["1984"], log.outstanding

    log.return_book("1984")
    assert_nil log.holder_of("1984")
    assert_empty log.outstanding
  end

  def test_history_for_title
    log = Library::CheckoutLog.new
    log.check_out(title: "Dune", member_email: "a@x.com")
    log.return_book("Dune")
    log.check_out(title: "Dune", member_email: "b@x.com")

    history = log.history_for("Dune")
    assert_equal 2, history.length
    assert_equal "a@x.com", history[0][:member]
  end
end
