---
name: rails-engine
type: atomic
description: Use when creating, extracting, testing, documenting, reviewing, upgrading or releasing a Rails engine or a gem with a Railtie, including its install generator and dummy app.
---

# Rails Engine

Pick the mode that matches the task. `rails-baseline` still applies to the code inside the engine.

| Mode | Task |
|---|---|
| Create | new engine, plugin or Railtie gem |
| Installer | `rails g <engine>:install` generator |
| Extract | move a host-app feature into an engine |
| Test | dummy app and engine specs |
| Document | README, install and config docs |
| Review | audit isolation, host contract, boot behavior |
| Upgrade | support a new Rails or Ruby version |
| Release | version bump, CHANGELOG, gem build and push |

## Choose the type

| Type | When |
|---|---|
| Plain gem | No Rails hooks |
| Railtie | Needs initializers or config, no app directories |
| Engine (`--full`) | Needs autoload paths, migrations, jobs or assets in the host namespace |
| Mountable (`--mountable`) | Owns routes, controllers and views behind its own namespace |

If the task does not say, infer the type from the behavior and state which one you chose.

## Host contract

Every engine states, in its README and in code:

- What the host must provide (a user class, a job backend, an auth method).
- What the engine exposes (mount point, public classes, helpers).
- Which extension points are supported (config keys, adapters, `on_load` hooks).

Host classes are config strings or callables, never hard-coded constants:

```ruby
MyEngine.configure do |config|
  config.user_class = 'User'
  config.current_user = ->(request) { request.env['warden'].user }
end

# inside the engine
MyEngine.config.user_class.constantize.find(id)
```

`constantize` here reads a developer-set config value, never request data.

## Create

1. `rails plugin new my_engine --mountable` (or `--full`, or no flag for a Railtie gem).
2. `lib/my_engine.rb` requires only version, configuration and engine.
3. Public engines call `isolate_namespace MyEngine` and expose a `.configure` block.
4. Initializers are idempotent and reload-safe. Never run migrations at boot (`db:migrate`, `ActiveRecord::Migrator` or `config.paths['db/migrate']` in an initializer).
5. Generators and assets are namespaced.

File layout and baseline files: [references/scaffold.md](references/scaffold.md).

## Installer

Every generator action must be safe to run twice. Guard each file and injection:

```ruby
def create_initializer
  return if File.exist?(File.join(destination_root, 'config/initializers/my_engine.rb'))

  template 'initializer.rb', 'config/initializers/my_engine.rb'
end

def mount_route
  route "mount MyEngine::Engine, at: '/my_engine'" unless File.read(File.join(destination_root, 'config/routes.rb')).include?('MyEngine::Engine')
end

def copy_migrations
  rake 'my_engine:install:migrations'
end
```

The generator spec covers one run and a rerun:

```ruby
it 'does not duplicate the mount on rerun' do
  2.times { run_generator }
  expect(File.read(file('config/routes.rb')).scan('mount MyEngine::Engine').size).to eq(1)
end
```

Run the generator twice against the dummy app and check the diff is empty on the second run. List in the README what the generator does and what the host must still do by hand.

## Extract

Preserve behavior first; improve the design in a later commit. Move in this order, one slice per commit, regression specs green after each:

1. Pick one bounded feature and list its host dependencies (models, services, config).
2. Move stable domain logic first: POROs, services, value objects, query objects.
3. Replace host references with config values or adapters.
4. Move controllers, routes, views and jobs last, once the seams exist.

A slice has one responsibility, adds little public API, and leaves the suite green.

## Test

The dummy app must boot before any spec is written:

```bash
bundle exec rails plugin new . --dummy-path=spec/dummy --skip-git   # only if spec/dummy is missing
cd spec/dummy && bundle exec rails runner "puts 'Boot OK'"
```

If boot fails, check initializer order in `engine.rb` and the mount in `spec/dummy/config/routes.rb`. Then add, in order: a request spec that proves the mount works, a configuration spec, routing specs (`routes { MyEngine::Engine.routes }`), generator specs with a rerun, and a host-integration spec with `stub_const` for the configured host class.

Spec shapes, dummy app config and CI: [references/testing.md](references/testing.md).

## Document

The README has, in this order: installation (gem, bundle, generator), host assumptions, every config key with its default and whether it is required, the mount line shown once, usage, migrations (when to run the install task), extension points, and upgrade notes with a code example for any step that changes. Every Ruby snippet in the README must be valid code.

## Review

Check each area and report by severity (Critical, High, Medium, Low as in `rails-baseline`):

- Namespace: `isolate_namespace` present; no unqualified top-level constants.
- Host coupling: no direct host constants (`grep -rn "::User\|User\.find" lib app`); host dependencies come through config.
- Boot: nothing mutates global state at require time. Patch framework classes with `ActiveSupport.on_load`, and put reload-sensitive hooks in `config.to_prepare`.
- Migrations: copied by a generator, reversible, never auto-applied.
- Dummy app: exists, boots, and specs exercise the real mount.

```ruby
# Bad: patches at require time, double-includes on reload
ActionController::Base.include(MyEngine::ControllerHelpers)

# Good: runs when Action Controller loads, reload-safe
ActiveSupport.on_load(:action_controller) { include MyEngine::ControllerHelpers }
```

## Upgrade

- gemspec bounds equal the CI matrix. `spec.add_dependency 'rails', '>= 8.0', '< 8.2'` means CI runs 8.0 and 8.1. Never claim a version CI does not run.
- `bundle exec rake zeitwerk:check` passes on each matrix version; file paths match constant names.
- Replace `Rails.version` comparisons with feature detection: `if ActiveSupport::Cache.respond_to?(:format_version=)`.
- Check optional integrations per version (jobs, mailers, assets, routes, generators, dummy mount) and say which ones are absent.

```yaml
strategy:
  matrix:
    include:
      - { ruby: "3.3", rails: "8.0" }
      - { ruby: "4.0", rails: "8.1" }
```

## Release

1. Pick the bump with SemVer. Major: breaking change to API, config, routes, migrations or supported Rails versions. Minor: compatible feature or extension point. Patch: fix without public change.
2. Full suite and dummy boot pass on every matrix version.
3. Update `lib/my_engine/version.rb` once and the CHANGELOG (Added, Changed, Fixed, Deprecated). Keep deprecated code for at least one minor release and document the replacement. Breaking changes get upgrade notes.
4. `gem build my_engine.gemspec`, then inspect the files with `tar -tf my_engine-<version>.gem`. Confirm the gemspec metadata and bounds.
5. Stop and ask the user to approve publishing the exact gem name and version. Preparing a release is not approval. Run `gem push` only after that approval.
