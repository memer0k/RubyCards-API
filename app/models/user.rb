class User < ApplicationRecord
  has_secure_password

  has_many :study_results, dependent: :destroy
  has_many :personal_cards, dependent: :destroy

  has_many :favorites, dependent: :destroy

  has_many :favorite_cards,
           through: :favorites,
           source: :card

  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false }

  validates :name, presence: true

  before_create :generate_auth_token

  def progress_for(topic)
    total_cards = topic.cards.count

    return 0 if total_cards.zero?

    learned_cards = study_results
      .joins(:card)
      .where(
        correct: true,
        cards: { topic_id: topic.id }
      )
      .distinct
      .count(:card_id)

    (learned_cards * 100.0 / total_cards).round
  end

  private

  def generate_auth_token
    self.auth_token = SecureRandom.hex(20)
  end
end