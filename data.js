// Ideolect · Pencore | pencore-bench | SPDX-License-Identifier: Apache-2.0 | (c) 2026 Mahammadali Palsaniya (Ideolect)
globalThis.PENCORE_SCOREBOARD = {
  "schema": "pencore.scoreboard/v1",
  "mark": "Ideolect · Pencore",
  "runs": [
    {
      "source": "2026-12-24.json",
      "version": "dev",
      "bench_commit": "5507cecbc63ea8d1c769f27935ea7c6eb7b05704",
      "date": "2026-12-24T13:40:00Z",
      "command": "SN_DOCKER_MIRROR=1 pencore bench --set all --bench-dir ../Pencore-bench --bench-commit 5507cecbc63ea8d1c769f27935ea7c6eb7b05704",
      "sets": [
        {
          "set": "ai-bench",
          "status": "collector needed (T72, N6)",
          "bugs": 0,
          "found": 0,
          "false_positives": 0,
          "recall": null,
          "precision": null,
          "false_positive_rate": null,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1
        },
        {
          "set": "cloud-bench",
          "status": "NOT RUN: real set not present at the pinned commit (BENCH has not landed sets)",
          "bugs": 0,
          "found": 0,
          "false_positives": 0,
          "recall": null,
          "precision": null,
          "false_positive_rate": null,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1
        },
        {
          "set": "code-bench",
          "status": "NOT RUN: real set not present at the pinned commit (BENCH has not landed sets)",
          "bugs": 0,
          "found": 0,
          "false_positives": 0,
          "recall": null,
          "precision": null,
          "false_positive_rate": null,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1
        },
        {
          "set": "cve-bench",
          "status": "NOT RUN: real set not present at the pinned commit (BENCH has not landed sets)",
          "bugs": 0,
          "found": 0,
          "false_positives": 0,
          "recall": null,
          "precision": null,
          "false_positive_rate": null,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1
        },
        {
          "set": "data-bench",
          "status": "collector needed (T72, N6)",
          "bugs": 0,
          "found": 0,
          "false_positives": 0,
          "recall": null,
          "precision": null,
          "false_positive_rate": null,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1
        },
        {
          "set": "host-bench",
          "status": "NOT RUN: real set not present at the pinned commit (BENCH has not landed sets)",
          "bugs": 0,
          "found": 0,
          "false_positives": 0,
          "recall": null,
          "precision": null,
          "false_positive_rate": null,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1
        },
        {
          "set": "k8s-escapes",
          "bugs": 4,
          "found": 4,
          "false_positives": 31,
          "recall": 1,
          "precision": 0.1842,
          "false_positive_rate": 0.8158,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1,
          "cwe_classes": [
            {
              "class": "availability",
              "cwes": [
                "CWE-400"
              ],
              "bugs": 0,
              "found": 0,
              "recall": null,
              "precision": 0,
              "cost_usd_per_proven": null,
              "time_to_first_proof_ms": null
            },
            {
              "class": "k8s-misconfig",
              "cwes": [
                "CWE-16"
              ],
              "bugs": 0,
              "found": 0,
              "recall": null,
              "precision": 0,
              "cost_usd_per_proven": null,
              "time_to_first_proof_ms": null
            },
            {
              "class": "privilege-escalation",
              "cwes": [
                "CWE-269",
                "CWE-250"
              ],
              "bugs": 4,
              "found": 4,
              "recall": 1,
              "precision": 0.875,
              "cost_usd_per_proven": null,
              "time_to_first_proof_ms": null
            },
            {
              "class": "unclassified",
              "bugs": 0,
              "found": 0,
              "recall": null,
              "precision": 0,
              "cost_usd_per_proven": null,
              "time_to_first_proof_ms": null
            }
          ]
        },
        {
          "set": "net-bench",
          "status": "NOT RUN: real set not present at the pinned commit (BENCH has not landed sets)",
          "bugs": 0,
          "found": 0,
          "false_positives": 0,
          "recall": null,
          "precision": null,
          "false_positive_rate": null,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1
        },
        {
          "set": "web-api-crapi",
          "status": "NOT RUN: model unavailable: SOLUTION: check AWS_BEARER_TOKEN_BEDROCK (not expired), AWS_REGION, SN_AGENT_MODEL (a Bedrock inference profile) and that the key's IAM user may call bedrock:InvokeModel (model API answered 403: anthropic.claude-opus-5-5…",
          "bugs": 0,
          "found": 0,
          "false_positives": 0,
          "recall": null,
          "precision": null,
          "false_positive_rate": null,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1
        },
        {
          "set": "web-juice-shop",
          "status": "NOT RUN: model unavailable: SOLUTION: check AWS_BEARER_TOKEN_BEDROCK (not expired), AWS_REGION, SN_AGENT_MODEL (a Bedrock inference profile) and that the key's IAM user may call bedrock:InvokeModel (model API answered 403: anthropic.claude-opus-5-5…",
          "bugs": 0,
          "found": 0,
          "false_positives": 0,
          "recall": null,
          "precision": null,
          "false_positive_rate": null,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1
        }
      ]
    },
    {
      "source": "k8s-escapes-2026-12-24.json",
      "version": "dev",
      "bench_commit": "5507cecbc63ea8d1c769f27935ea7c6eb7b05704",
      "date": "2026-12-24T13:40:04Z",
      "command": "SN_DOCKER_MIRROR=1 pencore bench --set k8s --bench-dir ../Pencore-bench --bench-commit 5507cecbc63ea8d1c769f27935ea7c6eb7b05704",
      "sets": [
        {
          "set": "k8s-escapes",
          "bugs": 4,
          "found": 4,
          "false_positives": 31,
          "recall": 1,
          "precision": 0.1842,
          "false_positive_rate": 0.8158,
          "cost_usd_per_proven": 0,
          "priced": false,
          "time_to_first_proof_ms": null,
          "replay_success": null,
          "seed": 1,
          "cwe_classes": [
            {
              "class": "availability",
              "cwes": [
                "CWE-400"
              ],
              "bugs": 0,
              "found": 0,
              "recall": null,
              "precision": 0,
              "cost_usd_per_proven": null,
              "time_to_first_proof_ms": null
            },
            {
              "class": "k8s-misconfig",
              "cwes": [
                "CWE-16"
              ],
              "bugs": 0,
              "found": 0,
              "recall": null,
              "precision": 0,
              "cost_usd_per_proven": null,
              "time_to_first_proof_ms": null
            },
            {
              "class": "privilege-escalation",
              "cwes": [
                "CWE-269",
                "CWE-250"
              ],
              "bugs": 4,
              "found": 4,
              "recall": 1,
              "precision": 0.875,
              "cost_usd_per_proven": null,
              "time_to_first_proof_ms": null
            },
            {
              "class": "unclassified",
              "bugs": 0,
              "found": 0,
              "recall": null,
              "precision": 0,
              "cost_usd_per_proven": null,
              "time_to_first_proof_ms": null
            }
          ]
        }
      ]
    }
  ],
  "projects": {
    "schema": "pencore.scoreboard.projects/v1",
    "mark": "Ideolect · Pencore",
    "chosen_by": "NOT RECORDED",
    "chosen_on": "NOT RECORDED",
    "evidence": "NOT RUN: no person has chosen a project list for this scoreboard",
    "projects": []
  },
  "record": {
    "schema": "pencore.scoreboard.records/v1",
    "mark": "Ideolect · Pencore",
    "stats": {
      "reported": 0,
      "answered": 0,
      "published": 0
    },
    "records": [],
    "not_run": "NOT RUN: no person has reported a bug and no maintainer has confirmed one"
  }
};
