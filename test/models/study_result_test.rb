require "test_helper"

class StudyResultTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(
      name: "Student",
      email: "result@example.test",
      password: "password123"
    )

    @topic = Topic.create!(
      name: "Comments",
      description: "Ruby syntax"
    )

    @card = @topic.cards.create!(
      question: "Comment symbol?",
      option_one: "//",
      option_two: "#",
      option_three: "--",
      correct_option: 1,
      explanation: "# starts a comment."
    )
  end

  test "marks a correct answer automatically" do
    result = StudyResult.create!(
      user: @user,
      card: @card,
      selected_option: 1
    )

    assert result.correct
    assert_equal @user, result.user
    assert_equal @card, result.card
  end

  test "marks an incorrect answer automatically" do
    result = StudyResult.create!(
      user: @user,
      card: @card,
      selected_option: 0
    )

    refute result.correct
  end

  test "rejects an unavailable answer option" do
    result = StudyResult.new(
      user: @user,
      card: @card,
      selected_option: 5
    )

    refute result.valid?
    assert result.errors[:selected_option].any?
  end
end
