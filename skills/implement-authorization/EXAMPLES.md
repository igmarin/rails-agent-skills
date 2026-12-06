# Authorization Examples

Complete code examples for Pundit and CanCanCan implementations.

## Pundit Examples

### Policy Class

```ruby
# app/policies/post_policy.rb
# frozen_string_literal: true

class PostPolicy < ApplicationPolicy
  def update?
    return false unless user

    user.admin? || record.user_id == user.id
  end

  def destroy?
    user.present? && user.admin?
  end

  def create?
    user.present?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      return scope.none unless user

      user.admin? ? scope.all : scope.where(user: user)
    end
  end
end
```

### Controller Integration

```ruby
# app/controllers/application_controller.rb
# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user! # Devise; the Rails 8 generator uses `include Authentication`
  # Sign-in/password controllers inherit these: `skip_after_action :verify_authorized` there
  # (Devise: add `unless: :devise_controller?`)
  after_action :verify_authorized, except: :index
  after_action :verify_policy_scoped, only: :index

  # Pundit does not map NotAuthorizedError to a status; without this it is a 500
  rescue_from Pundit::NotAuthorizedError do
    head :forbidden
  end

  private

  # Only with the Rails 8 authentication generator (Current.user, no current_user helper)
  def pundit_user = Current.user
end
```

```ruby
# app/controllers/posts_controller.rb
# frozen_string_literal: true

class PostsController < ApplicationController
  before_action :set_post, only: [:update, :destroy]

  def index
    @posts = policy_scope(Post)
  end

  def update
    authorize @post
    if @post.update(post_params)
      redirect_to @post, notice: 'Updated successfully'
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize @post
    @post.destroy
    redirect_to posts_path, notice: 'Deleted successfully'
  end

  private

  def set_post
    @post = Post.find(params[:id])
  end

  def post_params
    params.expect(post: [:title, :body])
  end
end
```

## CanCanCan Examples

### Ability Class

```ruby
# app/models/ability.rb
# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, Post # guests included; never `can :read, :all`
    return unless user&.persisted?

    if user.admin?
      can :manage, :all
    else
      can :update, Post, user_id: user.id
      can :destroy, Post, user_id: user.id
      can :create, Post
    end
  end
end
```

### CanCanCan Controller Integration

```ruby
# app/controllers/posts_controller.rb
# frozen_string_literal: true

class PostsController < ApplicationController
  load_and_authorize_resource

  def update
    if @post.update(post_params)
      redirect_to @post, notice: 'Updated successfully'
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def post_params
    params.expect(post: [:title, :body])
  end
end
```

## Testing Examples

### Pundit Policy Spec

```ruby
# spec/policies/post_policy_spec.rb
# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PostPolicy do
  subject { described_class.new(user, post) }

  let(:post) { create(:post, user: owner) }
  let(:owner) { create(:user) }

  context 'as the post owner' do
    let(:user) { owner }

    it { is_expected.to permit_action(:update) }
    it { is_expected.not_to permit_action(:destroy) }
    it { is_expected.to permit_action(:create) }
  end

  context 'as a different user' do
    let(:user) { create(:user) }

    it { is_expected.not_to permit_action(:update) }
    it { is_expected.not_to permit_action(:destroy) }
    it { is_expected.to permit_action(:create) }
  end

  context 'as an admin' do
    let(:user) { create(:user, :admin) }

    it { is_expected.to permit_action(:update) }
    it { is_expected.to permit_action(:destroy) }
    it { is_expected.to permit_action(:create) }
  end

  context 'as a guest' do
    let(:user) { nil }

    it { is_expected.not_to permit_action(:update) }
    it { is_expected.not_to permit_action(:destroy) }
    it { is_expected.not_to permit_action(:create) }
  end
end
```

### Request Spec

```ruby
# spec/requests/posts_spec.rb
# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'PATCH /posts/:id', type: :request do
  let(:post) { create(:post, user: owner) }
  let(:owner) { create(:user) }

  it 'allows the owner to update' do
    sign_in owner
    patch post_path(post), params: { post: { title: 'New Title' } }
    expect(response).to redirect_to(post_path(post))
    expect(post.reload.title).to eq('New Title')
  end

  it 'denies a guest' do
    patch post_path(post), params: { post: { title: 'New Title' } }
    expect(response).to have_http_status(:redirect) # to the sign-in page
  end

  it 'denies a different user' do
    sign_in create(:user)
    patch post_path(post), params: { post: { title: 'New Title' } }
    expect(response).to have_http_status(:forbidden)
  end

  it 'allows an admin to update any post' do
    sign_in create(:user, :admin)
    patch post_path(post), params: { post: { title: 'Admin Updated' } }
    expect(response).to redirect_to(post_path(post))
  end
end
```

### Unauthorized Manual Verification

Use this shape in the final implementation report after automated specs pass.

```ruby
# Rails console — Pundit
user = User.find_by!(email: 'member@example.com')
post = Post.find_by!(slug: 'admin-only')

Pundit.authorize(user, post, :update?)
# raises Pundit::NotAuthorizedError
```

```ruby
# Rails console — CanCanCan
user = User.find_by!(email: 'member@example.com')
post = Post.find_by!(slug: 'admin-only')
ability = Ability.new(user)

ability.authorize! :update, post
# raises CanCan::AccessDenied
```

```bash
# HTTP check
curl -i -X PATCH http://localhost:3000/posts/admin-only \
  -H "Authorization: Bearer <token_for_user_without_permission>"
# Expected: 403 Forbidden, or the app's configured denied-access response
```

### Shared Examples

```ruby
# spec/support/shared_examples/authorization.rb
# frozen_string_literal: true

RSpec.shared_examples 'requires authentication' do |verb, action|
  it "requires authentication for #{action}" do
    public_send(verb, action)
    expect(response).to redirect_to(new_user_session_path) # Devise; Rails 8 generator: new_session_path
  end
end

RSpec.shared_examples 'requires authorization' do |verb, action|
  it "requires authorization for #{action}" do
    other_user = create(:user)
    resource = create(described_class.controller_name.singularize, user: other_user)
    sign_in create(:user)
    public_send(verb, action, params: { id: resource.id })
    expect(response).to have_http_status(:forbidden)
  end
end
```

## Usage in Controllers

```ruby
# spec/controllers/posts_controller_spec.rb
# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PostsController do
  it_behaves_like 'requires authentication', :get, :index
  it_behaves_like 'requires authorization', :patch, :update
end
```
