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
      options: ["//", "#", "--"],
      correct_options: [1],
      explanation: "# starts a comment"
    )
  end

  test "marks a correct answer automatically" do
    result = StudyResult.create!(
      user: @user,
      card: @card,
      selected_options: [1]
    )

    assert result.correct
    assert_equal @user, result.user
    assert_equal @card, result.card
  end

  test "marks an incorrect answer automatically" do
    result = StudyResult.create!(
      user: @user,
      card: @card,
      selected_options: [0]
    )

    refute result.correct
  end

  test "rejects an unavailable answer option" do
    result = StudyResult.new(
      user: @user,
      card: @card,
      selected_options: [5]
    )

    refute result.valid?
    assert result.errors[:selected_options].any?
  end

  test "accepts a fourth answer option" do
    @card.update!(
      options: ["//", "--", "*", "#"],
      correct_options: [3]
    )

    result = StudyResult.create!(
      user: @user,
      card: @card,
      selected_options: [3]
    )

    assert result.correct
  end

  test "evaluates multiple selected answers" do
    @card.update!(
      options: ["puts", "gets", "print", "input"],
      correct_options: [0, 2]
    )

    correct_result = StudyResult.create!(
      user: @user,
      card: @card,
      selected_options: [2, 0]
    )

    partial_result = StudyResult.create!(
      user: @user,
      card: @card,
      selected_options: [0]
    )

    extra_result = StudyResult.create!(
      user: @user,
      card: @card,
      selected_options: [0, 1, 2]
    )

    assert correct_result.correct
    refute partial_result.correct
    refute extra_result.correct
  end
end