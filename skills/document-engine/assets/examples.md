# document-engine examples

1) Minimal initializer

```ruby
MyEngine.configure do |config|
  config.api_key = ENV['MY_ENGINE_API_KEY']
  config.default_limit = 50
end
```

2) Mounting example

```ruby
Rails.application.routes.draw do
  mount MyEngine::Engine => '/my_engine'
end
```

3) Verify migration namespace

```ruby
# in host app console
ActiveRecord::Base.with_connection { |conn| conn.table_exists?('my_engine_users') }
```
