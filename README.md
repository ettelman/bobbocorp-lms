# Giga LMS

A Rails 8+ learning management system that supports courses, chapters, lessons, quizzes, enrollments, and achievements.

## Requirements
- Ruby 3.3.7
- Rails 8.0.x
- PostgreSQL
- Node/Yarn for Tailwind build assets (if you switch away from importmap)

## Setup
```bash
bundle install
bin/rails db:setup
bin/rails db:seed # optional if you add seeds
```

## Running
```bash
bin/rails server
```

## Tests
```bash
bin/rails test
```

## Notes
- Markdown rendering is sanitized and highlighted with Redcarpet/Rouge.
- File uploads use Active Storage; configure `config/storage.yml` per environment.
