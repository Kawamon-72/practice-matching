Rails.application.routes.draw do
  post "oauth/callback" => "oauths#callback"
  get "oauth/callback" => "oauths#callback" 
  get "oauth/:provider" => "oauths#oauth", :as => :auth_at_provider
  resources :password_resets, only: [:new, :create, :edit, :update]
  resources :practice_matches, only: [:index, :show, :new, :edit, :create, :update, :destroy] do
    resources :likes, only: %i[create]
    # 自分が募集した一覧 /practice_matches/mine
    get :mine, on: :collection
  end
  resources :notifications, only: [:index]
  resources :chat_rooms do
    resources :chat_messages, only: [:index, :create, :edit, :destroy]
  end
  post 'chat_rooms/find_or_create', to: 'chat_rooms#find_or_create', as: :find_or_create_chat_rooms
  post 'chat_rooms/with/:user_id', to: 'chat_rooms#with_friend', as: :friend_chat_rooms
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?
  


  # Defines the root path route ("/")
  root "practice_matches#index"
  resources :users, only: %i[new create]
  resource :profile, only: %i[new show edit create update]
  # 練習日記（公開分はみんなの一覧に出る）
  resources :diaries do
    get :mine, on: :collection
    # 公開・非公開の切り替え
    patch :visibility, on: :member
    # いいね・リポスト（公開日記・鍵なしのときだけ）
    resource :like, only: %i[create destroy], controller: "diary_likes"
    resource :repost, only: %i[create destroy]
  end
  # ユーザーのページ（プロフィール＋日記）
  resources :users, only: %i[show] do
    get :diaries, on: :member, to: redirect("/users/%{id}")
  end
  # 友達検索（おすすめ表示）と友達一覧・申請
  get "search", to: "users#search", as: :search
  resources :friendships, only: %i[index create update destroy]
  # チーム（グループ）
  resources :teams do
    member do
      get :members
      get :reviews
      post :chat
    end
    # 招待・参加申請・承認・役割変更・脱退
    resources :memberships, only: %i[create update destroy], controller: "team_memberships"
    resources :events, controller: "team_events", except: %i[index] do
      resource :attendance, only: %i[update], controller: "team_event_attendances"
      resources :reviews, only: %i[create destroy], controller: "team_event_reviews"
    end
    resources :announcements, only: %i[index new create destroy], controller: "team_announcements"
    # 活動の投稿（編集・削除・表示は日記と同じ画面を使う）
    resources :posts, only: %i[index new create], controller: "team_posts"
  end
  # 目標・ワークアウトToDo（本人だけが見られる）
  resources :goals, only: %i[create update destroy]
  resources :workout_todos, only: %i[create update destroy]
  get 'login', to: 'user_sessions#new'
  post 'login', to: 'user_sessions#create'
  delete 'logout', to: 'user_sessions#destroy'
end
