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
      correct_options: [1],
      explanation: "puts outputs a line"
    )
  end

  test "returns the correct answers" do
    assert_equal ["puts"], @card.correct_answers
  end

  test "checks correct and incorrect answers" do
    assert @card.correct_answer?([1])
    refute @card.correct_answer?([0])
    refute @card.correct_answer?([3])
  end

  test "rejects an invalid correct option" do
    @card.correct_options = [3]
    refute @card.valid?
  end

  test "supports different numbers of options" do
    @card.options = ["gets", "print", "input", "puts"]
    @card.correct_options = [3]

    assert @card.valid?
    assert @card.correct_answer?([3])
    assert_equal ["puts"], @card.correct_answers
  end

  test "requires at least two options" do
    @card.options = ["puts"]

    refute @card.valid?
    assert @card.errors[:options].any?
  end

  test "checks multiple correct answers" do
    @card.update!(
      options: ["puts", "gets", "print", "input"],
      correct_options: [0, 2]
    )

    assert @card.correct_answer?([0, 2])
    assert @card.correct_answer?([2, 0])

    refute @card.correct_answer?([0])
    refute @card.correct_answer?([0, 1, 2])

    assert_equal ["puts", "print"], @card.correct_answers
  end

  test "rejects duplicate and empty correct answers" do
    @card.correct_options = [1, 1]
    refute @card.valid?

    @card.correct_options = []
    refute @card.valid?
  end
end