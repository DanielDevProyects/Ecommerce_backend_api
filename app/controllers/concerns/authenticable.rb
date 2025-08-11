module Authenticable
  def current_user
    @current_user ||= find_user_token
  end

  def authenticate_admin!
    render json: { error: 'No autorizado' }, status: :unauthorized unless current_user&.admin?
  end

  private

  def find_user_token
    token = request.headers['Authorization']&.split(' ')&.last
    return unless token

    begin
      payload = JWT.decode(token, Rails.application.credentials.secret_key_base, true, algorithm: 'HS256')
      User.find(payload[0]['user_id'])
    rescue JWT::DecodeError
      nil
    end
  end
end