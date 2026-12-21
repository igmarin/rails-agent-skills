---
name: implement-hotwire
type: atomic
license: MIT
description: Use when adding or changing Turbo Frames, Turbo Streams, broadcasts, morphing page refreshes or Stimulus controllers in a Rails view.
metadata:
  version: 1.1.0
  user-invocable: "true"
---

# Implement Hotwire

Build modern Rails frontends with Hotwire using progressive enhancement.

## Quick Reference

| Need | Hotwire choice |
|------|----------------|
| Replace part of a page after a link/form | Turbo Frame |
| Broadcast server-side changes | Turbo Stream |
| Client-only behavior beyond Turbo | Stimulus controller |
| Full page navigation | Normal Rails navigation, not a frame |

## Rules

- Build the plain HTML version first, then enhance with Hotwire.
- Never use a Turbo Frame for full page navigation.
- The feature must still work with JavaScript off.

## Core Process

1. **Build plain HTML** — implement the feature with standard Rails forms and links, no Hotwire.
2. **Identify update regions** — wrap partial-update areas in `turbo_frame_tag`. Validate: confirm `<turbo-frame>` appears in the DOM with the correct `id`.
3. **Add Turbo Frames / Streams** — scope frame navigation or broadcast via ActionCable. Validate: in the DevTools Network tab, frame requests send a `Turbo-Frame` header and return `text/html` containing the matching `<turbo-frame id>`; stream responses return `text/vnd.turbo-stream.html`. For ActionCable, verify the subscription appears in the Action Cable log.
4. **Layer Stimulus** — attach controllers only where JavaScript behaviour is needed beyond Turbo. Validate: confirm `application.getControllerForElementAndIdentifier(el, 'name')` returns the controller instance in the browser console.
5. **Verify degraded mode** — disable JavaScript in browser DevTools (or run `rails test:system` with the Capybara `:rack_test` driver) and confirm all hold without JS: forms submit, links navigate, data persists after reload.

## Code Examples

### Turbo Frame

```erb
<%= turbo_frame_tag "post_#{@post.id}" do %>
  <h1><%= @post.title %></h1>
  <%= link_to "Edit", edit_post_path(@post) %>
<% end %>
```

### Turbo Stream

```erb
<%= turbo_stream.append "posts", partial: "post", locals: { post: @post } %>
```

### Stimulus Controller

```javascript
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["name"]
  greet() { alert(`Hello ${this.nameTarget.value}!`) }
}
```

Save as `app/javascript/controllers/greet_controller.js`. With importmap (the Rails 8 default), `controllers/index.js` calls `eagerLoadControllersFrom("controllers", application)`, so no manual registration is needed. With jsbundling, run `bin/rails stimulus:manifest:update` to regenerate `index.js`.

## Contracts to keep consistent

Frame ids, stream targets, and Stimulus controller, target, value and action names must match between the view, the controller response and the spec. Name them once and reuse them. Broadcasts of private data use a scoped stream.

## Extended Resources

Load these files only when their specific content is needed:

- **[EXAMPLES.md](EXAMPLES.md)** — Use when you need full worked examples of Turbo Frames, Streams, and Stimulus patterns
- **[references/workflow.md](references/workflow.md)** — Use when you need the step-by-step Hotwire implementation workflow and decision tree

System specs and stack conventions (Tailwind, partials): `rails-baseline`.
