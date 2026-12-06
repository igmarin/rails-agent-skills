# Hotwire Examples

Complete code examples for Turbo and Stimulus implementations.

## Turbo Frames

### Basic Frame

```erb
<h1>Posts</h1>

<%= turbo_frame_tag "posts_list" do %>
  <%= render @posts %>
<% end %>
```

### Frame with New Post Form

```erb
<%= turbo_frame_tag "new_post" do %>
  <%= link_to "New Post", new_post_path %>
<% end %>

<%= turbo_frame_tag "posts_list" do %>
  <%= render @posts %>
<% end %>
```

```erb
<%= turbo_frame_tag "new_post" do %>
  <%= render "form", post: @post %>
<% end %>
```

### Lazy-Loaded Frame

```erb
<%= turbo_frame_tag "comments", src: post_comments_path(@post), loading: :lazy do %>
  <p>Loading comments...</p>
<% end %>
```

## Turbo Streams

### Stream Template for Create

```erb
<%= turbo_stream.append "posts_list", partial: "post", locals: { post: @post } %>
<%= turbo_stream.update "new_post", partial: "posts/new_link" %>
<%= turbo_stream.update "post_count", Post.count %>
```

### Stream Template for Update

```erb
<%= turbo_stream.replace @post, partial: "post", locals: { post: @post } %>
```

### Stream Template for Destroy

```erb
<%= turbo_stream.remove @post %>
<%= turbo_stream.update "post_count", Post.count %>
```

### Broadcasting with ActionCable

```ruby
# app/models/post.rb
# frozen_string_literal: true

class Post < ApplicationRecord
  after_create_commit -> { broadcast_append_to "posts", target: "posts_list" }
  after_update_commit -> { broadcast_replace_to "posts" }
  after_destroy_commit -> { broadcast_remove_to "posts" }
end
```

The default append target is `model_name.plural` (`"posts"`), so pass `target:` when the container has another id. `"posts"` is one stream shared by every subscriber: use it only for public records. For private data, scope the stream (`broadcast_append_to [account, "posts"]` with `turbo_stream_from @account, "posts"`). Broadcast partials render outside the request, with no `current_user`, so they must not contain per-user content.

```erb
<%= turbo_stream_from "posts" %>
<%= turbo_frame_tag "posts_list" do %>
  <%= render @posts %>
<% end %>
```

## Stimulus Controllers

### Basic Controller

```javascript
// app/javascript/controllers/clipboard_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "button"]

  copy() {
    navigator.clipboard.writeText(this.sourceTarget.value)
    this.buttonTarget.textContent = "Copied!"
    setTimeout(() => {
      this.buttonTarget.textContent = "Copy"
    }, 2000)
  }
}
```

```erb
<div data-controller="clipboard">
  <input data-clipboard-target="source" type="text" value="<%= post_url(@post) %>" readonly>
  <button data-action="clipboard#copy" data-clipboard-target="button">Copy</button>
</div>
```

### Controller with Values

```javascript
// app/javascript/controllers/slideshow_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["slide"]
  static values = { index: Number }

  next() {
    this.indexValue++
  }

  previous() {
    this.indexValue--
  }

  indexValueChanged() {
    this.showCurrentSlide()
  }

  showCurrentSlide() {
    this.slideTargets.forEach((slide, index) => {
      slide.hidden = index !== this.indexValue
    })
  }
}
```

```erb
<div data-controller="slideshow" data-slideshow-index-value="0">
  <button data-action="slideshow#previous">←</button>
  <button data-action="slideshow#next">→</button>

  <div data-slideshow-target="slide">🐵</div>
  <div data-slideshow-target="slide" hidden>🙈</div>
  <div data-slideshow-target="slide" hidden>🙉</div>
  <div data-slideshow-target="slide" hidden>🙊</div>
</div>
```

### Form Validation Controller

```javascript
// app/javascript/controllers/form_validation_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "error"]

  validate() {
    if (this.inputTarget.value.length < 5) {
      this.errorTarget.textContent = "Must be at least 5 characters"
    } else {
      this.errorTarget.textContent = ""
    }
  }
}
```

```erb
<%= form_with model: @post, data: { controller: "form-validation" } do |f| %>
  <%= f.text_field :title,
    data: {
      form_validation_target: "input",
      action: "input->form-validation#validate"
    } %>
  <span data-form-validation-target="error" class="error"></span>
<% end %>
```

## Progressive Enhancement Examples

### HTML-First Form

```erb
<%= form_with model: @post do |f| %>
  <%= f.text_field :title %>
  <%= f.text_area :body %>
  <%= f.submit "Create Post" %>
<% end %>
```

### With Turbo Frame

```erb
<%= turbo_frame_tag "post_form" do %>
  <%= form_with model: @post do |f| %>
    <%= f.text_field :title %>
    <%= f.text_area :body %>
    <%= f.submit "Create Post" %>
  <% end %>
<% end %>
```

### With Turbo Streams

```ruby
# app/controllers/posts_controller.rb (step 3: add the stream response)
# frozen_string_literal: true

class PostsController < ApplicationController
  def create
    @post = Post.new(post_params)

    if @post.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to @post }
      end
    else
      render :new, status: :unprocessable_content
    end
  end
end
```

## Advanced Patterns

### ActionCable Broadcasting

Real-time updates via WebSocket:

```ruby
# app/models/post.rb
# frozen_string_literal: true

class Post < ApplicationRecord
  broadcasts_to ->(post) { [post.board, "posts"] }, inserts_by: :prepend
end
```

### Turbo Stream Morphing

Surgical DOM updates (Turbo 8+). There is no `morph` action; pass `method: :morph` to `replace` or `update`:

```erb
<%= turbo_stream.replace @post, method: :morph, partial: "posts/post", locals: { post: @post } %>
```

### Page Refresh with Morphing

Turbo 8 can re-fetch the current page and morph the difference instead of sending targeted streams:

```ruby
# app/models/post.rb
# frozen_string_literal: true

class Post < ApplicationRecord
  belongs_to :board
  broadcasts_refreshes_to :board
end
```

`turbo_refreshes_with` writes meta tags with `provide :head`, so the layout must render `yield :head`.

```erb
<%# app/views/boards/show.html.erb %>
<% turbo_refreshes_with method: :morph, scroll: :preserve %>
<%= turbo_stream_from @board %>
```

Each subscriber re-fetches the page with its own session, so the refresh signal carries no record data.

### Nested Frames

Scoped navigation with nested turbo frames:

```erb
<%= turbo_frame_tag "board" do %>
  <%= turbo_frame_tag "post_#{@post.id}" do %>
    <%= link_to "Edit", edit_post_path(@post) %>
  <% end %>
<% end %>
```

### Stimulus Values & Classes API

Configurable, CSS-decoupled controllers:

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, delay: { type: Number, default: 300 } }
  static classes = ["active"]

  connect() {
    this.element.classList.add(this.activeClass)
    console.log("Fetching from", this.urlValue, "after", this.delayValue, "ms")
  }
}
```

```html
<div data-controller="loader"
     data-loader-url-value="/posts"
     data-loader-delay-value="500"
     data-loader-active-class="is-loading">
</div>
