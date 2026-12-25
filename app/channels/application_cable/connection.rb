module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      authorization = request.headers["Authorization"].to_s
      match = authorization.match(/\ABearer\s+(\S+)\z/i)

      user = User.find_by(auth_token: match[1]) if match

      if user
        self.current_user = user
      else
        reject_unauthorized_connection
      end
    end
  end
end