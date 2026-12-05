class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable

  has_many :group_membership
  has_many :groups, through: :group_memberships
  has_many :entries
  has_many :api_tokens, dependent: :destroy
end
