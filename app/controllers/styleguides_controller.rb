class StyleguidesController < ApplicationController
  before_action :require_admin!

  ACCENTS = { "clay" => "Clay", "volleyball" => "Volleyball (navy and gold)" }.freeze
  COLOR_GROUPS = %w[Neutrals Status Accent Roles].freeze

  def show
    @accents = ACCENTS
    @token_groups = token_groups
  end

  private

  def token_groups
    root = Rails.root.join("app/assets/stylesheets/tokens.css").read[/:root\s*\{(.*?)\n\}/m, 1]
    root.scan(%r{/\*\s*([^:.*]+)[^*]*\*/|(--[\w-]+):\s*([^;]+);}).each_with_object({}) do |(group, name, value), groups|
      if group
        groups[group.strip] = []
      else
        groups[groups.keys.last] << [name, value.strip]
      end
    end
  end
end
