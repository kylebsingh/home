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

## Concrete Design Rules
1. **Deep modules:** Expose a small interface that hides substantial internal complexity.
2. **Pull complexity downward:** Absorb edge cases, normalization, retries, and bookkeeping inside the owning module—even if its internals get slightly harder—so call sites stay trivial.
3. **One owner per volatile decision:** Storage formats, wire protocols, caching, and data layouts belong to one module. Never leak them across boundaries.
4. **Define errors out of existence:** Prefer types and interfaces that make invalid states unrepresentable over defensive `if` checks and exceptions at every call site.
5. **Separate general from special:** Keep the common path automatic and clean; isolate rare edge cases rather than polluting core logic with conditionals.
6. **When splitting IS right:** Extract a boundary only if it hides a messy implementation, isolates a distinct policy/special case, or eliminates duplicated knowledge across callers.
7. **Names reveal abstraction:** Name things for *what* they represent, not *how* they work. Struggling to name a symbol usually means the boundary is wrong.
8. **Comments explain *why*:** Document invariants, non-obvious contracts, trade-offs, and cross-module constraints.
9. **Test public contracts:** Test behavior through stable public APIs. Never widen visibility or break encapsulation just to make unit testing easier.
10. **Measure before optimizing:** Never trade module depth or clarity for performance without profiling evidence; hide optimizations behind stable interfaces.

## Decision Triggers
- **Change touches 3+ files for one concept** -> Information is leaked; consolidate the shared knowledge into one deeper module.
- **Function only forwards arguments or transforms a type slightly** -> Shallow module; inline or merge it into its caller/owner.
- **Caller must call A, then B, then C in order** -> Temporal coupling; collapse into one atomic operation.
- **Adding a boolean flag or `if (mode == ...)`** -> Check if the owning module should expose two clearer operations or handle the case internally.
