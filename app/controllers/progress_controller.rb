class ProgressController < ApplicationController
  before_action :authenticate_user!

  def index
    results = current_user.study_results

    total_cards = Card.count
    total_answers = results.count
    correct_answers = results.where(correct: true).count

    learned_cards = results
      .where(correct: true)
      .distinct
      .count(:card_id)

    accuracy = if total_answers.zero?
      0
    else
      (correct_answers * 100.0 / total_answers).round
    end

    progress = if total_cards.zero?
      0
    else
      (learned_cards * 100.0 / total_cards).round
    end

    topics = Topic.order(:id).map do |topic|
      {
        id: topic.id,
        name: topic.name,
        total_cards: topic.cards.count,
        progress: current_user.progress_for(topic)
      }
    end

    render json: {
      total_cards: total_cards,
      learned_cards: learned_cards,
      total_answers: total_answers,
      correct_answers: correct_answers,
      accuracy: accuracy,
      progress: progress,
      topics: topics
    }
  end
end