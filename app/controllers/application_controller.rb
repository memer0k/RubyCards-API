class ApplicationController < ActionController::API
  private

  attr_reader :current_user

  def authenticate_user!
    authorization = request.headers["Authorization"].to_s
    match = authorization.match(/\ABearer\s+(\S+)\z/i)

    @current_user = User.find_by(
      auth_token: match[1]
    ) if match

    unless current_user
      render json: {
        error: "Необходима авторизация"
      }, status: :unauthorized
    end
  end
end