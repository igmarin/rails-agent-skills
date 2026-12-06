# Rails Engine Compatibility Matrix

Purpose: Quick reference mapping of Ruby and Rails versions to supported patterns and required shims.

Supported matrix (as of Dec 2026; recheck rubyonrails.org/maintenance and ruby-lang.org before relying on dates):

- Rails 8.1, Ruby 3.4 / 4.0: Preferred - current release line (security support until Oct 2027), config.load_defaults 8.1
- Rails 8.0, Ruby 3.2+: EOL (security support ended Nov 2026) - upgrade to 8.1
- Rails 7.2 / 7.1 / 7.0, Ruby 3.1+: EOL (7.2 ended Aug 2026) - plan the upgrade; ensure zeitwerk-compatible constant names, avoid eager_load hacks
- Rails 6.1, Ruby 2.7: Legacy (EOL) - use zeitwerk compatibility flags, add explicit require paths for some initializers
- Rails 5.2, Ruby 2.5: Deprecated - recommend migration plan, guard features behind version checks
- Ruby: 4.0 current, 3.4 supported, 3.3 security maintenance only, 3.2 and older EOL

Compatibility actions:

- Use feature-detection over version checks where possible (respond_to?, defined?)
- Avoid private API usage that changed between minor Rails versions
- Provide polyfills only when necessary and gate them by version checks
- Add CI matrix entries to verify combinations used by clients

Notes: Keep engine code forward-compatible by following public APIs and avoiding assumptions about initialization order. Document any unavoidable host-app contract requirements in README and engine docs.
