FactoryBot.define do
  factory :user do
    email { 'test@test.com' }
    password { 'asdfjkl' }
  end

  factory :admin, class: User do
    admin { true }
    email { 'admin@test.com' }
    password { 'asdfjkl' }
  end

  factory :group do
    name { 'Group Name' }
  end

  factory :tournament do
    name { 'The French Open' }
    starts_at { 1.day.from_now }
  end

  factory :group_tournament

  factory :entry do
    name { 'My Bracket' }
  end

  factory :slot do
    tournament
  end

  factory :pick

  factory :entrant do
    tournament
  end

  factory :matchup

  factory :opponent

  factory :player do
    sequence(:external_id)
  end
end
