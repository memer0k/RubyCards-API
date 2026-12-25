require "test_helper"

class LearningFlowTest < ActionDispatch::IntegrationTest
  setup do
    @topic = Topic.create!(
      name: "Integration Ruby",
      description: "Тема для интеграционных тестов"
    )

    @card = @topic.cards.create!(
      question: "Какие методы выводят данные?",
      options: ["puts", "gets", "print", "input"],
      correct_options: [0, 2],
      explanation: "puts и print выводят данные."
    )
  end

  # Основной сценарий пользователя
  test "user completes learning happy path" do
    token = register_user("happy@example.com")

    # Авторизация
    post "/login", params: {
      email: "happy@example.com",
      password: "password123"
    }, as: :json

    assert_response :ok
    assert_equal token, json["auth_token"]

    # Получение учебных тем
    get "/topics"

    assert_response :ok
    assert json.any? { |topic| topic["id"] == @topic.id }

    # Получение карточек темы
    get "/topics/#{@topic.id}/cards"

    assert_response :ok
    assert_equal @card.id, json.first["id"]

    # Просмотр ответа на карточку
    get "/cards/#{@card.id}/answer"

    assert_response :ok
    assert_equal [0, 2], json["correct_options"]

    # Отправка правильного ответа
    assert_difference "StudyResult.count", 1 do
      post "/cards/#{@card.id}/submit_answer",
        params: { selected_options: [2, 0] },
        headers: auth_headers(token),
        as: :json
    end

    assert_response :created
    assert_equal true, json["correct"]

    # Проверка прогресса
    get "/progress", headers: auth_headers(token)

    assert_response :ok
    assert_equal 1, json["learned_cards"]
    assert_equal 1, json["total_answers"]
    assert_equal 1, json["correct_answers"]
    assert_equal 100, json["accuracy"]

    topic_progress = json["topics"].find do |topic|
      topic["id"] == @topic.id
    end

    assert_equal 100, topic_progress["progress"]
  end

  # Пользователь выбирает не все правильные ответы
  test "user submits incomplete answer" do
    token = register_user("wrong@example.com")

    post "/cards/#{@card.id}/submit_answer",
      params: { selected_options: [0] },
      headers: auth_headers(token),
      as: :json

    assert_response :created
    assert_equal false, json["correct"]

    get "/progress", headers: auth_headers(token)

    assert_response :ok
    assert_equal 1, json["total_answers"]
    assert_equal 0, json["learned_cards"]
    assert_equal 0, json["correct_answers"]
  end

  # Неавторизованный пользователь
  test "guest cannot submit answers or access progress" do
    assert_no_difference "StudyResult.count" do
      post "/cards/#{@card.id}/submit_answer",
        params: { selected_options: [0, 2] },
        as: :json
    end

    assert_response :unauthorized

    get "/progress"

    assert_response :unauthorized
  end

  # Некорректный индекс ответа
  test "invalid answer indexes are rejected" do
    token = register_user("invalid@example.com")

    assert_no_difference "StudyResult.count" do
      post "/cards/#{@card.id}/submit_answer",
        params: { selected_options: [99] },
        headers: auth_headers(token),
        as: :json
    end

    assert_response 422
  end

  # Прогресс пользователей хранится отдельно
  test "users have independent learning progress" do
    first_token = register_user("first@example.com")
    second_token = register_user("second@example.com")

    post "/cards/#{@card.id}/submit_answer",
      params: { selected_options: [0, 2] },
      headers: auth_headers(first_token),
      as: :json

    assert_response :created

    get "/progress", headers: auth_headers(first_token)

    assert_response :ok
    assert_equal 1, json["learned_cards"]

    get "/progress", headers: auth_headers(second_token)

    assert_response :ok
    assert_equal 0, json["learned_cards"]
    assert_equal 0, json["total_answers"]
  end

  private

  # Регистрация пользователя для тестирования
  def register_user(email)
    post "/register", params: {
      user: {
        name: "Test User",
        email: email,
        password: "password123"
      }
    }, as: :json

    assert_response :created
    json.fetch("auth_token")
  end

  # Формирование заголовка авторизации
  def auth_headers(token)
    {
      "Authorization" => "Bearer #{token}"
    }
  end

  # Преобразование ответа сервера в Ruby-хэш или массив
  def json
    JSON.parse(response.body)
  end
end