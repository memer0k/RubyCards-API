class Leaderboard
  def self.snapshot
    total_cards = Card.count

    learned_cards = StudyResult
      .where(correct: true)
      .group(:user_id)
      .distinct
      .count(:card_id)

    users = User.order(:id).map do |user|
      learned = learned_cards.fetch(user.id, 0)

      progress = if total_cards.zero?
        0
      else
        (learned * 100.0 / total_cards).round
      end

      {
        id: user.id,
        name: user.name,
        learned_cards: learned,
        progress: progress
      }
    end

    users.sort_by! do |user|
      [-user[:learned_cards], user[:id]]
    end

    {
      total_cards: total_cards,
      users: users
    }
  end

  def self.broadcast!
    ActionCable.server.broadcast(
      "leaderboard",
      snapshot
    )
  end
end