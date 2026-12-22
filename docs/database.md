# RubyCards Database

## Tables

- users: id, name, email, password_digest, auth_token
- topics: id, name, description
- cards: id, topic_id, question, option_one, option_two,
  option_three, correct_option, explanation
- study_results: id, user_id, card_id, selected_option, correct

## Relationships

- User 1:N StudyResult
- Topic 1:N Card
- Card 1:N StudyResult

All tables have created_at and updated_at fields.

## Business logic

- Card#correct_answer returns the correct answer.
- Card#correct_answer? checks the selected answer.
- StudyResult calculates whether the answer is correct.
- User#progress_for calculates progress without counting
  the same correctly answered card twice.
