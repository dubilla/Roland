class ApiTokensController < ApplicationController
  before_action :require_admin!

  def index
    @api_tokens = current_user.api_tokens.order(created_at: :desc)
    @api_token = ApiToken.new
  end

  def create
    @api_token = current_user.api_tokens.build(params.expect(api_token: [:name]))
    if @api_token.save
      @new_token = @api_token.plaintext
      @api_token = ApiToken.new
    end
    @api_tokens = current_user.api_tokens.order(created_at: :desc)
    response.headers["Cache-Control"] = "no-store"
    render "index", status: (@new_token ? :created : :unprocessable_content)
  end

  def destroy
    current_user.api_tokens.find(params[:id]).destroy
    redirect_to api_tokens_path, notice: "Token revoked."
  end
end
