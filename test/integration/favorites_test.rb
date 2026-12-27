require "test_helper"

class FavoritesTest < ActionDispatch::IntegrationTest
  setup do
    @user = User.create!(
      name: "Maxim",
      email: "favorites@example.com",
      password: "password123"
    )

    @other_user = User.create!(
      name: "Alex",
      email: "other_favorites@example.com",
      password: "password123"
    )

    @topic = Topic.create!(
      name: "Ruby Favorites",
      description: "Ruby methods"
    )

    @card = Card.create!(
      topic: @topic,
      question: "Which methods print data?",
      options: ["puts", "gets", "print"],
      correct_options: [0, 2],
      explanation: "puts and print output data."
    )
  end

  test "user can add card to favorites" do
    assert_difference "Favorite.count", 1 do
      post "/favorites/#{@card.id}",
        headers: auth_headers(@user)
    end

    assert_response :ok
    assert @user.favorite_cards.exists?(@card.id)
  end

  test "user cannot add duplicate favorite" do
    @user.favorites.create!(card: @card)

    assert_no_difference "Favorite.count" do
      post "/favorites/#{@card.id}",
        headers: auth_headers(@user)
    end

    assert_response :ok
  end

  test "user can view own favorites" do
    @user.favorites.create!(card: @card)

    get "/favorites",
      headers: auth_headers(@user)

    assert_response :ok

    data = JSON.parse(response.body)

    assert_equal 1, data.size
    assert_equal @card.id, data.first["id"]
  end

  test "user cannot view another user's favorites" do
    @other_user.favorites.create!(card: @card)

    get "/favorites",
      headers: auth_headers(@user)

    assert_response :ok
    assert_empty JSON.parse(response.body)
  end

  test "user can remove favorite" do
    @user.favorites.create!(card: @card)

    assert_difference "Favorite.count", -1 do
      delete "/favorites/#{@card.id}",
        headers: auth_headers(@user)
    end

    assert_response :no_content
  end

  test "user cannot remove another user's favorite" do
    @other_user.favorites.create!(card: @card)

    assert_no_difference "Favorite.count" do
      delete "/favorites/#{@card.id}",
        headers: auth_headers(@user)
    end

    assert_response :no_content
    assert @other_user.favorite_cards.exists?(@card.id)
  end

  test "unauthorized user cannot access favorites" do
    get "/favorites"

    assert_response :unauthorized
  end

  test "user cannot add nonexistent card" do
    missing_id = Card.maximum(:id).to_i + 1

    assert_no_difference "Favorite.count" do
      post "/favorites/#{missing_id}",
        headers: auth_headers(@user)
    end

    assert_response :not_found
  end

  private

  def auth_headers(user)
    {
      "Authorization" => "Bearer #{user.auth_token}"
    }
  end
end