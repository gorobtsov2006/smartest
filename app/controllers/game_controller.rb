class GameController < ApplicationController
  before_action :set_game, except: [:index, :settings, :update_settings, :new_players, :create_players]
  before_action :set_player, only: [:player_turn, :select_category]

  def index
    @game = Game.current
  end

  def settings
    @game = Game.current
  end

  def update_settings
    @game = Game.current
    time_limit = params[:time_limit].to_i
    questions_per_round = case time_limit
                          when 30 then 5
                          when 40 then 7
                          when 60 then 10
                          else 10
                          end
    if @game.update(time_limit: time_limit, questions_per_round: questions_per_round)
      redirect_to root_path, notice: 'Настройки сохранены!'
    else
      render :settings
    end
  end

  def new_players
    @game = Game.current
    @game.players.destroy_all if @game.players.any?
  end

  def create_players
    @game = Game.current
    player_names = params[:players] || []
    player_names = player_names.reject(&:blank?)
    if player_names.size.between?(2, 5)
      player_names.each_with_index do |name, index|
        @game.players.create!(name: name, turn_order: index, score: 0)
      end
      categories_needed = player_names.size * 3
      selected_ids = Category.all.sample(categories_needed).pluck(:id)
      @game.update(selected_categories: selected_ids)
      @game.update(current_state: 'player_turn')
      first_player = @game.players.order(:turn_order).first
      redirect_to player_turn_path(first_player)
    else
      redirect_to new_players_path, alert: 'Нужно от 2 до 5 игроков'
    end
  end

  def player_turn
      @categories = Category.where(id: @game.selected_categories)
      @used_categories = @game.rounds.pluck(:category_id).uniq
      @available_categories = @categories.where.not(id: @used_categories)
    end

    def select_category
    category = Category.find(params[:category_id])
    round = @game.rounds.create!(
      player: @player,
      category: category,
      questions_answered: 0,
      correct_answers: 0
    )
    session[:current_round_id] = round.id
    session[:current_question] = 0
    
    # Загружаем вопросы
    loaded_questions = category.load_questions
    session[:questions] = loaded_questions.sample(@game.questions_per_round)
    
    # Отладка: сколько вопросов загрузилось
    puts "Загружено вопросов для категории '#{category.name}': #{loaded_questions.count}"
    puts "Выбрано для раунда: #{session[:questions].size}"

    redirect_to ready_path
  end

  def ready
    @round = Round.find_by(id: session[:current_round_id])
    redirect_to root_path unless @round
  end

  def start_round
    @round = Round.find(session[:current_round_id])
    @round.start!
    session[:round_started_at] = Time.now.to_i
    redirect_to question_path
  end

  def question
    @round = Round.find_by(id: session[:current_round_id])
    redirect_to root_path unless @round

    @current_question_index = session[:current_question] || 0
    @questions = session[:questions] || []

    # Если вопросов нет — загружаем заново из категории (это спасёт, если session потерялся)
    if @questions.empty?
      @questions = @round.category.load_questions.sample(@game.questions_per_round)
      session[:questions] = @questions
    end

    if @current_question_index >= @questions.size
      end_round
      return
    end

    @question = @questions[@current_question_index]

    @time_left = @game.time_limit - (Time.now.to_i - session[:round_started_at].to_i)

    if @time_left <= 0
      end_round
      return
    end

    # Отладка: всегда выводим в терминал
    puts "Вопрос #{@current_question_index + 1}: #{@question.inspect}"
  end

  def answer
    @round = Round.find_by(id: session[:current_round_id])
    redirect_to root_path unless @round

    # Берем игрока из раунда, а не из params
    @player = @round.player

    is_correct = params[:correct] == "true"

    if is_correct
      @round.increment!(:correct_answers)
      @player.increment!(:score)  # Теперь @player точно существует
    end

    @round.increment!(:questions_answered)
    session[:current_question] = (session[:current_question] || 0) + 1

    # Проверяем конец раунда (по количеству вопросов или времени)
    if session[:current_question] >= (session[:questions] || []).count ||
      Time.now.to_i - session[:round_started_at] >= @game.time_limit
      end_round
    else
      redirect_to question_path
    end
  end

  def results
    @players = @game.players.order(score: :desc)
    @winner = @players.first
  end

  private

  def set_game
    @game = Game.current
  end

  def set_player
    @player = Player.find(params[:id])
    redirect_to root_path unless @player
  end

  def end_round
    @round = Round.find_by(id: session[:current_round_id])
    return unless @round
    @round.update(finished_at: Time.now)
    session.delete(:current_round_id)
    session.delete(:current_question)
    session.delete(:questions)
    session.delete(:round_started_at)
    total_rounds = @game.players.count * 3
    played_rounds = @game.rounds.count
    if played_rounds >= total_rounds
      @game.update(current_state: 'finished')
      redirect_to results_path
    else
      @game.rotate_turn
      redirect_to player_turn_path(@game.current_player)
    end
  end
end