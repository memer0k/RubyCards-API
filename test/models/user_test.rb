require "test_helper"

class UserTest < ActiveSupport::TestCase
  setup do
    @user = User.create!(
      name: "Student",
      email: "progress@example.test",
      password: "password123"
    )

    @topic = Topic.create!(
      name: "Ruby",
      description: "Basics"
    )
  end

  test "generates an auth token and authenticates the user" do
    assert_equal 40, @user.auth_token.length
    assert @user.authenticate("password123")
    refute @user.authenticate("wrong")
  end

  test "returns zero progress for an empty topic" do
    assert_equal 0, @user.progress_for(@topic)
  end

  test "counts only distinct cards correctly answered by this user in this topic" do
    first_card = create_card(@topic, "Question 1")
    second_card = create_card(@topic, "Question 2")

    2.times do
      @user.study_results.create!(
        card: first_card,
        selected_option: 0
      )
    end

    @user.study_results.create!(
      card: second_card,
      selected_option: 1
    )

    other_user = User.create!(
      name: "Other",
      email: "other-progress@example.test",
      password: "password123"
    )

    other_user.study_results.create!(
      card: second_card,
      selected_option: 0
    )

    other_topic = Topic.create!(
      name: "Rails",
      description: "Web"
    )

    other_card = create_card(other_topic, "Question 3")

    @user.study_results.create!(
      card: other_card,
      selected_option: 0
    )

    assert_equal 50, @user.progress_for(@topic)
    assert_equal 100, @user.progress_for(other_topic)

    @user.study_results.create!(
      card: second_card,
      selected_option: 0
    )

    assert_equal 100, @user.progress_for(@topic)
  end

  private

  def create_card(topic, question)
    topic.cards.create!(
      question: question,
      option_one: "Correct",
      option_two: "Wrong",
      option_three: "Another wrong",
      correct_option: 0,
      explanation: "The first answer is correct."
    )
  end
end
