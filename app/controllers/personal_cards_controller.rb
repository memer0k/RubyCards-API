class PersonalCardsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_card, only: [:show, :update, :destroy, :submit_answer]

  # Получение всех собственных карточек
  def index
    cards = current_user.personal_cards.order(:id)

    render json: cards.as_json(
      only: [:id, :question, :options, :correct_options, :explanation]
    )
  end

  # Получение одной карточки
  def show
    render json: card_json(@card)
  end

  # Создание карточки
  def create
    card = current_user.personal_cards.build(card_params)

    if card.save
      render json: card_json(card), status: :created
    else
      render json: {
        errors: card.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # Редактирование карточки
  def update
    if @card.update(card_params)
      render json: card_json(@card)
    else
      render json: {
        errors: @card.errors.full_messages
      }, status: :unprocessable_entity
    end
  end

  # Удаление карточки
  def destroy
    @card.destroy!

    head :no_content
  end

  # Проверка ответа на собственную карточку
  def submit_answer
    selected = params[:selected_options]

    unless @card.valid_selection?(selected)
      return render json: {
        error: "Некорректные варианты ответа"
      }, status: :unprocessable_entity
    end

    render json: {
      correct: @card.correct_answer?(selected),
      correct_options: @card.correct_options,
      explanation: @card.explanation
    }
  end

  private

  # Поиск карточки текущего пользователя
  def set_card
    @card = current_user.personal_cards.find_by(id: params[:id])

    unless @card
      render json: {
        error: "Карточка не найдена"
      }, status: :not_found
    end
  end

  # Разрешённые параметры
  def card_params
    params.require(:personal_card).permit(
      :question,
      :explanation,
      options: [],
      correct_options: []
    )
  end

  # Формирование JSON
  def card_json(card)
    card.as_json(
      only: [:id, :question, :options, :correct_options, :explanation]
    )
  end
end