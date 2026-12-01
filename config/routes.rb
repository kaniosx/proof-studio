Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  resources :projects, only: %i[index new create show] do
    resources :research_documents, only: %i[new create show]
  end

  root "projects#index"
end
