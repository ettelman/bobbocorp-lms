namespace :admin do
  desc "Add admin role to a user by email"
  task :promote, [:email] => :environment do |task, args|
    email = args[:email]
    if email.blank?
      puts "Error: Please provide an email address. Example: rake admin:promote[user@example.com]"
      exit
    end

    user = User.find_by(email: email)
    if user.nil?
      puts "Error: No user found with email #{email}"
      exit
    end

    if user.admin?
      puts "User #{email} is already an admin."
    else
      user.update(admin: true)
      puts "User #{email} has been promoted to admin."
    end
  end

  desc "Remove admin role from a user by email"
  task :demote, [:email] => :environment do |task, args|
    email = args[:email]
    if email.blank?
      puts "Error: Please provide an email address. Example: rake admin:demote[user@example.com]"
      exit
    end

    user = User.find_by(email: email)
    if user.nil?
      puts "Error: No user found with email #{email}"
      exit
    end

    if user.admin?
      user.update(admin: false)
      puts "Admin rights removed from user #{email}."
    else
      puts "User #{email} is not an admin."
    end
  end

  desc "List all admin users"
  task list: :environment do
    admins = User.where(admin: true)
    
    if admins.any?
      puts "\nList of administrators:"
      puts "--------------------------------"
      admins.each do |admin|
        puts "Email: #{admin.email}"
        puts "Created at: #{admin.created_at.strftime('%B %d, %Y')}"
        puts "--------------------------------"
      end
      puts "Total: #{admins.count} admin(s)"
    else
      puts "No administrators found."
    end
  end
end 