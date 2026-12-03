namespace :users do
  desc "Make an existing user an admin"
  task :make_admin, [:email] => :environment do |_t, args|
    user = User.find_by!(email: args[:email])
    user.update!(admin: true)
    puts "#{user.email} is now an admin."
  end
end
