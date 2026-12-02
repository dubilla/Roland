class ApplicationController < ActionController::Base
  # Prevent CSRF attacks by raising an exception.
  # For APIs, you may want to use :null_session instead.
  protect_from_forgery with: :exception

  before_action :authenticate_user!

  private

  def require_admin!
    redirect_to groups_path, alert: "Only admins can do that." unless current_user.admin?
  end
end
