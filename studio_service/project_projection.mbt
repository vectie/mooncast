///|
#derive(ToJson, FromJson)
struct ProjectExperienceMetadata {
  objective : String
  audience : String
  channels : Array[String]
  rights_owner : String
  rights_confirmed : Bool
}

///|
/// Normalize HTTP projections to the shape MoonBit's derived `FromJson`
/// expects for optional struct fields: absence represents `None`. Canonical
/// domain records may still persist explicit JSON nulls; this function is only
/// applied at the UI projection boundary.
pub fn omit_null_fields(value : Json) -> Json {
  match value {
    Null => Json::null()
    Array(values) => Json::array(values.map(omit_null_fields))
    Object(fields) => {
      let normalized : Map[String, Json] = Map([])
      for key, child in fields {
        match child {
          Null => ()
          _ => normalized[key] = omit_null_fields(child)
        }
      }
      Json::object(normalized)
    }
    other => other
  }
}

///|
fn project_experience_key(project_id : String) -> String {
  "project-experience-" + sha256_text(project_id) + ".json"
}

///|
pub async fn StudioService::save_project_experience(
  self : StudioService,
  project_id : String,
  metadata : ProjectExperienceMetadata,
) -> Unit {
  self.with_mutation_lock(() => {
    save_value(self.store, project_experience_key(project_id), metadata)
  })
}

///|
fn append_initial_draft(
  drafts : Array[@creative.CreativeArtifact],
  project_id : String,
  kind : @creative.ArtifactKind,
  dependency_digests : Array[String],
  content : Json,
  duration_seconds : Int32?,
  expected_cost_cny : Double?,
  rights_cleared : Bool,
) -> @creative.CreativeArtifact {
  let content_text = content.stringify()
  let kind_name = kind.to_string()
  let digest = "sha256:" +
    sha256_text(
      project_id +
      ":" +
      kind_name +
      ":1:" +
      dependency_digests.join(":") +
      ":" +
      content_text,
    )
  let artifact : @creative.CreativeArtifact = {
    reference: { id: project_id + "-" + kind_name, version: 1, digest, },
    kind,
    dependency_digests,
    duration_seconds,
    expected_cost_cny,
    rights_cleared,
    content: content_text,
  }
  drafts.push(artifact)
  artifact
}

///|
fn initial_creative_drafts(
  graph : @project.ProjectGraph,
  metadata : ProjectExperienceMetadata,
  moonwiki_intake? : @intake.MoonWikiNeedsPacket,
) -> Array[@creative.CreativeArtifact] {
  let drafts : Array[@creative.CreativeArtifact] = []
  let project_id = graph.project_id
  let intake_validation = moonwiki_intake.map(@intake.validate_intake)
  let intake_context = match (moonwiki_intake, intake_validation) {
    (Some(packet), Some(validation)) =>
      Json::object({
        "contract": Json(packet.contract),
        "packet_id": Json(packet.packet_id),
        "packet_version": Json(packet.packet_version),
        "provenance_digest": Json(validation.provenance_digest),
        "evidence_refs": Json(packet.evidence_refs),
        "client_need": Json(packet.client_need),
        "contract_boundary": Json(packet.contract_boundary),
        "constraints": Json(packet.constraints),
        "creative_strategy": Json(packet.creative_strategy),
      })
    _ => Json::null()
  }
  let brief = append_initial_draft(
    drafts,
    project_id,
    @creative.Brief,
    [],
    Json::object({
      "objective": Json(metadata.objective),
      "audience": Json(metadata.audience),
      "channels": Json(metadata.channels),
      "moonwiki_intent_ref": moonwiki_intake
      .map(packet => Json(packet.intent_refs.brief))
      .unwrap_or(Json::null()),
      "approved_needs_intake": intake_context,
      "acceptance": Json([
        "Approved 3-8 minute master", "Rights and provenance package", "Client milestone decision",
      ]),
    }),
    None,
    None,
    false,
  )
  let rights = append_initial_draft(
    drafts,
    project_id,
    @creative.RightsLedger,
    [brief.reference.digest],
    Json::object({
      "owner": Json(metadata.rights_owner),
      "confirmed": Json(metadata.rights_confirmed),
      "records": Json([
        Json::object({
          "record_id": Json(project_id + "-rights-001"),
          "subject": Json("Project source material and commissioned production"),
          "basis": Json("Named owner confirmation required"),
          "territory": Json("contract-defined"),
          "channels": Json(metadata.channels),
          "status": Json(
            if metadata.rights_confirmed {
              "cleared"
            } else {
              "pending"
            },
          ),
        }),
      ]),
    }),
    None,
    None,
    metadata.rights_confirmed,
  )
  let bible = append_initial_draft(
    drafts,
    project_id,
    @creative.IpBible,
    [rights.reference.digest],
    Json::object({
      "world": Json(graph.title + " production world"),
      "characters": Json::array([]),
      "style": Json(
        "Define the reusable visual, camera, color, voice, and motion system.",
      ),
      "environment_rules": Json([
        "Preserve approved character and location identity across shots",
      ]),
      "negative_constraints": Json([
        "No unlicensed likeness, voice, music, font, or trademark",
      ]),
      "moonwiki_intent_ref": moonwiki_intake
      .map(packet => Json(packet.intent_refs.bible))
      .unwrap_or(Json::null()),
      "intake_provenance_digest": intake_validation
      .map(value => Json(value.provenance_digest))
      .unwrap_or(Json::null()),
    }),
    None,
    None,
    false,
  )
  let script_scenes : Array[Json] = []
  for episode in graph.episodes {
    for scene in episode.scenes {
      let duration = scene.shots.fold(init=0, (total, shot) => {
        total + shot.duration_ms / 1000
      })
      script_scenes.push(
        Json::object({
          "scene_id": Json(scene.scene_id),
          "heading": Json(scene.title),
          "summary": Json(
            "Develop " + scene.title + " against the approved objective.",
          ),
          "duration_seconds": Json(duration),
          "characters": Json::array([]),
          "props": Json::array([]),
          "locations": Json(scene.shots.map(shot => shot.location_id)),
          "transition_out": Json("cut"),
          "audio_cues": Json::array([]),
        }),
      )
    }
  }
  let script = append_initial_draft(
    drafts,
    project_id,
    @creative.Script,
    [bible.reference.digest],
    Json::object({
      "bible_digest": Json(bible.reference.digest),
      "moonwiki_intent_ref": moonwiki_intake
      .map(packet => Json(packet.intent_refs.script))
      .unwrap_or(Json::null()),
      "intake_provenance_digest": intake_validation
      .map(value => Json(value.provenance_digest))
      .unwrap_or(Json::null()),
      "text": Json(metadata.objective),
      "scenes": Json(script_scenes),
    }),
    Some(graph.target_duration_seconds),
    None,
    false,
  )
  let claims = append_initial_draft(
    drafts,
    project_id,
    @creative.ClaimsLedger,
    [script.reference.digest],
    Json::object({
      "script_digest": Json(script.reference.digest),
      "claims": Json::array([]),
    }),
    None,
    None,
    false,
  )
  let board_scenes : Array[Json] = []
  for episode in graph.episodes {
    for scene in episode.scenes {
      board_scenes.push(
        Json::object({
          "scene_id": Json(scene.scene_id),
          "shots": Json(
            scene.shots.map(shot => {
              Json::object({
                "shot_id": Json(shot.shot_id),
                "description": Json(graph.title + " — " + scene.title),
                "duration_seconds": Json(shot.duration_ms.to_double() / 1000.0),
                "framing": Json("medium"),
                "characters": Json(shot.character_ids),
                "props": Json::array([]),
                "location": Json(shot.location_id),
                "transition": Json("cut"),
                "audio_cues": Json::array([]),
              })
            }),
          ),
        }),
      )
    }
  }
  let storyboard = append_initial_draft(
    drafts,
    project_id,
    @creative.Storyboard,
    [script.reference.digest, claims.reference.digest],
    Json::object({
      "script_digest": Json(script.reference.digest),
      "claims_digest": Json(claims.reference.digest),
      "scenes": Json(board_scenes),
    }),
    Some(graph.target_duration_seconds),
    None,
    false,
  )
  ignore(
    append_initial_draft(
      drafts,
      project_id,
      @creative.Animatic,
      [storyboard.reference.digest],
      Json::object({
        "storyboard_digest": Json(storyboard.reference.digest),
        "expected_duration_seconds": Json(graph.target_duration_seconds),
        "expected_cost_cny": Json(0.0),
        "timing_notes": Json(
          "Approve the timed animatic before expensive provider generation.",
        ),
      }),
      Some(graph.target_duration_seconds),
      Some(0.0),
      false,
    ),
  )
  drafts
}

///|
pub async fn StudioService::seed_initial_creative_drafts(
  self : StudioService,
  project_id : String,
  metadata : ProjectExperienceMetadata,
  recorded_at : String,
  moonwiki_intake? : @intake.MoonWikiNeedsPacket,
) -> ProjectRecord {
  let initial = self.get_project(project_id)
  let existing = if initial.snapshot.qualification is None {
    self.record_project_qualification(
      project_id,
      metadata,
      recorded_at,
      moonwiki_intake?,
    ).project
  } else {
    initial
  }
  if !existing.snapshot.creative_artifacts.is_empty() {
    return existing
  }
  for
    artifact in initial_creative_drafts(
      existing.snapshot.graph,
      metadata,
      moonwiki_intake?,
    ) {
    self.record_planned_initial_draft(project_id, artifact, recorded_at)
  }
  self.get_project(project_id)
}

///|
async fn StudioService::record_planned_initial_draft(
  self : StudioService,
  project_id : String,
  artifact : @creative.CreativeArtifact,
  recorded_at : String,
) -> Unit {
  let record = self.get_project(project_id)
  let result = self.record_creative_artifact(project_id, {
    expected_revision: record.snapshot.revision,
    command_id: "initial-" +
    artifact.kind.to_string() +
    "-" +
    sha256_text(project_id)[:12].to_owned(),
    recorded_at,
    evidence_digest: artifact.reference.digest,
    artifact,
  })
  guard result.result.ok else {
    raise Conflict(
      code="intake_seed_conflict",
      message="Initial " +
        artifact.kind.to_string() +
        " draft was rejected; retry cannot overwrite current creative history",
    )
  }
}

///|
async fn StudioService::project_experience(
  self : StudioService,
  record : ProjectRecord,
) -> ProjectExperienceMetadata {
  let stored : ProjectExperienceMetadata? = load_value(
    self.store,
    project_experience_key(record.project_id),
  )
  stored.unwrap_or({
    objective: record.snapshot.graph.title,
    audience: "general",
    channels: ["review-only"],
    rights_owner: "unassigned",
    rights_confirmed: false,
  })
}

///|
fn current_creative(
  snapshot : @kernel.ProjectSnapshot,
  kind : @creative.ArtifactKind,
) -> @creative.CreativeArtifact? {
  let candidates = snapshot.creative_artifacts.filter(item => item.kind == kind)
  if candidates.is_empty() {
    return None
  }
  let mut current = candidates[0]
  for item in candidates {
    if item.reference.version > current.reference.version {
      current = item
    }
  }
  Some(current)
}

///|
fn creative_decision_json(
  artifact : @creative.CreativeArtifact,
  decision : @creative.CreativeDecision,
) -> Json {
  Json::object({
    "decision_id": Json(
      "decision-" + sha256_text(Json(decision).stringify())[:20].to_owned(),
    ),
    "artifact_type": Json(artifact.kind.to_string()),
    "artifact_version": Json(artifact.reference.version),
    "artifact_digest": Json(artifact.reference.digest),
    "decision": Json(
      if decision.decision == "approved" {
        "approve"
      } else {
        decision.decision
      },
    ),
    "actor": Json(decision.actor),
    "actor_role": Json(decision.role),
    "decided_at": Json(decision.decided_at),
    "note": Json(decision.note),
    "digest": Json("sha256:" + sha256_text(Json(decision).stringify())),
  })
}

///|
fn creative_artifact_json(
  snapshot : @kernel.ProjectSnapshot,
  kind : @creative.ArtifactKind,
) -> Json {
  match current_creative(snapshot, kind) {
    None => Json::null()
    Some(artifact) => {
      let decisions = snapshot.creative_decisions.filter(item => {
        item.artifact == artifact.reference
      })
      let latest = if decisions.is_empty() {
        None
      } else {
        Some(decisions[decisions.length() - 1])
      }
      let content = @json.parse(artifact.content) catch {
        _ => Json(artifact.content)
      }
      Json::object({
        "artifact_id": Json(artifact.reference.id),
        "artifact_type": Json(kind.to_string()),
        "version": Json(artifact.reference.version),
        "digest": Json(artifact.reference.digest),
        "status": match latest {
          Some(value) =>
            Json(
              if value.decision == "approved" {
                "approved"
              } else {
                value.decision
              },
            )
          None => Json("draft")
        },
        "content": content,
        "created_at": Json(""),
        "supersedes_digest": Json::null(),
        "latest_decision": match latest {
          Some(value) => creative_decision_json(artifact, value)
          None => Json::null()
        },
      })
    }
  }
}

///|
fn gates_json(snapshot : @kernel.ProjectSnapshot) -> Json {
  let names : Map[String, String] = {
    "G0": "Qualified scenario",
    "G1": "Rights and IP bible",
    "G2": "Script and animatic",
    "G3": "Model routing",
    "G4": "Shot quality control",
    "G5": "Master and delivery",
    "G6": "Publication authority",
    "G7": "Performance and economics",
  }
  let values : Map[String, Json] = Map([])
  for gate in @governance.gate_sequence() {
    let id = gate.to_string()
    let receipts = snapshot.gate_receipts.filter(item => item.gate == gate)
    let readiness = @kernel.gate_readiness(snapshot, gate)
    values[id] = Json::object({
      "name": Json(names.get(id).unwrap_or(id)),
      "status": Json(if receipts.is_empty() { "pending" } else { "passed" }),
      "ready": Json(readiness.ready),
      "reasons": Json(readiness.reasons),
      "receipt": if receipts.is_empty() {
        Json::null()
      } else {
        Json(receipts[receipts.length() - 1])
      },
    })
  }
  Json::object(values)
}

///|
fn episodes_json(graph : @project.ProjectGraph) -> Json {
  Json(
    graph.episodes.map(episode => {
      Json::object({
        "id": Json(episode.episode_id),
        "title": Json(episode.title),
        "scenes": Json(
          episode.scenes.map(scene => {
            Json::object({
              "id": Json(scene.scene_id),
              "title": Json(scene.title),
              "summary": Json(scene.title),
              "shot_ids": Json(scene.shots.map(shot => shot.shot_id)),
            })
          }),
        ),
      })
    }),
  )
}

///|
fn shots_json(snapshot : @kernel.ProjectSnapshot) -> Json {
  let shots : Array[Json] = []
  for episode in snapshot.graph.episodes {
    for scene in episode.scenes {
      for shot in scene.shots {
        let attempts = snapshot.generation_attempts.filter(item => {
          item.shot_id == shot.shot_id
        })
        let latest = if attempts.is_empty() {
          None
        } else {
          Some(attempts[attempts.length() - 1])
        }
        shots.push(
          Json::object({
            "id": Json(shot.shot_id),
            "episode_id": Json(episode.episode_id),
            "scene_id": Json(scene.scene_id),
            "order": Json(shot.order),
            "duration_seconds": Json(shot.duration_ms.to_double() / 1000.0),
            "prompt": Json(snapshot.graph.title + " — " + scene.title),
            "subtitle": Json(""),
            "framing": Json("medium"),
            "location": Json(shot.location_id),
            "status": match latest {
              Some(value) =>
                Json(
                  if value.status == "succeeded" {
                    "generated"
                  } else {
                    value.status
                  },
                )
              None => Json("planned")
            },
            "asset_id": match latest {
              Some(item) => Json(item.output_digest)
              None => Json::null()
            },
            "provider_attempt_id": match latest {
              Some(item) => Json(item.attempt.id)
              None => Json::null()
            },
            "qc": Json::object({
              "status": Json(
                if @governance.shot_passes_qc(
                    shot.shot_id,
                    snapshot.generation_attempts,
                    snapshot.qc_findings,
                    snapshot.qc_decisions,
                  ) {
                  "passed"
                } else {
                  "pending"
                },
              ),
              "findings": Json(
                snapshot.qc_findings.filter(item => item.shot_id == shot.shot_id),
              ),
            }),
          }),
        )
      }
    }
  }
  Json(shots)
}

///|
fn routing_json(plan : @governance.ModelRoutingPlan?) -> Json {
  match plan {
    None => Json::null()
    Some(value) =>
      Json::object({
        "version": Json(value.reference.version),
        "digest": Json(value.reference.digest),
        "content": Json::object({
          "routes": Json(
            value.routes.map(route => {
              Json::object({
                "route_id": Json(route.route_id),
                "capability": Json("video"),
                "asset_class": Json(route.asset_kind),
                "asset_ids": Json(route.shot_ids),
                "provider": Json(route.provider),
                "model": Json(route.model),
                "model_version": Json(route.model_version),
                "permitted_data_class": Json(route.permitted_data_class),
                "fallback": Json(route.fallback_route_ids),
                "retry_policy": Json::object({
                  "maximum_attempts": Json(route.retry_limit),
                  "backoff_seconds": Json(1),
                  "retryable_failures": Json(["timeout", "provider-unavailable"]),
                }),
                "unit_estimate_cny": Json(route.cost_ceiling_cny),
                "cost_ceiling_cny": Json(route.cost_ceiling_cny),
              })
            }),
          ),
          "estimated_total_cny": Json(
            value.routes.fold(init=0.0, (total, route) => {
              total + route.cost_ceiling_cny
            }),
          ),
          "total_ceiling_cny": Json(value.total_cost_ceiling_cny),
        }),
      })
  }
}

///|
fn routing_decisions_json(snapshot : @kernel.ProjectSnapshot) -> Json {
  if snapshot.routing_plan is None {
    return Json::array([])
  }
  let plan = snapshot.routing_plan.unwrap()
  let exact = snapshot.routing_decisions.filter(item => {
    item.plan == plan.reference
  })
  let producer = exact.filter(item => item.role == "producer").get(0)
  let finance = exact.filter(item => item.role == "finance").get(0)
  if producer is None && finance is None {
    return Json::array([])
  }
  Json([
    Json::object({
      "plan_version": Json(plan.reference.version),
      "plan_digest": Json(plan.reference.digest),
      "status": Json(
        if producer.map(item => item.decision) == Some("approved") &&
          finance.map(item => item.decision) == Some("approved") {
          "approved"
        } else {
          "pending"
        },
      ),
      "producer": Json(producer),
      "finance": Json(finance),
      "digest": Json("sha256:" + sha256_text(Json(exact).stringify())),
    }),
  ])
}

///|
fn grouped_attempts_json(snapshot : @kernel.ProjectSnapshot) -> Json {
  let values : Map[String, Json] = Map([])
  for shot in @project.flattened_shots(snapshot.graph) {
    values[shot.shot_id] = Json(
      snapshot.generation_attempts
      .filter(item => item.shot_id == shot.shot_id)
      .map(item => {
        Json::object({
          "attempt_id": Json(item.attempt.id),
          "version": Json(item.attempt.version),
          "digest": Json(item.attempt.digest),
          "shot_id": Json(item.shot_id),
          "route_id": Json(item.route_id),
          "output_digest": Json(item.output_digest),
          "asset_id": Json(item.output_digest),
          "status": Json(item.status),
          "cost_cny": Json(item.cost_cny),
          "duration_seconds": Json(item.duration_ms.to_double() / 1000.0),
        })
      }),
    )
  }
  Json::object(values)
}

///|
fn grouped_findings_json(snapshot : @kernel.ProjectSnapshot) -> Json {
  let values : Map[String, Json] = Map([])
  for shot in @project.flattened_shots(snapshot.graph) {
    values[shot.shot_id] = Json(
      snapshot.qc_findings
      .filter(item => item.shot_id == shot.shot_id)
      .map(item => {
        Json::object({
          "finding_id": Json(item.finding.id),
          "version": Json(item.finding.version),
          "digest": Json(item.finding.digest),
          "shot_id": Json(item.shot_id),
          "attempt_digest": Json(item.attempt_digest),
          "dimension": Json(qc_dimension_name(item.dimension)),
          "status": Json(item.status),
          "severity": Json(item.status),
          "evidence_digest": Json(item.evidence_digest),
          "message": Json(item.note),
          "note": Json(item.note),
          "recorded_at": Json(""),
        })
      }),
    )
  }
  Json::object(values)
}

///|
fn qc_dimension_name(value : @governance.QcDimension) -> String {
  match value {
    Technical => "technical"
    Continuity => "continuity"
    Safety => "safety"
    Claims => "claims"
    Rights => "rights"
  }
}

///|
fn grouped_qc_decisions_json(snapshot : @kernel.ProjectSnapshot) -> Json {
  let values : Map[String, Json] = Map([])
  for shot in @project.flattened_shots(snapshot.graph) {
    let decisions : Array[Json] = []
    for decision in snapshot.qc_decisions {
      let findings = snapshot.qc_findings.filter(item => {
        item.shot_id == shot.shot_id && item.finding == decision.finding
      })
      if findings.length() == 1 {
        let finding = findings[0]
        decisions.push(
          Json::object({
            "decision_id": Json(
              "qc-decision-" +
              sha256_text(Json(decision).stringify())[:20].to_owned(),
            ),
            "finding_digest": Json(finding.finding.digest),
            "shot_id": Json(shot.shot_id),
            "attempt_digest": Json(finding.attempt_digest),
            "dimension": Json(qc_dimension_name(finding.dimension)),
            "decision": Json(
              if decision.decision == "approved" {
                "pass"
              } else {
                decision.decision
              },
            ),
            "actor": Json(decision.actor),
            "actor_role": Json(decision.role),
            "decided_at": Json(decision.decided_at),
            "digest": Json("sha256:" + sha256_text(Json(decision).stringify())),
          }),
        )
      }
    }
    values[shot.shot_id] = Json(decisions)
  }
  Json::object(values)
}

///|
fn master_json(master : @governance.Master?) -> Json {
  match master {
    None => Json::null()
    Some(value) =>
      Json::object({
        "master_id": Json(value.reference.id),
        "version": Json(value.reference.version),
        "digest": Json(value.reference.digest),
        "sha256": Json(value.video_digest),
        "audio_digest": Json(value.audio_digest),
        "subtitle_digest": Json(value.subtitle_digest),
        "provenance_digest": Json(value.provenance_digest),
        "ai_label": Json(value.ai_label),
        "media": Json::object({
          "duration_seconds": Json(value.duration_seconds),
        }),
        "promotion": Json::object({
          "source": Json("editor-production-export"),
          "digest": Json(value.reference.digest),
        }),
      })
  }
}

///|
fn delivery_json(delivery : @governance.DeliveryPackage?) -> Json {
  match delivery {
    None => Json::null()
    Some(value) =>
      Json::object({
        "version": Json(value.reference.version),
        "digest": Json(value.reference.digest),
        "content": Json::object({
          "master_digest": Json(value.master.digest),
          "formats": Json(["mp4", "srt", "provenance-json", "rights-json"]),
          "destinations": Json(value.destination_ids),
          "provenance_included": Json(true),
          "manifest_digest": Json(value.manifest_digest),
          "rights_ledger_digest": Json(value.rights_ledger_digest),
        }),
      })
  }
}

///|
pub async fn StudioService::studio_project_projection(
  self : StudioService,
  record : ProjectRecord,
) -> Json {
  let snapshot = record.snapshot
  let experience = self.project_experience(record)
  let production = @kernel.projection(snapshot)
  let creative_history : Map[String, Json] = Map([])
  for
    kind in [
      @creative.Brief,
      @creative.RightsLedger,
      @creative.IpBible,
      @creative.Script,
      @creative.ClaimsLedger,
      @creative.Storyboard,
      @creative.Animatic,
    ] {
    creative_history[kind.to_string()] = Json(
      snapshot.creative_artifacts
      .filter(item => item.kind == kind)
      .map(item => {
        creative_artifact_json(
          { ..snapshot, creative_artifacts: [item], },
          kind,
        )
      }),
    )
  }
  let decisions : Array[Json] = []
  for decision in snapshot.creative_decisions {
    let artifacts = snapshot.creative_artifacts.filter(item => {
      item.reference == decision.artifact
    })
    if artifacts.length() == 1 {
      decisions.push(creative_decision_json(artifacts[0], decision))
    }
  }
  let delivery_acceptances : Array[Json] = snapshot.delivery_acceptances.map(item => {
    Json::object({
      "milestone": Json("delivery-package"),
      "delivery_version": Json(item.delivery_package.version),
      "delivery_digest": Json(item.delivery_package.digest),
      "decision": Json(item.decision),
      "actor": Json(item.actor),
      "decided_at": Json(item.decided_at),
      "digest": Json("sha256:" + sha256_text(Json(item).stringify())),
    })
  })
  for build in self.delivery_application.list(record.project_id) {
    match self.delivery_application.acceptance(build.build_id) {
      Some(item) =>
        delivery_acceptances.push(
          Json::object({
            "milestone": Json("delivery-build"),
            "delivery_version": Json(build.delivery_version),
            "delivery_digest": Json(build.delivery_digest),
            "master_digest": Json(build.master_sha256),
            "delivery_build_digest": Json(build.build_digest),
            "decision": Json(item.acceptance.decision),
            "actor": Json(item.acceptance.actor),
            "decided_at": Json(item.acceptance.decided_at),
            "digest": Json(item.acceptance.receipt_digest),
          }),
        )
      None => ()
    }
  }
  let latest_performance = if snapshot.performance_reviews.is_empty() {
    None
  } else {
    Some(
      snapshot.performance_reviews[snapshot.performance_reviews.length() - 1],
    )
  }
  let project = Json::object({
    "contract": Json("mooncast.production-project.v2"),
    "id": Json(record.project_id),
    "title": Json(snapshot.graph.title),
    "objective": Json(experience.objective),
    "audience": Json(experience.audience),
    "channels": Json(experience.channels),
    "target_duration_seconds": Json(snapshot.graph.target_duration_seconds),
    "created_at": Json(record.created_at),
    "updated_at": Json(record.updated_at),
    "revision": Json(snapshot.revision),
    "stage": Json(production.stage),
    "current_gate": match production.current_gate {
      Some(value) => Json(value)
      None => Json::null()
    },
    "gates": gates_json(snapshot),
    "brief": creative_artifact_json(snapshot, @creative.Brief),
    "rights": creative_artifact_json(snapshot, @creative.RightsLedger),
    "bible": creative_artifact_json(snapshot, @creative.IpBible),
    "script": creative_artifact_json(snapshot, @creative.Script),
    "claims_ledger": creative_artifact_json(snapshot, @creative.ClaimsLedger),
    "storyboard": creative_artifact_json(snapshot, @creative.Storyboard),
    "animatic": creative_artifact_json(snapshot, @creative.Animatic),
    "creative_history": Json::object(creative_history),
    "creative_decisions": Json(decisions),
    "client_revision_rounds": Json::object({
      "used": Json(0),
      "maximum": Json(2),
    }),
    "episodes": episodes_json(snapshot.graph),
    "shots": shots_json(snapshot),
    "provider_route": Json::object({
      "id": Json("governed-routing-plan"),
      "provider": Json("configured-per-route"),
      "model": Json("configured-per-route"),
      "fallbacks": Json::array([]),
      "authorized": Json(snapshot.routing_plan is Some(_)),
    }),
    "budget": Json::object({
      "currency": Json("CNY"),
      "maximum": Json(snapshot.graph.maximum_budget_cny),
      "reserved": Json(
        snapshot.routing_plan
        .map(item => item.total_cost_ceiling_cny)
        .unwrap_or(0.0),
      ),
      "spent": Json(
        snapshot.generation_attempts.fold(init=0.0, (total, item) => {
          total + item.cost_cny
        }),
      ),
    }),
    "assets": Json(
      snapshot.graph.assets.map(item => {
        Json::object({
          "asset_id": Json(item.asset_id),
          "sha256": Json(item.digest),
          "provider": Json("registered-asset"),
          "model": Json("unknown"),
          "rights": Json(item.rights_record_id),
          "labels": Json::array([]),
        })
      }),
    ),
    "model_routing_plan": routing_json(snapshot.routing_plan),
    "model_routing_history": Json::array([]),
    "model_routing_decisions": routing_decisions_json(snapshot),
    "generation_attempts": grouped_attempts_json(snapshot),
    "shot_qc_findings": grouped_findings_json(snapshot),
    "shot_qc_decisions": grouped_qc_decisions_json(snapshot),
    "master": master_json(snapshot.master),
    "master_lineage": match snapshot.master {
      Some(value) =>
        Json([
          Json::object({
            "source": Json("editor-production-export"),
            "master_digest": Json(value.video_digest),
          }),
        ])
      None => Json::array([])
    },
    "master_decisions": Json(
      snapshot.master_decisions.map(item => {
        Json::object({
          "kind": Json(item.kind),
          "decision": Json(
            if item.decision == "approved" {
              "approve"
            } else {
              item.decision
            },
          ),
          "master_digest": Json(item.master.digest),
          "actor": Json(item.actor),
          "actor_role": Json(item.role),
          "decided_at": Json(item.decided_at),
          "digest": Json("sha256:" + sha256_text(Json(item).stringify())),
        })
      }),
    ),
    "delivery_package": delivery_json(snapshot.delivery_package),
    "delivery_milestone_acceptances": Json(delivery_acceptances),
    "publication_authorizations": Json(snapshot.publication_authorizations),
    "publication_receipts": Json(snapshot.publication_observations),
    "performance_reviews": Json(snapshot.performance_reviews),
    "outcome_handoff": self.outcome_handoff_projection(record.project_id),
    "governance_invalidations": Json::array([]),
    "reviews": Json::object({
      "qc": Json::null(),
      "editorial": Json::null(),
      "client": Json::null(),
    }),
    "delivery": Json::null(),
    "economics": Json::object({
      "provider_cost_cny": Json(
        latest_performance
        .map(item => item.provider_cost_cny)
        .unwrap_or(
          snapshot.generation_attempts.fold(init=0.0, (total, item) => {
            total + item.cost_cny
          }),
        ),
      ),
      "recognized_revenue_cny": Json(
        latest_performance.map(item => item.revenue_cny).unwrap_or(0.0),
      ),
      "gross_margin_cny": Json(
        latest_performance
        .map(item => item.revenue_cny - item.provider_cost_cny)
        .unwrap_or(0.0),
      ),
      "founder_hours": Json(
        latest_performance.map(item => item.founder_hours).unwrap_or(0.0),
      ),
      "repeat_purchase_status": Json(
        latest_performance
        .map(item => item.repeat_purchase_status)
        .unwrap_or("unreviewed"),
      ),
    }),
  })
  omit_null_fields(project)
}

///|
pub async fn StudioService::creative_workspace_projection(
  self : StudioService,
  project_id : String,
  kind : @creative.ArtifactKind,
) -> Json {
  let record = self.get_project(project_id)
  let snapshot = record.snapshot
  let history = snapshot.creative_artifacts
    .filter(item => item.kind == kind)
    .map(item => {
      creative_artifact_json({ ..snapshot, creative_artifacts: [item], }, kind)
    })
  let decisions : Array[Json] = []
  for decision in snapshot.creative_decisions {
    let matches = snapshot.creative_artifacts.filter(item => {
      item.reference == decision.artifact && item.kind == kind
    })
    if matches.length() == 1 {
      decisions.push(creative_decision_json(matches[0], decision))
    }
  }
  Json::object({
    "artifact": creative_artifact_json(snapshot, kind),
    "history": Json(history),
    "decisions": Json(decisions),
    "project_revision": Json(snapshot.revision),
  })
}
