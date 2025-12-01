# Bobbocorp LMS

Bobbocorp LMS is a learning management system built with Rails 7 and now converted to rails 8 (more or less).  
It is a personal project designed to explore how a scalable LMS can be structured

The platform currently supports:
- Courses
- Chapters
- Lessons (Markdown-based)
- Quizzes (almost)
- Enrollments
- Early achievement system

The long-term vision is to create a simple but powerful LMS architecture that could realistically be extended into a full production platform.

---

## Tech Stack

- Ruby 3.3.7
- Rails 8.0.x
- PostgreSQL
- Tailwind CSS (via Importmap or optional Node/Yarn)
- Redcarpet + Rouge for safe, highlighted Markdown rendering
- Active Storage for file uploads

---

## Setup

```bash
bundle install
bin/rails db:setup
bin/rails db:seed   # optional
```

---

## Running the Application

```bash
bin/rails server
```

Visit:  
http://localhost:3000

---

## Tests

```bash
bin/rails test
```

---

## Features (Completed and In Progress)

### Completed
- Course, chapter and lesson hierarchy
- Markdown lessons with syntax highlighting
- Quiz system (questions and answers)
- User enrollments
- Early achievement system foundation
- Sanitized Markdown rendering
- File uploads through Active Storage

---

## Roadmap / TODO

### Achievements
- Improved achievement UI and progress indicators
- Unlock animations
- Achievement triggers based on quizzes, course completion or XP progression

### Leveling and Points System
- XP for completing lessons, quizzes or courses
- Level progression with increasing requirements
- Optional course or chapter unlocking based on level

### Hover Word Explanations (Tooltips)
- Highlight terminology in lesson text
- Hover reveals definitions or explanations
- Ideal for technical or terminology-heavy learning

### Admin Dashboard
- Course statistics and analytics
- Student progress overview
- Management tools for instructors and admins

### Rich Lesson Content
- Video embeds - (exists but only for links)
- Code examples with copy button
- Support for images, attachments and galleries

### User Profiles
- Display achievements, XP, badges and progress
- Profile picture and optional bio

### Roles and Permissions
- Instructor and student roles
- Admin management sections
- Security improvements, rate limiting and logging

---

## Design Philosophy

Bobbocorp LMS is built with the following principles:

- Readable and maintainable code
- Rails-first approach, preferring convention over complexity
- Modular and extensible architecture
- Secure handling of user-generated content

The aim is to produce something functional, realistic and portfolio-friendly.

---

## Contributing or Feedback

Although this is mainly a personal learning project, feedback, ideas and suggestions are welcome.

---

## License

MIT License
