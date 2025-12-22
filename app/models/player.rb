class Player < ApplicationRecord
  belongs_to :game
  has_many :rounds, dependent: :destroy

  validates :name, presence: true
end