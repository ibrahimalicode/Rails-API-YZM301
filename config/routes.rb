Rails.application.routes.draw do
  namespace :api do
    resources :courses do
      resources :lessons, only: [:index, :create, :show, :destroy]
      resources :assignments, only: [:index, :create, :show, :destroy]
      resources :enrollments, only: [:index, :create, :show, :destroy]
    end

    resources :lessons, only: [:index, :show, :destroy]
    resources :assignments, only: [:index, :show, :destroy]
    resources :enrollments, only: [:index, :show, :destroy]
    resources :users, only: [:index, :show, :create, :destroy]
  end
end

