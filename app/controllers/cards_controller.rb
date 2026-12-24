class CardsController < ApplicationController
  def index
    if params[:topic_id].present?
      topic = Topic.find_by(id: params[:topic_id])

      unless topic
        return render json: {
          error: "Тема не найдена"
        }, status: :not_found
      end

      cards = topic.cards.order(:id)
    else
      cards = Card.order(:id)
    end

    render json: cards.as_json(
      only: [:id, :topic_id, :question, :options]
    )
  end

  def answer
    card = Card.find_by(id: params[:id])

    unless card
      return render json: {
        error: "Карточка не найдена"
      }, status: :not_found
    end

    render json: {
      correct_options: card.correct_options,
      correct_answers: card.correct_answers,
      explanation: card.explanation
    }
  end
end