class LeaderboardChannel < ApplicationCable::Channel
  def subscribed
    stream_from "leaderboard"

    transmit Leaderboard.snapshot
  end

  def unsubscribed
    stop_all_streams
  end
end