namespace :gamification do
  desc "Create initial achievement records"
  task create_achievements: :environment do
    puts "Creating achievements..."

    # Ensure the achievements are created
    require_relative Rails.root.join('db/seeds/achievements')
    
    puts "Created #{Achievement.count} achievements"
  end

  desc "Calculate and update points for all users"
  task update_user_points: :environment do
    puts "Updating user points..."
    
    User.find_each do |user|
      old_points = user.points
      new_points = 0
      
      # Points from completed chapters
      completed_chapters = 0
      user.enrolled_courses.includes(:chapters).each do |course|
        course.chapters.each do |chapter|
          lesson_count = chapter.lessons.count
          next if lesson_count == 0
          
          completed_count = chapter.lessons
            .joins(:completed_lessons)
            .where(completed_lessons: { enrollment_id: user.enrollments.where(course: course).pluck(:id) })
            .distinct
            .count
            
          if completed_count == lesson_count
            completed_chapters += 1
            new_points += chapter.points
          end
        end
      end
      
      # Points from completed courses
      user.enrollments.where(status: :completed).includes(:course).each do |enrollment|
        new_points += enrollment.course.completion_bonus || 50
      end
      
      # Update user points
      if new_points != old_points
        user.update_column(:points, new_points)
        puts "Updated points for user #{user.id} (#{user.email}): #{old_points} -> #{new_points}"
      end
    end
    
    puts "Points update complete!"
  end

  desc "Award achievements based on existing data"
  task award_achievements: :environment do
    puts "Awarding achievements based on existing data..."
    
    User.find_each do |user|
      puts "Processing user #{user.id} (#{user.email})..."
      
      # Enrollment achievements
      enrollment_count = user.enrollments.count
      if enrollment_count >= 1
        achievement = Achievement.find_by(name: 'Course Explorer')
        if achievement && !user.achievements.include?(achievement)
          achievement.award_to(user)
          puts "  Awarded: #{achievement.name}"
        end
      end
      
      if enrollment_count >= 5
        achievement = Achievement.find_by(name: 'Learning Enthusiast')
        if achievement && !user.achievements.include?(achievement)
          achievement.award_to(user)
          puts "  Awarded: #{achievement.name}"
        end
      end
      
      # Lesson achievements
      lesson_count = user.completed_lessons.count
      if lesson_count >= 1
        achievement = Achievement.find_by(name: 'First Step')
        if achievement && !user.achievements.include?(achievement)
          achievement.award_to(user)
          puts "  Awarded: #{achievement.name}"
        end
      end
      
      if lesson_count >= 10
        achievement = Achievement.find_by(name: 'Quick Learner')
        if achievement && !user.achievements.include?(achievement)
          achievement.award_to(user)
          puts "  Awarded: #{achievement.name}"
        end
      end
      
      if lesson_count >= 50
        achievement = Achievement.find_by(name: 'Dedicated Student')
        if achievement && !user.achievements.include?(achievement)
          achievement.award_to(user)
          puts "  Awarded: #{achievement.name}"
        end
      end
      
      # Chapter achievements
      chapter_count = user.completed_chapters_count
      if chapter_count >= 1
        achievement = Achievement.find_by(name: 'Chapter Completer')
        if achievement && !user.achievements.include?(achievement)
          achievement.award_to(user)
          puts "  Awarded: #{achievement.name}"
        end
      end
      
      if chapter_count >= 10
        achievement = Achievement.find_by(name: 'Chapter Master')
        if achievement && !user.achievements.include?(achievement)
          achievement.award_to(user)
          puts "  Awarded: #{achievement.name}"
        end
      end
      
      # Course achievements
      course_count = user.enrollments.where(status: :completed).count
      if course_count >= 1
        achievement = Achievement.find_by(name: 'Course Graduate')
        if achievement && !user.achievements.include?(achievement)
          achievement.award_to(user)
          puts "  Awarded: #{achievement.name}"
        end
      end
      
      if course_count >= 5
        achievement = Achievement.find_by(name: 'Course Master')
        if achievement && !user.achievements.include?(achievement)
          achievement.award_to(user)
          puts "  Awarded: #{achievement.name}"
        end
      end
      
      if course_count >= 10
        achievement = Achievement.find_by(name: 'Course Expert')
        if achievement && !user.achievements.include?(achievement)
          achievement.award_to(user)
          puts "  Awarded: #{achievement.name}"
        end
      end
    end
    
    puts "Achievement awards complete!"
  end

  desc "Run all gamification setup tasks"
  task setup: :environment do
    Rake::Task["gamification:create_achievements"].invoke
    Rake::Task["gamification:update_user_points"].invoke
    Rake::Task["gamification:award_achievements"].invoke
    
    puts "Gamification setup complete!"
  end
end 