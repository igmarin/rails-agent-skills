---
name: optimize-performance
type: atomic
license: MIT
description: Use when a Rails endpoint or query is slow, a diff adds associations used in loops, or the task mentions N+1, caching, counter caches, indexes or EXPLAIN plans.
metadata:
  version: 1.1.0
  user-invocable: "true"
---

# Optimize Performance

| Tool | Use |
|------|-----|
| `bullet` | N+1 detection in development |
| `rack-mini-profiler` | Endpoint timing breakdown |
| `EXPLAIN ANALYZE` | Query plan analysis |

## Loop

1. Measure a baseline: query count or timing for the endpoint, from logs or a profiler.
2. Name the bottleneck: N+1 on an association, a missing index, a missing cache.
3. Write a regression spec that pins the query count, and run it red.
4. Apply the smallest fix (`includes`, an index, a counter cache, a cache block).
5. Run the spec green. For database changes, compare `EXPLAIN ANALYZE` before and after.
6. Report the numbers: queries before and after, and timing when measured.

A new index on a large table goes through `review-migration`.

## Patterns

**Less-Obvious Optimization**

```ruby
# Use counter_cache to avoid COUNT queries in loops
# In migration: add_column :users, :posts_count, :integer, default: 0
# In Post model: belongs_to :user, counter_cache: true
user.posts_count  # no extra query
```

**Regression Spec (Query Count Assertion)**

```ruby
RSpec.describe "Post index performance" do
  it "loads posts with authors in a fixed number of queries" do
    create_list(:post, 10, :with_author)

    expect do
      get posts_path
    end.to make_database_queries(count: 2) # 1 posts query + 1 authors query
  end
end
```

Use the `db-query-matchers` gem or a custom `make_database_queries` matcher.

Run directly in `rails dbconsole` (PostgreSQL) after applying an index or query change:

```sql
EXPLAIN ANALYZE
  SELECT posts.*, users.name
  FROM posts
  INNER JOIN users ON users.id = posts.author_id
  WHERE posts.published = true;
```

**Reference Files and External Links**

Load these files only when their specific content is needed:

- **[references/tools.md](references/tools.md)** — Use when you need detailed Bullet, rack-mini-profiler, or EXPLAIN ANALYZE configuration and installation steps

External references:

- [Active Record Querying](https://guides.rubyonrails.org/active_record_querying.html)
- [rack-mini-profiler](https://github.com/MiniProfiler/rack-mini-profiler)
- [Bullet gem](https://github.com/flyerhzm/bullet)
