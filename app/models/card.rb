class Card < ApplicationRecord
  belongs_to :topic
  has_many :study_results, dependent: :destroy

  validates :question, :option_one, :option_two, :option_three,
            :explanation, presence: true

  validates :question, uniqueness: { scope: :topic_id }
  validates :correct_option, inclusion: { in: 0..2 }

  def options
    [option_one, option_two, option_three]
  end

  def correct_answer
    return unless correct_option.in?(0..2)

    options[correct_option]
  end

  def correct_answer?(selected_option)
    selected_option.is_a?(Integer) &&
      selected_option.in?(0..2) &&
      selected_option == correct_option
  end
end
