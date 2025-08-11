class AuthController < ApplicationController
  def login
    user = User.find_by(email: params[:email])

    if user&.authenticate(params[:password])
      if user.admin?
        token = generate_token(user.id)
        render json: { token: token }, status: :ok
      else
        render json: { error: 'No tienes permisos de administrador.' }, status: :unauthorized
      end
    else
      render json: { error: "Email o contraseña incorrectas" }, status: :unauthorized
    end
  end

  private

  def generate_token(user_id)
    payload = { user_id: user_id, exp: 24.hours.from_now.to_i }
    JWT.encode(payload, Rails.application.credentials.secret_key_base, 'HS256')
  end
end
