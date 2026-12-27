class FavoritesController < ApplicationController
  before_action :authenticate_user!

  def index
    cards = current_user.favorite_cards.order(:id)

    render json: cards.as_json(
      only: [:id, :topic_id, :question, :options]
    )
  end

  def create
    card = Card.find_by(id: params[:card_id])

    unless card
      return render json: {
        error: "Карточка не найдена"
      }, status: :not_found
    end

    current_user.favorites.find_or_create_by!(card: card)

    render json: {
      card_id: card.id,
      favorite: true
    }, status: :ok
  end

  def destroy
    favorite = current_user.favorites.find_by(
      card_id: params[:card_id]
    )

    favorite&.destroy!

    head :no_content
  end
end