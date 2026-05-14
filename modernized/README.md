# Modernized (Reference)

**Don't open this folder until you've done your own port.**

This is what the library checkout tracker looks like after the Activity 6.4 multi-agent port, targeting Ruby 3.2+. It's one valid endpoint, not *the* endpoint.

## What's here

- `lib/`, `test/`, `bin/`, `Gemfile`, `Rakefile` — the ported code. Parallel structure to the legacy root.
- `PORT_LOG.md` — the skill the student wrote, the subagent prompts they used, and the dependency-ordered plan the planner produced.

## How to use this folder

After you finish (or time out on) your own port:

1. Compare `modernized/lib/library/book.rb` to your `book.rb`. How did you each handle the `to_h` / `from_h` pair?
2. Read `PORT_LOG.md` and ask: did my run match this shape? If not — where did I cut the workflow, and why?
3. Note anything your port does *better*. This is a reference, not a ceiling.

## Running this folder

Requires Ruby 3.2 or newer (for `Data.define`, shorthand hash literals, endless method defs).

```
cd modernized
bundle install
rake test
bin/library add "1984" "Orwell"
bin/library list
```
