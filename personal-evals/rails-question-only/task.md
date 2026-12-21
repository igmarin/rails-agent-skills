# Team Association Question

## User prompt

"What's the difference between has_many :through and has_and_belongs_to_many, and which one does our Team model use?"

## Repo context

A Rails 8 app. `app/models/team.rb` declares `has_many :memberships` and `has_many :users, through: :memberships`.
