Rails.application.routes.draw do
  resources :time_off_requests, only: [ :index, :new, :create, :edit, :update ] do
    member do
      patch :approve
      patch :deny
      patch :cancel
    end
  end
  root "businesses#new"

  resources :businesses, only: [ :new, :create, :show ] do
    resources :invitations, only: [ :new, :create ]
    resources :memberships, only: [ :update, :destroy ]
    resource :labor_summary, only: :show
    resources :availabilities, only: [ :index, :create, :destroy ]
    resources :schedule_weeks, only: [ :index, :show, :create ] do
      patch :publish, on: :member
      resources :shifts, only: [ :new, :create, :edit, :update, :destroy ]
    end
    resource :upcoming_shifts, only: :show

    resources :swap_approvals, only: [ :index ] do
      patch :approve, on: :member
      patch :reject, on: :member
    end

    resources :swap_requests, only: [ :index, :create ] do
      patch :accept, on: :member
    end

    resources :time_off_requests, only: [ :index, :new, :create ] do
      member do
        patch :approve
        patch :deny
      end
    end
  end

  resource :session, only: [ :new, :create, :destroy ]
  get "invitations/accept/:token", to: "invitations#accept", as: :accept_invitation
  post "invitations/accept/:token", to: "invitations#join"

  get "up" => "rails/health#show", as: :rails_health_check
end
