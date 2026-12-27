class MistakesController < ApplicationController
  before_action :authenticate_user!

  def index
    mistakes = StudyResult.mistakes_for(current_user)

    cards = Card
      .where(id: mistakes.select(:card_id))
      .order(:id)

    render json: cards.as_json(
      only: [:id, :topic_id, :question, :options]
    )
  end
end