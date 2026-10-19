# Private state hidden inside ordinary Python objects

October 16, 2026, America/Regina. A programming ownership repair, not a new sensation, thinking rule or policy. The wider human-sensation scope in section 42 remains open.

## Reproduced gaps

The section-40 guard followed many nested objects, but its alternatives skipped some real writable storage. A Python instance can have both ordinary attributes and declared slots. Private slot names are changed by Python, and an inherited slot can be shadowed by another slot of the same name. The earlier traversal missed those cases. Two different objects could also share their attribute dictionary while its present values were immutable.

Scalar/container subclasses can have extra writable attributes. An undecorated child of a frozen dataclass can acquire writable state even though it inherits the parent's frozen metadata. Structured NumPy scalars can hold object-valued fields or reference another array's storage. Those were additional uncovered paths.

The original source produces **13 failing counterexamples and five passing controls** in 18 new cases. This demonstrates programming gaps, including an actual controller attachment and restored private-view boundary. It does not establish that the production simulation ran a collective mind; normal people runs remain blocked. Original source, failed XML and the exact tested replacement are preserved separately.

## Repair

The guard examines supported container contents, ordinary instance storage and declared slot descriptors independently. It checks each slot's declaring class, including private names and shadowed inherited storage, without inventing missing values or invoking a same-name property. Shared writable attribute dictionaries are private state too.

An immutable-profile exception now requires a class's own explicit frozen dataclass metadata. Ordinary subclasses of scalar/container types are checked for writable instance state. Structured NumPy records retain their actual storage view for overlap checks, and their object-valued fields are traversed. Independent objects with equal values, one person's internal cycles, and genuinely immutable shared profiles remain allowed.

No random draw, sensory event, memory rehearsal, choice, biological coefficient, time allowance or resource is added. This is an engine invariant at checked boundaries, not a constraint invented inside a person's life.

## Verification and application scope

The 112-source/four-data-file staged snapshot contains 110 Python and two HTML files. Only `private_state.py` changes among existing source files; `tests/test_private_instance_state.py` is added. The snapshot was frozen before the complete suite; focused tests used the same final source. Actual XML counts and duration are recorded in `verification.json` and `application.json`, not inferred from this document.

The original sandbox suite and render diagnostic encountered temporary-folder setup errors. Their XML/output remain preserved. A separate approved retry uses a new temporary test directory and a separate successful XML/output name; no failed result is overwritten or described as a passing test. Working-copy application is conditional on a completely passing retry, a successful fresh generated-world trace and an unchanged source baseline.

The generated-world example repeats selected liquid transfers, load/context/working/episodic operations and a mid-second-drink checkpoint using a fixture whose private instruction state is in a hybrid slot. Differently partitioned continuation must match, material/body residuals must remain zero and the second person must receive no copied observation or trace. An intentional slot-storage alias after checkpoint restoration must be rejected before a private view or mutation. Commands and profiles remain synthetic; the example is not a production human chooser.

This remains a supported-state traversal, not a Python security sandbox. Arbitrary globals, closures, class-level storage, weak references, opaque extension state and direct operations outside checked interfaces are not certified. The guard does not close the production raw-retention boundary or validate human forgetting. Whole-person sensing, attention, affect, motivation, deliberation, learning through making, social participation and populated long histories remain unfinished. No new population entry point is enabled.
