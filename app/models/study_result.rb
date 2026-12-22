class StudyResult < ApplicationRecord
  belongs_to :user
  belongs_to :card

  validates :selected_option, inclusion: { in: 0..2 }
  validates :correct, inclusion: { in: [true, false] }

  before_validation :evaluate_answer

  private

  def evaluate_answer
    self.correct = card&.correct_answer?(selected_option)
  end
end
