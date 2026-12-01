# Rule-Book: A Philosophy of Software Design (Ousterhout)

## Primary Metric
Minimize total complexity:
- **Cognitive load:** fewest facts a reader must hold in mind to make a safe change.
- **Change amplification:** one logical change touches as few files and symbols as possible.
- **Unknown unknowns:** make dependencies and invariants explicit in types and contracts.

## Hard Anti-Patterns (Suppress Default AI Habits)
- **No shallow abstractions:** Do not create pass-through methods, thin wrappers, single-use helpers, or extra service layers where the interface is nearly as complex as the implementation. Inline them.
- **No temporal splitting:** Do not split code by execution order (`prepare`/`process`/`finalize`) or line count. Split only when each side owns a distinct, independently understandable responsibility.
- **No leaky knobs:** Do not add mode flags, boolean parameters, or config options that force callers to know internal behavior.
- **No narrating comments:** Never restate what the code does. If code needs a comment to explain *how* to use it safely, simplify the interface or encode the rule in types.
- **No comments as storage:** No commented-out code (version control keeps it), and no `TODO` without a link to an issue.
- **No grab-bag modules:** Never name a module `shared`, `utils`, `common`, `helpers`, or `misc`. A module that can only be named for who uses it holds more than one responsibility; split it by what each part represents.
- **No unchecked assertions in domain code:** No non-null (`!`) or type (`as`) assertions to silence the compiler. If you are sure a value exists, make the type say so.
- **No dense lines:** One idea per line. Stay within the repo formatter's limit, or 120 characters where there is none.

## Concrete Design Rules
1. **Deep modules:** Expose a small interface that hides substantial internal complexity.
2. **Pull complexity downward:** Absorb edge cases, normalization, retries, and bookkeeping inside the owning module—even if its internals get slightly harder—so call sites stay trivial.
3. **One owner per volatile decision:** Storage formats, wire protocols, caching, and data layouts belong to one module. Never leak them across boundaries.
4. **Define errors out of existence:** Prefer types and interfaces that make invalid states unrepresentable over defensive `if` checks and exceptions at every call site.
5. **Separate general from special:** Keep the common path automatic and clean; isolate rare edge cases rather than polluting core logic with conditionals.
6. **When splitting IS right:** Extract a boundary only if it hides a messy implementation, isolates a distinct policy/special case, or eliminates duplicated knowledge across callers.
7. **Names reveal abstraction:** Name things for *what* they represent, not *how* they work. Struggling to name a symbol usually means the boundary is wrong.
8. **Comments explain *why*:** Document invariants, non-obvious contracts, trade-offs, and cross-module constraints.
   - **Placement:** Document the public interface (exported symbols and the module's opening comment). Inside function bodies, comment only what is non-obvious.
   - **Opening comment:** It states only the module's responsibility, the decision it hides, and what callers may rely on. It does not list fields, steps, or screen contents, and names at most two other modules.
   - **Length:** A comment is one or two sentences. If it needs a paragraph, the code or the interface is too complex; fix that instead.
   - **Freshness:** A change in behavior updates or deletes every comment describing it, in the same change. A wrong comment is worse than none.
   - **Narration:** A comment that would need editing when internals change but behavior does not is narration; cut it.
9. **Test public contracts:** Test behavior through stable public APIs. Never widen visibility or break encapsulation just to make unit testing easier.
10. **Measure before optimizing:** Never trade module depth or clarity for performance without profiling evidence; hide optimizations behind stable interfaces.
11. **Design it twice:** For any new interface, sketch a second, substantially different design before choosing. Put the rejected design, and why it lost, in the PR description.
12. **Comment first:** Write a new module's opening comment before its code. If you cannot state what it hides in two sentences, the boundary is wrong.
13. **Exports are contracts:** Every symbol a package entry point exports is public API. Before exporting a helper so callers can compute something, consider precomputing that value on the type the callers already receive.

## Decision Triggers
- **Change touches 3+ files for one concept** -> Information is leaked; consolidate the shared knowledge into one deeper module.
- **Function only forwards arguments or transforms a type slightly** -> Shallow module; inline or merge it into its caller/owner.
- **Caller must call A, then B, then C in order** -> Temporal coupling; collapse into one atomic operation.
- **Adding a boolean flag or `if (mode == ...)`** -> Check if the owning module should expose two clearer operations or handle the case internally.
- **Interface has more than ~15 members, or over a third of them only forward** -> Wide, not deep. Split it into cohesive sub-objects the module composes; do not re-export their verbs one by one.
- **Same nullable dependency checked in 3+ methods (`if (!x) return`)** -> A special state is leaking into the common path. Model it once: a null object or a state type chosen when the dependency resolves.
- **A boolean passes through 2+ function signatures** -> Replace it with a named union or enum that says what the cases mean.
- **Every call site passes a literal `true` or `false`** -> Split the function into two named operations.
