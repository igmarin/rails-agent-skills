# Versioning Strategies Comparison

Compare URL path vs header-based versioning approaches.

## URL Path Versioning

**Format:** `/api/v1/users`, `/api/v2/users`

### Pros

- Simple and explicit
- Easy to test and debug
- Cache-friendly
- API documentation generators support it well

### Cons

- URL changes with each version
- Breaking REST "permanent URL" principle
- Clients must update URLs

### Best For

- Public APIs with external consumers
- APIs where version must be obvious
- Simple deployment and testing

## Header Versioning

**Format:** `Accept: application/json; version=2`

### Pros

- Clean URLs (no version in path)
- More "RESTful"
- Easy to add version negotiation
- URL bookmarks remain valid across versions

### Cons

- Harder to test (must set headers)
- Not visible in URL
- Some caching proxies may ignore headers
- More complex client implementation

### Best For

- Internal APIs
- APIs with sophisticated clients
- When URL stability is important

## Recommendation

**Use URL path versioning for most Rails APIs.** It's simpler, more explicit, and easier to maintain. Only use header versioning when URL stability is a critical requirement.

## Hybrid Approach

Use fixed namespaced routes for versioned URLs and the
[allowlisted header concern](../EXAMPLES.md#header-versioning-concern) for the
unversioned URL. If both forms can select a version on one route, define their
precedence and resolve the selected identifier through the same fixed allowlist.
Reject an unsupported value from either source.
