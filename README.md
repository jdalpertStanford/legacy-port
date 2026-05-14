# Library Checkout (Legacy — Ruby 2.7)

A small book checkout tracker CLI, written in Ruby 2.7 idioms from circa 2019. Works. Passes its tests. Reads... aged.

## Run it

```
bundle install     # no external deps required; included for muscle memory
rake test          # should pass on any Ruby 2.7+
```

## Usage

```
bin/library add "1984" "Orwell"
bin/library checkout "1984" "alice@example.com"
bin/library list
bin/library return "1984"
bin/library history "1984"
```

State is persisted to `library.yml` in the working directory (override with `LIBRARY_DB=path/to/file.yml`).

## What you'll do (Activity 6.4)

Port this to modern Ruby using a multi-agent workflow:

1. **Planner subagent** — decompose the port into independent work items
2. **Worker subagents** — port modules in parallel (they must not collide)
3. **Verifier subagent** — confirm `rake test` still green after each merge

The test suite is the CONTRACT. Every port preserves semantic equivalence.

The deliverable is the **workflow**, not finishing the port. You will not finish. That's fine.

## Reference endpoint — don't peek early

A `modernized/` folder at the top level contains a reference port (one valid endpoint, not *the* endpoint), plus a `PORT_LOG.md` documenting the skill the student wrote and the exact subagent prompts used. **Do not open it until you've done your own port.** Comparing before you've tried teaches you the answer; comparing after teaches you where your workflow cracked.

## Starting hints — dated idioms you'll find

- Old hash rocket syntax: `{ :name => "x" }`
- Explicit `return` on one-liners
- Pre-2.7 Enumerable patterns (no `filter_map`, no `tally`)
- No `# frozen_string_literal: true` magic comments
- Mutable value objects with `attr_accessor`
- `Hash.new { |h, k| h[k] = [] }` in place of `group_by` / `tally`
- `Array(x).length == 0` instead of `x.empty?`
- `unless x == nil` instead of `if x`
- String concat with `+` instead of interpolation
- `File.open(path, 'w') { |f| f.write(...) }` instead of `File.write`
