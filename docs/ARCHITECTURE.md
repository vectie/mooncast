# MoonCast Architecture

MoonCast is a MoonSuite domain pack (`vectie/mooncast`) and native production studio written in MoonBit with a Rabbita frontend. Its packages separate pure media-production rules, non-destructive editing semantics, stateful application services, typed host effects, and thin executable entry points.

See [Product Contract](PRODUCT_CONTRACT.md) for maturity boundaries, [Product Structure](PRODUCT_STRUCTURE.md) for the MoonSuite v2 mapping, and [Responsibility and Testability](RESPONSIBILITY_AND_TESTABILITY.md) for pack versus platform ownership.

## Layer Map

| Layer | Packages | Role |
| --- | --- | --- |
| Pack root and contracts | `.` (`manifest.mbt`, `domain.mbt`, `production_v2.mbt`, `workspace_facade.mbt`), `pack.json`, `schemas/`, `integrations/`, `policies/` | Pack manifest projection, versioned JSON schemas, provider and handoff contracts |
| Production domain | `production/project`, `production/creative`, `production/governance`, `production/intake`, `production/asset_factory`, `production/animatic`, `production/postprocess`, `production/automated_qc`, `production/control_tower` | Pure media-production entities, G0-G7 evidence gates, lineage, QC, and portfolio metrics |
| Kernel and domain engines | `kernel`, `commerce`, `execution`, `handoff`, `workspace`, `town_bridge` | Deterministic event-sourced reducers, commercial quotes and capacity, provider routing plans, outbound handoff bundles, and typed creative-workspace graphs |
| Cut editor | `editor/domain`, `editor/render_plan`, `editor/render_exec`, `editor/store`, `editor/media`, `editor/preview`, `editor/export`, `editor/jobs`, `editor/http`, `editor/integration`, `editor/workflow`, `editor/workspace`, plus interchange/caption/audio/chapter/screening subpackages | Non-destructive timeline commands, frozen render plans, media intake, EDL/OTIO interchange, subtitle/audio/chapter processing, and offline screening exports |
| Application services | `application/production`, `application/pipeline`, `application/execution`, `application/commerce`, `application/handoff`, `application/intake`, `application/asset_factory`, `application/animatic`, `application/postprocess`, `application/automated_qc`, `application/http_contracts`, `studio_service` | Use-case orchestration, atomic persistence, retry/recovery loops, HTTP route handlers, and studio projections |
| Native host and release | `native_host/http`, `native_host/process`, `native_host/runtime`, `native_host/store`, `native_host/transport`, `release/boundary`, `release/lepusa_contract` | Range-capable HTTP serving, argv-only subprocess execution, local storage, boundary checks, and Lepusa packaging contracts |
| Composition roots | `cmd/studio`, `cmd/pack_boundary`, `cmd/manifest`, `cmd/lifecycle_kernel`, `cmd/mooncast_producer_tool`, and media CLI tools (`cmd/transcript_reel`, `cmd/screening`, `cmd/review_sheet`, `cmd/caption_*`, `cmd/chapter_*`, `cmd/audio_*`, `cmd/edit_decisions`, `cmd/otio_import`, `cmd/project_collect`, `cmd/media_relink`, `cmd/scene_index`, `cmd/verify_media`) | Thin executable wiring for the studio server, boundary scanner, manifest generator, and offline media tools |
| Frontend and mobile | `ui/rabbita-mooncast/` (`studio`, `editor`, `client`, `screening_player`, `shared`, `bridge`, `bootstrap`), `mobile/player`, `mobile/studio`, `mobile/native_studio` | Three web surfaces (Studio, Cut Editor, Client Review), standalone screening player, and mobile clients |

## Production and Control Flow

Paid work enters through `commerce` and `production/intake` (commercial quotes, capacity reservations, and reviewed MoonWiki needs exports) before converting into a project in `production/project` and `kernel`.

1. Commands enter `studio_service` over typed routes defined in `application/http_contracts` and `editor/http`.
2. Application packages (`application/*`) load snapshots from `native_host/store` or `editor/store` and apply pure transitions in `kernel`, `commerce`, `execution`, `workspace`, or `editor/domain`.
3. Every G0-G7 gate runs through `kernel` and `production/governance`. The `gate_reviewer_issues` check rejects runtime identities (MoonClaw, MoonFlow, provider hosts, and automation) as approvers so automated pipelines cannot sign off on their own output.
4. External effects stay behind typed plans. `application/execution` and `editor/render_exec` run argv-only subprocesses (`ffmpeg`, media inspection, zip packaging) and bounded HTTPS provider calls via `native_host/process` and `native_host/transport`, returning immutable SHA-256 receipts as new domain commands.
5. Final-deliverable and outcome evidence leaves through `handoff` and `application/handoff` as an inert `moonflow.pack-handoff.v1` outbox bundle for MoonFlow and MoonBook's Bookkeeper.

## Cut Editor and Media Pipelines

Non-destructive editing lives under `editor/`. Timeline edits (`editor/domain`) record immutable command histories, transitions, keyframes, and audio adjustments while keeping source asset lineage intact.

Frozen render and export plans (`editor/render_plan`, `editor/export`) separate edit intent from execution (`editor/render_exec`, `editor/jobs`). Offline utilities under `cmd/` share the same `editor/*` libraries for transcript rough cuts, CMX3600 EDL and OTIO interchange, caption conforming/layout/review, alternate audio tracks, loudness normalization, chapter indexing, visual review sheets, and portable screening bundles.

## Creative Workspace Graph

`workspace` projects tools declared in `pack.json` and `manifest.mbt` into typed node definitions alongside a finite set of built-in control nodes (variants, map, select, merge, policy, human gate, and versioned subgraphs). Arbitrary-code nodes are disallowed.

Graph edits persist as immutable revisions with deterministic selected-output planning, cache reuse, and restart recovery. External-effect nodes record MoonFlow as execution owner while credentials remain host-injected.

## System Boundaries and External Interfaces

MoonCast restricts its runtime footprint to media-production policy and three UI surfaces served by `cmd/studio`: Studio, Cut Editor, and Client Review.

- **MoonFlow** handles durable cross-product stage orchestration and external-effect scheduling using typed receipts.
- **MoonClaw** runs agent reasoning outside this repository.
- **MoonGate** supplies provider access and host-injected credentials without storing secrets inside the pack.
- **MoonBook / MoonDesk / MoonLib** install the pack, consume generic projections, and host the canonical Bookkeeper UI.
- **Boundary enforcement** runs via `moon run cmd/pack_boundary`, which fails closed on manifest drift, symlink escapes, or forbidden cross-product imports.

## Key References

- [Local Studio API](local-studio-api.md) and [Native Route Coverage](native-route-coverage.md) for HTTP endpoints.
- [ADR 0014: Pure-MoonBit Production Domain](adr/0014-pure-moonbit-production-domain.md) for the domain extraction model.
- [ADR MC-1: OpenCut Editor Architecture](adr/MC-1-opencut-editor-architecture.md) and [ADR MC-6A: Cut Editor Workspace](adr/MC-6A-cut-editor-workspace.md) for editor internals.
- [ADR MC-8: Retire Pack-Local Bookkeeper](adr/MC-8-retire-pack-local-bookkeeper.md) for the outbound handoff boundary.
- [Engineering Handoff](project/HANDOFF.md) for operational notes and verification routines.
