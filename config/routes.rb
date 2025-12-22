Rails.application.routes.draw do
  root 'game#index'
  
  get 'settings', to: 'game#settings'
  patch 'settings/update', to: 'game#update_settings', as: 'settings_update'
  
  get 'players/new', to: 'game#new_players', as: 'new_players'
  post 'players', to: 'game#create_players', as: 'players'
  
  get 'player/:id/turn', to: 'game#player_turn', as: 'player_turn'
  post 'player/:id/select_category', to: 'game#select_category', as: 'select_category'
  
  get 'ready', to: 'game#ready'
  post 'start_round', to: 'game#start_round'
  get 'question', to: 'game#question'
  post 'answer', to: 'game#answer'
  
  get 'results', to: 'game#results', as: 'results'
end