# Create default achievements
puts "Creating achievements..."

# Course related achievements
Achievement.find_or_create_by(name: 'Course Graduate') do |achievement|
  achievement.description = 'Complete your first course'
  achievement.category = Achievement::CATEGORIES[:course]
  achievement.icon = 'graduation-cap'
  achievement.points = 50
end

Achievement.find_or_create_by(name: 'Course Master') do |achievement|
  achievement.description = 'Complete 5 courses'
  achievement.category = Achievement::CATEGORIES[:course]
  achievement.icon = 'award'
  achievement.points = 200
end

Achievement.find_or_create_by(name: 'Course Expert') do |achievement|
  achievement.description = 'Complete 10 courses'
  achievement.category = Achievement::CATEGORIES[:course]
  achievement.icon = 'crown'
  achievement.points = 500
end

# Chapter related achievements
Achievement.find_or_create_by(name: 'Chapter Completer') do |achievement|
  achievement.description = 'Complete your first chapter'
  achievement.category = Achievement::CATEGORIES[:chapter]
  achievement.icon = 'book'
  achievement.points = 20
end

Achievement.find_or_create_by(name: 'Chapter Master') do |achievement|
  achievement.description = 'Complete 10 chapters'
  achievement.category = Achievement::CATEGORIES[:chapter]
  achievement.icon = 'books'
  achievement.points = 100
end

# Lesson related achievements
Achievement.find_or_create_by(name: 'First Step') do |achievement|
  achievement.description = 'Complete your first lesson'
  achievement.category = Achievement::CATEGORIES[:lesson]
  achievement.icon = 'pencil'
  achievement.points = 10
end

Achievement.find_or_create_by(name: 'Quick Learner') do |achievement|
  achievement.description = 'Complete 10 lessons'
  achievement.category = Achievement::CATEGORIES[:lesson]
  achievement.icon = 'lightbulb'
  achievement.points = 50
end

Achievement.find_or_create_by(name: 'Dedicated Student') do |achievement|
  achievement.description = 'Complete 50 lessons'
  achievement.category = Achievement::CATEGORIES[:lesson]
  achievement.icon = 'brain'
  achievement.points = 200
end

# Enrollment related achievements
Achievement.find_or_create_by(name: 'Course Explorer') do |achievement|
  achievement.description = 'Enroll in your first course'
  achievement.category = Achievement::CATEGORIES[:enrollment]
  achievement.icon = 'compass'
  achievement.points = 5
end

Achievement.find_or_create_by(name: 'Learning Enthusiast') do |achievement|
  achievement.description = 'Enroll in 5 courses'
  achievement.category = Achievement::CATEGORIES[:enrollment]
  achievement.icon = 'rocket'
  achievement.points = 25
end

puts "Created #{Achievement.count} achievements" 