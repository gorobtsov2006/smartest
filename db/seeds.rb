# db/seeds.rb — ИСПРАВЛЕННАЯ ВЕРСИЯ (с учётом foreign key)

# Сначала очищаем всё в правильном порядке, чтобы не было конфликтов foreign key
Round.destroy_all       # раунды ссылаются на game, player, category
Player.destroy_all      # игроки ссылаются на game
Question.destroy_all    # вопросы ссылаются на category
Category.destroy_all    # категории
Game.destroy_all        # игры (если есть)

# Теперь создаём категории и загружаем вопросы
categories_data = [
  { name: "Всемирная история", file: "category_1.txt" },
  { name: "История России", file: "category_2.txt" },
  { name: "География мира", file: "category_3.txt" },
  { name: "География России", file: "category_4.txt" },
  { name: "Мировая литература", file: "category_5.txt" },
  { name: "Русская литература", file: "category_6.txt" },
  { name: "Живопись и художники", file: "category_7.txt" },
  { name: "Классическая музыка и композиторы", file: "category_8.txt" },
  { name: "Сериалы", file: "category_9.txt" },
  { name: "Фильмы", file: "category_10.txt" },
  { name: "Мифология", file: "category_11.txt" },
  { name: "Физика", file: "category_12.txt" },
  { name: "Астрономия и космонавтика", file: "category_13.txt" },
  { name: "Биология", file: "category_14.txt" },
  { name: "Животные", file: "category_15.txt" },
  { name: "Математика", file: "category_16.txt" },
  { name: "Спорт", file: "category_17.txt" },
  { name: "Реки, моря, океаны", file: "category_18.txt" },
  { name: "Мультфильмы", file: "category_19.txt" },
  { name: "Сказки", file: "category_20.txt" },
  { name: "Кулинария и продукты", file: "category_21.txt" }
]

categories_data.each do |cat_data|
  file_path = Rails.root.join("db", "questions", cat_data[:file]).to_s

  unless File.exist?(file_path)
    puts "Файл не найден: #{file_path}"
    next
  end

  category = Category.create!(name: cat_data[:name])

  questions = []
  current_category = nil

  File.readlines(file_path, encoding: 'UTF-8').each do |line|
    line = line.strip
    next if line.empty? || line == '=================================================='

    if line.start_with?('Категория: ')
      current_category = line.sub('Категория: ', '')
    elsif line.include?('|') && current_category == category.name
      question, answer = line.split('|', 2)
      question = question.strip
      answer = answer.strip
      if question.present? && answer.present?
        questions << { text: question, answer: answer }
      end
    end
  end

  # Создаём вопросы в базе
  questions.each do |q|
    category.questions.create!(text: q[:text], answer: q[:answer])
  end

  puts "Категория '#{category.name}': создано #{category.questions.count} вопросов"
end

puts "Всего категорий: #{Category.count}"
puts "Всего вопросов: #{Question.count}"