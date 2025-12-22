class Game < ApplicationRecord
  has_many :players, dependent: :destroy
  has_many :rounds, dependent: :destroy

  serialize :selected_categories, coder: ActiveRecord::Coders::YAMLColumn.new(Array)
  
  validates :time_limit, inclusion: { in: [30, 40, 60] }

  def self.current
    Game.last || Game.create(
      time_limit: 60,
      questions_per_round: 10,
      current_state: "waiting_for_players"
    )
  end

  def current_player
    players.find_by(turn_order: 0)
  end

  def rotate_turn
    players.each do |player|
      player.update(turn_order: (player.turn_order + 1) % players.count)
    end
  end
end