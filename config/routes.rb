Rails.application.routes.draw do
  post "/register", to: "auth#register"
  post "/login", to: "auth#login"

  resources :topics, only: [:index] do
    resources :cards, only: [:index]
  end

  resources :cards, only: [:index] do
    get :answer, on: :member
    post :submit_answer, on: :member
  end

  resources :personal_cards, only: [
    :index,
    :show,
    :create,
    :update,
    :destroy
  ] do
    post :submit_answer, on: :member
  end

  get "/favorites", to: "favorites#index"
  post "/favorites/:card_id", to: "favorites#create"
  delete "/favorites/:card_id", to: "favorites#destroy"

  get "/mistakes", to: "mistakes#index"

  get "/progress", to: "progress#index"

  mount ActionCable.server => "/cable"
end