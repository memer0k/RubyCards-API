class Card < ApplicationRecord
  belongs_to :topic
  has_many :study_results, dependent: :destroy

  validates :question, :explanation, presence: true

  validates :question,
            uniqueness: { scope: :topic_id }

  validates :correct_option,
            numericality: { only_integer: true }

  validate :validate_options
  validate :validate_correct_option

  def valid_option_index?(index)
    options.is_a?(Array) &&
      index.is_a?(Integer) &&
      index.in?(0...options.length)
  end

  def correct_answer
    return unless valid_option_index?(correct_option)

    options[correct_option]
  end

  def correct_answer?(selected_option)
    valid_option_index?(selected_option) &&
      selected_option == correct_option
  end

  private

  def validate_options
    unless options.is_a?(Array) &&
           options.length >= 2 &&
           options.all? { |option|
             option.is_a?(String) && option.present?
           }
      errors.add(:options, "must contain at least two answers")
    end
  end

  def validate_correct_option
    unless valid_option_index?(correct_option)
      errors.add(:correct_option, "is out of range")
    end
  end
end