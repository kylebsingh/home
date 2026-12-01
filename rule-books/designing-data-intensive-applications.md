# Rule-Book: Designing Data-Intensive Applications (Kleppmann)

## Primary Metric
Design data systems where correctness holds under real-world failure, scale, and evolution:
- **Explicit data contracts:** clear source of truth, durability/visibility points, and consistency guarantees.
- **Failure-first correctness:** safe under crashes, timeouts, retries, duplicates, reordering, and partial failure.
- **Workload-matched evolution:** storage, partitioning, and schemas aligned to actual access patterns and rolling upgrades.

## Hard Anti-Patterns (Suppress Default AI Habits)
- **No local-machine illusions:** Never design distributed writes, reads, queues, caches, or replicas as if they are local, ordered, fresh, and exactly once.
- **No unguarded dual-writes:** Do not write to a primary store and separately update a cache, index, or queue without an atomic outbox, CDC, or explicit repair/rebuild path.
- **No wall-clock ordering or bare locks:** Never use local timestamps to order distributed events or resolve conflicts, and never rely on distributed locks without lease semantics and fencing tokens.
- **No unmeasured scaling or blind retries:** Do not add retries without idempotency, and never introduce sharding, consensus, or distributed transactions without concrete load metrics or strict invariant proof.

## Concrete Design Rules
1. **Single source of truth, rebuildable derived state:** Designate one canonical owner per dataset. Treat caches, search indexes, read models, and materialized views as derived data with explicit propagation, lag visibility, and rebuild/repair paths.
2. **Define write and failure semantics:** Distinguish *accepted*, *persisted*, *applied*, and *durable* success. Treat timeouts, crashes, partial writes, and unknown downstream outcomes as normal control flow.
3. **Make all work retry- and replay-safe:** Design commands, jobs, consumers, and batch/stream pipelines for at-least-once delivery using deduplication keys, natural idempotency, or an explicit transactional recovery contract.
4. **Scope ordering tightly:** Preserve only the ordering the business logic actually requires (per key, entity, or partition) rather than imposing global order.
5. **Evolve schemas as mixed-version contracts:** Keep APIs, events, enums, and DB migrations forward- and backward-compatible across old/new readers, writers, stored data, and in-flight messages.
6. **Match storage and layout to workload:** Quantify request rates, access patterns, contention, and tail latency before choosing storage engines, indexes, or separating OLTP from OLAP.
7. **Make replication guarantees explicit:** Before routing reads to replicas or using async replication, specify required guarantees (read-your-writes, monotonic reads, consistent prefix) and conflict-resolution rules.
8. **Partition for locality and skew:** Choose partition keys around access and consistency locality; account for hot keys, rebalancing, secondary indexes, and cross-partition costs.
9. **Map isolation to specific invariants:** Identify which anomalies (lost updates, write skew, phantoms) break business rules and prevent them with atomic conditional writes, locks, or serializable isolation—not app-level `if` checks.
10. **Use consensus only when agreement is mandatory:** Apply linearizability, total order broadcast, or atomic commit only where strict coordination is required and the latency/availability cost is acceptable.
11. **Design recomputable batch and stream pipelines:** Separate immutable fact-based events from commands; define checkpoints, event time vs. processing time, late-data handling, and source-to-sink recovery.
12. **Align service boundaries with data ownership:** Keep tightly consistent business concepts in one owner; avoid splitting data across services in ways that force chatty cross-service joins on hot paths.

## Decision Triggers
- **Changing a write path** -> State the source of truth, durability/visibility point, downstream effects, and behavior on timeout or unknown success.
- **Adding a cache, index, or read model** -> Define ownership, propagation lag, staleness tolerance, write cost, and cold-start rebuild/repair path.
- **Changing a schema, API, enum, or event payload** -> Verify mixed-version compatibility for old/new readers, writers, stored data, and in-flight messages.
- **Adding retries, queues, consumers, or CDC** -> Prove duplicate, replay, ordering, and side-effect safety before shipping.
- **Routing reads to replicas or weakening isolation** -> Map the exact anomaly (stale read, lost update, write skew) to the business invariant it can break, and add CAS, versioning, locks, or stronger guarantees.
- **Partitioning data or using distributed locks/leases** -> Check hot-key skew and cross-partition queries; define clock assumptions, quorum semantics, and fencing tokens.
