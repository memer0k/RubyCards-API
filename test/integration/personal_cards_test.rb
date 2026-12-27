require "test_helper"

class PersonalCardsTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      name: "Owner",
      email: "owner@example.com",
      password: "password123"
    )

    @other_user = User.create!(
      name: "Other User",
      email: "other@example.com",
      password: "password123"
    )

    @card = @user.personal_cards.create!(
      question: "Which methods print data?",
      options: ["puts", "gets", "print"],
      correct_options: [0, 2],
      explanation: "puts and print output data."
    )
  end

  # Создание карточки
  test "user creates personal card" do
    assert_difference "PersonalCard.count", 1 do
      post "/personal_cards",
        params: {
          personal_card: {
            question: "What is Ruby?",
            options: ["Programming language", "Database"],
            correct_options: [0],
            explanation: "Ruby is a programming language."
          }
        },
        headers: auth_headers(@user),
        as: :json
    end

    assert_response :created

    card = PersonalCard.find(json["id"])

    assert_equal @user.id, card.user_id
  end

  # Получение только своих карточек
  test "user sees only own cards" do
    get "/personal_cards",
      headers: auth_headers(@user)

    assert_response :ok
    assert_equal [@card.id], json.map { |card| card["id"] }

    get "/personal_cards",
      headers: auth_headers(@other_user)

    assert_response :ok
    assert_empty json
  end

  # Редактирование карточки
  test "user updates own card" do
    patch "/personal_cards/#{@card.id}",
      params: {
        personal_card: {
          question: "Updated question"
        }
      },
      headers: auth_headers(@user),
      as: :json

    assert_response :ok

    assert_equal "Updated question", @card.reload.question
  end

  # Удаление карточки
  test "user deletes own card" do
    assert_difference "PersonalCard.count", -1 do
      delete "/personal_cards/#{@card.id}",
        headers: auth_headers(@user)
    end

    assert_response :no_content
  end

  # Защита чужих карточек
  test "user cannot access someone elses card" do
    get "/personal_cards/#{@card.id}",
      headers: auth_headers(@other_user)

    assert_response :not_found

    patch "/personal_cards/#{@card.id}",
      params: {
        personal_card: {
          question: "Changed question"
        }
      },
      headers: auth_headers(@other_user),
      as: :json

    assert_response :not_found

    assert_no_difference "PersonalCard.count" do
      delete "/personal_cards/#{@card.id}",
        headers: auth_headers(@other_user)
    end

    assert_response :not_found

    assert_equal "Which methods print data?",
      @card.reload.question
  end

  # Проверка некорректных данных
  test "invalid card is rejected" do
    assert_no_difference "PersonalCard.count" do
      post "/personal_cards",
        params: {
          personal_card: {
            question: "Invalid question",
            options: ["One answer"],
            correct_options: [99],
            explanation: "Invalid data"
          }
        },
        headers: auth_headers(@user),
        as: :json
    end

    assert_response 422
  end

  # Тестирование по собственной карточке
  test "user submits answers to personal card" do
    assert_no_difference "StudyResult.count" do
      post "/personal_cards/#{@card.id}/submit_answer",
        params: { selected_options: [2, 0] },
        headers: auth_headers(@user),
        as: :json
    end

    assert_response :ok
    assert_equal true, json["correct"]

    post "/personal_cards/#{@card.id}/submit_answer",
      params: { selected_options: [0] },
      headers: auth_headers(@user),
      as: :json

    assert_response :ok
    assert_equal false, json["correct"]
  end

  # Проверка авторизации
  test "guest cannot access personal cards" do
    get "/personal_cards"

    assert_response :unauthorized
  end

  private

  def auth_headers(user)
    {
      "Authorization" => "Bearer #{user.auth_token}"
    }
  end

  def json
    JSON.parse(response.body)
  end
end