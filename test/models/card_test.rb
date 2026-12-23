require "test_helper"

class CardTest < ActiveSupport::TestCase
  setup do
    @topic = Topic.create!(
      name: "Ruby",
      description: "Basics"
    )

    @card = @topic.cards.create!(
      question: "What outputs a line?",
      options: ["gets", "puts", "input"],
      correct_option: 1,
      explanation: "puts outputs a line"
    )
  end

  test "returns the correct answer" do
    assert_equal "puts", @card.correct_answer
  end

  test "checks correct and incorrect answers" do
    assert @card.correct_answer?(1)
    refute @card.correct_answer?(0)
    refute @card.correct_answer?(3)
  end

  test "rejects an invalid correct option" do
    @card.correct_option = 3
    refute @card.valid?
  end

  test "supports different numbers of options" do
    @card.options = ["gets", "print", "input", "puts"]
    @card.correct_option = 3

    assert @card.valid?
    assert @card.correct_answer?(3)
    assert_equal "puts", @card.correct_answer
  end

  test "requires at least two options" do
    @card.options = ["puts"]

    refute @card.valid?
    assert @card.errors[:options].any?
  end
end