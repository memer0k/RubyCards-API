class StudyResult < ApplicationRecord
  belongs_to :user
  belongs_to :card

  validates :selected_option,
            numericality: { only_integer: true }

  validates :correct,
            inclusion: { in: [true, false] }

  validate :validate_selected_option

  before_validation :evaluate_answer

  private

  def validate_selected_option
    unless card&.valid_option_index?(selected_option)
      errors.add(:selected_option, "is out of range")
    end
  end

  def evaluate_answer
    self.correct = card&.correct_answer?(selected_option)
  end
end