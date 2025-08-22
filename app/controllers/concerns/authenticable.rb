module Authenticable
  extend ActiveSupport::Concern

  def authenticate_admin!
    token = request.headers['Authorization']&.split(' ')&.last

    if token.present?
      begin
        
        decoded_token = JWT.decode(token, Rails.application.credentials.secret_key_base, true, { algorithm: 'HS256' })

        # Extract user ID from the decoded token
        user_id = decoded_token[0]['user_id']
        @current_user = User.find_by(id: user_id)

        # Check if the user exists and if they are an admin
        unless @current_user&.admin?
          render json: { error: 'No tienes permisos para realizar esta acción.' }, status: :unauthorized
        end

      rescue JWT::ExpiredSignature
        render json: { error: 'Token expirado. Por favor, inicia sesión de nuevo.' }, status: :unauthorized
      rescue JWT::DecodeError
        render json: { error: 'Token no válido.' }, status: :unauthorized
      end
    else
      render json: { error: 'Se requiere un token de autenticación.' }, status: :unauthorized
    end
  end
end