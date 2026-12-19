<!-- Ideolect · Securenetes | securenetes-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect) -->
# Answer key format (`sets/<set>/answers.yaml`)

```yaml
set: web-juice            # unique name
target: target/compose.yaml
bugs:
  - id: JUICE-001         # stable id inside the set
    class: idor           # the core's bug class names
    cwe: CWE-639
    attack: T1190
    where: "GET /rest/basket/{id}"
    proof: canary         # canary | differential | callback | cross-account
```

A run's finding matches a bug when class and where match. Unmatched findings count against precision.

---
<sub>Ideolect · Securenetes</sub>
