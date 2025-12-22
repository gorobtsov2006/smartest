class Category < ApplicationRecord
  has_many :questions, dependent: :destroy
  has_many :rounds

  def load_questions
    questions.map { |q| { question: q.text, answer: q.answer } }
  end
end