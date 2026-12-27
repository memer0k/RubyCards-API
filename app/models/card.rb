class Card < ApplicationRecord
  belongs_to :topic

  has_many :study_results, dependent: :destroy
  has_many :favorites, dependent: :destroy

  validates :question, :explanation, presence: true
  validates :question, uniqueness: { scope: :topic_id }

  validate :validate_options
  validate :validate_correct_options

  def valid_option_index?(index)
    options.is_a?(Array) &&
      index.is_a?(Integer) &&
      index.in?(0...options.length)
  end

  def valid_selection?(indexes)
    indexes.is_a?(Array) &&
      indexes.any? &&
      indexes.uniq == indexes &&
      indexes.all? { |index| valid_option_index?(index) }
  end

  def correct_answers
    return [] unless valid_selection?(correct_options)

    correct_options.map { |index| options[index] }
  end

  def correct_answer?(selected_options)
    valid_selection?(selected_options) &&
      valid_selection?(correct_options) &&
      selected_options.sort == correct_options.sort
  end

  private

  def validate_options
    unless options.is_a?(Array) &&
           options.length >= 2 &&
           options.all? { |option| option.is_a?(String) && option.present? }

      errors.add(
        :options,
        "must contain at least two answers"
      )
    end
  end

  def validate_correct_options
    unless valid_selection?(correct_options)

      errors.add(
        :correct_options,
        "contains invalid indexes"
      )
    end
  end
end