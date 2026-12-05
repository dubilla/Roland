class ApiToken < ApplicationRecord
  belongs_to :user

  validates :name, presence: true

  attr_reader :plaintext

  before_validation :generate_token, on: :create

  def self.authenticate(plaintext)
    return if plaintext.blank?

    find_by(token_digest: digest(plaintext))
  end

  def self.digest(plaintext)
    Digest::SHA256.hexdigest(plaintext)
  end

  private

  def generate_token
    @plaintext = "roland_#{SecureRandom.base58(32)}"
    self.token_digest = self.class.digest(@plaintext)
  end
end
