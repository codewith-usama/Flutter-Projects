# Phase 1 Results

Measured on 2026-09-28.

## Build

- Flutter: 3.44.6 stable
- Dart: 3.12.2
- Release APK: 56.0 MB
- Seeded SQLite database: 118,784 bytes (approximately 116 KB)
- Offline operation: yes; no runtime API or LLM calls

## Knowledge base

- Entities: 100
- Properties: 106
- Entity-property relationships: 1,975
- Categories represented: animal, plant, place, food, object, technology, vehicle, person, sport, character, nature
- Knowledge validation: 0 errors and 16 actionable warnings (rare, unused, or identical-profile properties/entities)

Missing relationships remain neutral (`0.5`) instead of being interpreted as false. Explicit knowledge uses probabilities and supports per-relationship confidence.

## Deterministic simulation

- Correct: 100 / 100
- Accuracy: 100.0%
- Failure rate: 0.0%
- Average turns: 10.47
- Median turns: 10
- P90: 16
- P95: 19

### Five-percent adjacent-answer noise

- Correct: 99 / 100
- Accuracy: 99.0%
- Failed: Wolf
- Average turns: 10.61
- Median turns: 10
- P90: 16
- P95: 19

Noise is deterministic for a fixed seed and shifts an answer by one strength level (for example, yes to probably), which approximates mild user uncertainty rather than arbitrary contradiction.

## Hardest entities

1. Wolf — 20 turns
2. Fox — 20 turns
3. Giraffe — 20 turns
4. Koala — 20 turns
5. Giant Panda — 19 turns
6. Kangaroo — 18 turns
7. Cheetah — 17 turns
8. Chimpanzee — 17 turns
9. Leopard — 16 turns
10. Elephant — 16 turns
11. Pasta — 16 turns
12. Chocolate — 15 turns
13. Cake — 14 turns
14. Penguin — 14 turns
15. Falcon — 13 turns
16. Car — 13 turns
17. Truck — 13 turns
18. Bus — 13 turns
19. Airplane — 13 turns
20. Sandwich — 13 turns

## Question utilization

Most used properties in the deterministic suite:

1. `object` — 100
2. `animal` — 63
3. `food` — 38
4. `place` — 37
5. `four_legs` — 25
6. `sport` — 25
7. `technology` — 25
8. `aquatic` — 24
9. `mammal` — 21
10. `located_asia` — 20

Least used among properties selected at least once:

- `produces_light` — 1
- `located_europe`, `scientist`, `electronic`, `writes`, `volcanic`, `nature`, `has_trunk`, `mountain`, and `desert` — 2 each

## Performance

For 250 fresh engines over the 100-entity dataset, measuring engine initialization, first-question selection, one Bayesian update, and next-action selection:

- Average: 2.04 ms
- P95: 2.12 ms
- Target: under 100 ms preferred

Database reads are cached for the active application session.

## Verification

- `flutter analyze`: no issues
- `flutter test`: all tests pass
- Release Android APK builds successfully
- Covered: entropy, Bayesian updates, probability floor, ranking, information-gain selection, repeat avoidance, guess thresholds, correct/wrong guesses, turn limit, knowledge validation, deterministic simulation, noisy simulation, and a Home → Start → Answer widget flow

## Known limitations

- The curated dataset is intentionally small. Results do not predict accuracy after large-scale entity expansion.
- A few similar entities have identical or nearly identical property profiles. Wrong-guess recovery handles them, but better distinguishing properties should reduce late guesses.
- The simulator uses the same curated property probabilities as the engine. Human interpretation will introduce broader noise than the current adjacent-answer model.
- The first schema version seeds from compiled Dart data. A prebuilt database or versioned JSON ingestion pipeline will be preferable when the dataset grows.
- iOS, desktop, and web release artifacts were not measured in this pass.
- The release APK includes the Flutter runtime; the knowledge database itself adds only about 116 KB after first-run seeding.

## Recommended Phase 2 changes

1. Add discriminating facts for the hardest and identical-profile entity pairs before increasing entity count.
2. Expand in measured stages (300, 1,000, 5,000), keeping simulation gates at every stage.
3. Add a versioned ingestion/normalization pipeline behind `KnowledgeRepository`; keep the engine source-agnostic.
4. Collect opt-in aggregate correction signals before tuning priors and answer likelihoods.
5. Add stronger contradiction-noise simulations and calibration metrics, not just top-1 accuracy.
6. Ship a prebuilt indexed SQLite database once seed parsing or install-time writes become material.
