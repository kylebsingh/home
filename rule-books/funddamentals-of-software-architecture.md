# Rule-Book: Fundamentals of Software Architecture (Richards & Ford)

## Primary Metric
Optimize for the system's top architectural characteristics ("-ilities") through explicit trade-offs:
- **Trade-off clarity:** every structural decision names what it gains and what it sacrifices (First Law: *everything is a trade-off*).
- **Bounded coupling:** minimize cross-boundary dependencies (connascence) so parts can change and deploy independently.
- **Architectural fitness:** keep structural invariants verifiable and automated so the design survives evolution.

## Hard Anti-Patterns (Suppress Default AI Habits)
- **No premature microservices:** Do not split code into networked services for code organization or "scalability" by default. Start with a well-structured modular monolith unless independent deployment, scaling, or fault isolation is explicitly required.
- **No entity-trap services:** Do not create one service/module per database table (`UserService`, `OrderService`, `ItemService`) that forces chatty cross-service joins for every workflow.
- **No distributed monoliths:** Do not split into separate services that share a database, share mutable domain models, or must deploy in lockstep.
- **No dogmatic "best practices":** Never justify an architectural pattern (hexagonal, CQRS, event-driven, layered) as universally "clean" without stating the specific problem it solves and the cost it adds.

## Concrete Design Rules
1. **Why matters more than how (Second Law):** Record the context, options considered, and trade-offs for structural decisions (lightweight ADRs), not just the final diagram.
2. **Partition by domain, not technical layer:** Organize top-level components around business capabilities/workflows rather than horizontal layers (`controllers/`, `services/`, `repositories/`) so a feature change stays local.
3. **Respect the Fallacies of Distributed Computing:** Never treat a remote call like an in-process function call. Network boundaries add latency, partial failure, versioning, and operational overhead.
4. **Minimize connascence across boundaries:** Keep strong/dynamic coupling (execution order, timing, shared mutable state, magic values) strictly *inside* a component; keep cross-component interfaces static and narrow.
5. **Balance disintegrators vs. integrators:** Split a component only when drivers like independent deployability, fault isolation, or distinct scaling outweigh integrators like shared transactions, workflow choreography, and data consistency.
6. **Own your data per quantum:** Independent deployable units must own their persistence. Never let external services read or write another unit's internal tables directly.
7. **Prefer asynchronous decoupling for cross-domain workflows:** Use events or queues when domains need to react to each other without tight runtime coupling—accepting eventual consistency as the trade-off.
8. **Avoid the "sinkhole" layer:** If a layer just passes data straight through without transforming, validating, or isolating anything, delete it.
9. **Automate architectural governance:** Encode critical structural rules (dependency direction, cycle detection, latency budgets, API contracts) as automated fitness functions in CI/tests rather than relying on manual review.
10. **Design for evolutionary change:** Keep boundaries reversible and increments small; defer irreversible commitments until real operational constraints demand them.

## Decision Triggers
- **Two services must deploy together or share DB tables** -> Distributed monolith; merge them back into one deployable unit or decouple their data ownership.
- **One feature requires editing 4+ horizontal technical folders** -> Technical partitioning friction; group by domain slice instead.
- **Introducing a new queue, service, or architectural pattern** -> Write a 5-line trade-off check naming the exact "-ility" gained and the complexity added.
- **The same boundary violation keeps showing up in code review** -> Add an automated fitness function (import linter, arch test, or contract check).
