# Activity 6.4 — Instructor Answers

## Activity framing

Students port a Ruby 2.7 CLI to modern Ruby using a three-role multi-agent workflow. The deliverable is the **workflow**, not a finished port. Most students will not finish. That is by design.

## Reference multi-agent decomposition

### Planner output (expected shape)

A dependency-ordered work list. The ports must respect this partial order:

1. `lib/library/book.rb` — no internal deps
2. `lib/library/member.rb` — no internal deps
3. `lib/library/catalog.rb` — depends on `Book`
4. `lib/library/checkout_log.rb` — depends on nothing internal (strings only)
5. `lib/library/storage.rb` — depends on `Catalog` and `CheckoutLog`
6. `lib/library/cli.rb` — depends on all of the above
7. `lib/library.rb` — trivial, wire-up only

### Worker parallelization — what is safe

- **Parallel stream A**: `Book` + `Member` can port simultaneously (disjoint files, no interaction)
- **Parallel stream B**: `CheckoutLog` can port simultaneously with stream A (pure string keys, no `Book` dep)
- **Sequential**: `Catalog` waits on `Book`. `Storage` waits on both `Catalog` and `CheckoutLog`. `CLI` waits on everything.

Typical good plan = 2 parallel worker rounds:
- Round 1: Book, Member, CheckoutLog in parallel (3 workers)
- Round 2: Catalog, Storage in parallel (2 workers)
- Round 3: CLI + top-level `library.rb` (1 worker)

### Verifier behavior

After each merge into the working branch:

1. Run `rake test` — must be 12 runs, 0 failures, 0 errors
2. Spot-check the diff against the style skill:
   - No remaining hash rockets
   - `# frozen_string_literal: true` at the top of every touched file
   - `return` removed from single-expression methods
   - Appropriate use of `tally` / `filter_map` / `Data.define`
3. Flag any semantic change (e.g., switching public method signatures) as a port violation

## Reference `~/.claude/skills/modern-port-style.md`

Students are expected to produce a style skill (or inline style doc) with roughly this content:

```markdown
---
name: modern-port-style
description: Idiomatic modern-Ruby porting rules for the library checkout port.
---

When porting legacy Ruby 2.7 code to modern Ruby:

- Add `# frozen_string_literal: true` at the top of every .rb file
- Use symbol hash keys: `{ name: "x" }`, never `{ :name => "x" }`
- Use keyword args for any method with 3+ parameters, or where args are not obvious
- Replace mutable value objects (`attr_accessor` on a record) with `Data.define`
- Use `tally` instead of `Hash.new { |h, k| h[k] = 0 }` counting
- Use `group_by` instead of `Hash.new { |h, k| h[k] = [] }` grouping
- Use `filter_map` for `select { ... }.map { ... }` chains
- Use string interpolation `"#{x}"`, not `+` concatenation
- Use `File.write(path, content)` / `File.read(path)` — not explicit `open` blocks
- Use `x.empty?`, `x.nil?`, truthiness — not `.length == 0` or `== nil`
- Drop explicit `return` on single-expression methods
- Use `each_with_object` or `filter_map` instead of `each_with_index` accumulators
```

## Grading rubric

- [ ] Planner produced a **written** decomposition before any worker started
- [ ] Workers operated on **disjoint files** (check commit history for collisions)
- [ ] Verifier ran after **each merge**, not just at the end
- [ ] `rake test` was green at every checkpoint (no red merges to main working branch)
- [ ] Student has a `modern-port-style.md` skill **or** an inline style doc
- [ ] Commit messages follow Conventional Commits (`port:`, `test:`, `chore:`, etc.)

Bonus:

- [ ] Student wrote one characterization test before porting to catch regressions the existing tests would miss
- [ ] Verifier caught at least one legitimate regression during the session

## Common failure modes

- **Workers picking overlapping files.** Two workers both pick `catalog.rb` → merge conflict. Planner did not enforce disjointness.
- **No verifier.** Students skip running `rake test` between merges; regressions stack silently and surface all at once.
- **Wrong order.** Porting `cli.rb` before its dependencies — tests break immediately because the CLI references old signatures on freshly-modernized classes.
- **Treating it as crisis-fix.** Students dive in and start editing without a plan. This defeats the point of the activity. Redirect them to produce the planner output first.
- **Chasing LOC reduction.** Students sometimes rewrite beyond idiom changes, altering semantics. The test suite is the contract — fail them on this.

## Starting state (for your reference)

- 13 `.rb` files total (7 in `lib/`, 5 in `test/`, 1 in `bin/`)
- ~380 lines in `lib/`
- 12 tests, 33 assertions, all green on Ruby 2.6+ / 2.7+
- Legacy signals present: 10+ hash rockets, 0 `frozen_string_literal` comments, mutable `attr_accessor` value objects, pre-2.7 Enumerable patterns, explicit `return`, string concatenation
