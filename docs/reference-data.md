# RigAssist AI – Reference Data Structure (RA-105)

**Owner:** Leonel  **Status:** Implementation available; source verification and team sign-off pending
**Depends on:** RA-101 (MVP scope)  **Feeds:** RA-106, RA-116, RA-117, RA-119

## Purpose

The reference library is a small, curated, **read-only** dataset bundled with the app. It is the only
source of content the Reference UI shows and the only context the AI assistant may be given. Every
record carries source metadata so any statement can be traced.

## File

- Path in repo: `data/reference_records.json`
- Bundled in the Xcode target as a read-only resource; never written at runtime
- Swift model: `ReferenceRecord.swift`

## File-level fields

| Field | Type | Required | Notes |
|---|---|---|---|
| `schemaVersion` | string | yes | Bump when the structure changes. Currently `1.0`. |
| `datasetVersion` | string | yes | Bump when records change. |
| `disclaimer` | string | yes | Prototype limitation text shown with reference content. |
| `records` | array | yes | One or more records. |

## Record fields

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | string | yes | Unique, stable, format `REF-###`. |
| `topic` | string | yes | Short title shown in the UI. |
| `category` | string | yes | One of: `load_angle`, `sling_configuration`, `capacity`, `inspection`, `lift_planning`, `app_scope`. |
| `tags` | array of string | yes | Lowercase keywords the Reference Service matches on. At least 2. |
| `summary` | string | yes | Approved plain-language explanation. Shown in the UI. |
| `aiContext` | string | yes | Text supplied to the AI as approved context. May equal `summary`. |
| `relatedCalculation` | string or null | yes | Calculator function this concept links to, or `null`. AI points to the calculator and never computes. |
| `source` | object | yes | See below. |
| `verification` | object | yes | See below. |

### `source` object

| Field | Type | Required | Notes |
|---|---|---|---|
| `title` | string | yes | Document title. |
| `publisher` | string | yes | Organization that publishes it. |
| `edition` | string | yes | Edition, year, or revision. `TO VERIFY` is allowed only while status is `unverified`. |
| `section` | string | yes | Section or page. `TO VERIFY` is allowed only while status is `unverified`. |

### `verification` object

| Field | Type | Required | Notes |
|---|---|---|---|
| `status` | string | yes | `unverified` or `verified`. |
| `reviewedBy` | string or null | yes | Reviewer name once verified. |
| `reviewedOn` | string or null | yes | ISO date (`YYYY-MM-DD`) once verified. |

## Rules (enforced by `scripts/validate_reference_data.py`)

1. All required fields present and non-empty.
2. `id` values are unique and match `REF-###`.
3. `category` is from the allowed list.
4. `tags` has at least two entries, all lowercase.
5. `verified` records must have non-empty `reviewedBy` and valid calendar `reviewedOn` (`YYYY-MM-DD`) values, and no `TO VERIFY` text in `source` (case-insensitive). The app also checks these conditions before exposing a record.
6. `unverified` records must not have `reviewedBy` or `reviewedOn` set.
7. The app must show the `disclaimer` and each record's source wherever reference content appears.

## Design decisions

- **One source per record.** Keeps the UI and AI response format simple. If a concept needs two
  sources, split it into two records.
- **`aiContext` is separate from `summary`.** Lets the AI context stay precise while the UI text stays
  readable, and they can be identical when that is enough.
- **Retrieval is tag/topic matching** in the Reference Service (RA-116). The Reference Library can use broad matches, while AI context requires an exact topic/tag match or at least two meaningful query terms matching the topic/tags. No embeddings or vector search.
- **Unverified flag is explicit.** Content cannot be mistaken for reviewed material. The AI service
  should only be given `verified` records in the final build.
- The offline Reference Service filters out every record that is not `verified`.
- Ask AI retrieves only those same verified records. If none match, the question is unsupported,
  or an AI provider is unavailable, the service returns a controlled fallback and never calculates.
- The AI provider interface has an OpenAI-compatible HTTPS adapter. It requires a configured
  endpoint, model, and API key; credentials are read from local process environment and are not
  bundled in the app. The adapter is enabled only in the debug-only synthetic live demo. A
  production integration still requires a provider credential architecture appropriate for the
  deployed app.

## Current approval status

The current dataset contains 11 records, all marked `unverified`; their source editions and sections
are still marked `TO VERIFY`. The app intentionally presents no reference content until a qualified
reviewer verifies the source details and approves the summaries. Structural validation alone does
not constitute technical approval.

The UI integration tests use a separate, explicitly labeled synthetic fixture and a deterministic
test provider, enabled only by a debug-build launch argument. They exercise navigation, citation,
calculation blocking, and provider-failure fallback without changing the bundled approval status.
A separate debug-only `--ui-demo-live-ai` flow can call the OpenAI-compatible adapter using that
synthetic fixture. Neither the UI tests nor this demo establish technical accuracy or approve any
bundled record. See [AI integration and test evidence](./ai-integration.md).

## Open items for team sign-off

- Confirm the supported concepts and sling configurations from RA-101 match the sample records.
- Macauley: confirm the fields cover the Reference UI and the RA-103 interfaces.
- Jordy: confirm `relatedCalculation` names match calculator function names.
