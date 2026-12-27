class StudyResult < ApplicationRecord
  belongs_to :user
  belongs_to :card

  validates :correct, inclusion: { in: [true, false] }

  validate :validate_selected_options

  before_validation :evaluate_answer

  after_create_commit :broadcast_leaderboard, if: :correct?

  def self.mistakes_for(user)
    latest_results = where(user: user)
      .group(:card_id)
      .select("MAX(study_results.id)")

    where(user: user)
      .where(id: latest_results)
      .where(correct: false)
  end

  private

  def validate_selected_options
    unless card&.valid_selection?(selected_options)
      errors.add(
        :selected_options,
        "contains invalid indexes"
      )
    end
  end

  def evaluate_answer
    self.correct = card&.correct_answer?(selected_options)
  end

  def broadcast_leaderboard
    Leaderboard.broadcast!
  end
end