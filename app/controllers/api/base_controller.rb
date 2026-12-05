module Api
  class BaseController < ActionController::API
    include ActionController::HttpAuthentication::Token::ControllerMethods

    before_action :authenticate_admin!

    rescue_from ActiveRecord::RecordNotFound do
      render json: { errors: ["Not found"] }, status: :not_found
    end

    rescue_from ActionController::ParameterMissing do |e|
      render json: { errors: [e.message] }, status: :bad_request
    end

    private

    attr_reader :current_user

    def authenticate_admin!
      token = authenticate_with_http_token { |plaintext, _| ApiToken.authenticate(plaintext) }
      if token.nil?
        request_http_token_authentication
        response.body = JSON.generate(errors: ["Send a valid API token: Authorization: Bearer <token>"])
        response.content_type = "application/json"
      elsif !token.user.admin?
        render json: { errors: ["Only admins can use the API."] }, status: :forbidden
      else
        token.touch(:last_used_at)
        @current_user = token.user
      end
    end

    def render_errors(record)
      render json: { errors: record.errors.full_messages }, status: :unprocessable_content
    end
  end
end
