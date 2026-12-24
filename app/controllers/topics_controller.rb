class TopicsController < ApplicationController
  def index
    topics = Topic.order(:id)

    render json: topics.as_json(
      only: [:id, :name, :description]
    )
  end
end