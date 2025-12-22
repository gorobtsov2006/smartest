class Round < ApplicationRecord
  belongs_to :game
  belongs_to :player
  belongs_to :category

  def start!
    update(started_at: Time.now)
  end
end