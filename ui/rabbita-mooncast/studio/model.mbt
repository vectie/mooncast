///|
/// The Studio UI is a projection and command surface. Canonical project state
/// remains in the native Mooncast service and is replaced after every command.
#derive(Eq)
enum StudioTab {
  Overview
  ControlTower
  NeedsStrategy
  Creative
  AssetFactory
  StoryboardAnimatic
  Routing
  ShotBoard
  Delivery
  Commercial
}

///|
#derive(FromJson)
struct MoonWikiEvidenceProjection {
  source_id : String
  source_version : String
  source_digest : String
  provenance_ref : String
}

///|
#derive(FromJson)
struct IntakeIntentProjection {
  brief : MoonWikiEvidenceProjection
  bible : MoonWikiEvidenceProjection
  script : MoonWikiEvidenceProjection
}

///|
#derive(FromJson)
struct IntakeClientNeedProjection {
  customer : String
  payable_problem : String
  audience : String
  channels : Array[String]
  acceptance_method : String
  repeat_purchase_hypothesis : String
}

///|
#derive(FromJson)
struct IntakeContractProjection {
  contract_ref : String
  budget_ceiling_cny : Double
  revision_limit : Int32
  target_duration_seconds : Int32
  deliverables : Array[String]
  payment_milestones : Array[String]
}

///|
#derive(FromJson)
struct IntakeConstraintsProjection {
  rights_owner : String
  rights_confirmed : Bool
  rights_constraints : Array[String]
  confidentiality_class : String
  permitted_provider_ids : Array[String]
  prohibited_provider_ids : Array[String]
  permitted_data_class : String
}

///|
#derive(FromJson)
struct IntakeStrategyProjection {
  project_title : String
  objective : String
  narrative_proposition : String
  tone : String
  claims : Array[String]
  success_metrics : Array[String]
  negative_constraints : Array[String]
}

///|
#derive(FromJson)
struct NeedsPacketProjection {
  contract : String
  packet_id : String
  packet_version : Int32
  exported_at : String
  evidence_refs : Array[MoonWikiEvidenceProjection]
  intent_refs : IntakeIntentProjection
  client_need : IntakeClientNeedProjection
  contract_boundary : IntakeContractProjection
  constraints : IntakeConstraintsProjection
  creative_strategy : IntakeStrategyProjection
  unresolved_questions : Array[String]
  publication_authority : Bool
  provider_execution_authority : Bool
}

///|
#derive(FromJson)
struct IntakeValidationProjection {
  complete : Bool
  errors : Array[String]
  unresolved_questions : Array[String]
  provenance_digest : String
}

///|
#derive(FromJson)
struct ImportedIntakeProjection {
  packet : NeedsPacketProjection
  validation : IntakeValidationProjection
  imported_at : String
  immutable : Bool
}

///|
#derive(FromJson)
struct IntakeDecisionProjection {
  packet_id : String
  packet_version : Int32
  provenance_digest : String
  decision : String
  actor : String
  actor_role : String
  note : String
  decided_at : String
  human_confirmed : Bool
  decision_digest : String
}

///|
#derive(FromJson)
struct IntakeBindingProjection {
  binding_id : String
  project_id : String
  project_revision : Int32
  intake_id : String
  intake_version : Int32
  intake_provenance_digest : String
  approval_digest : String
}

///|
#derive(FromJson)
struct NeedsIntakeWorkspaceProjection {
  intakes : Array[ImportedIntakeProjection]
  decisions : Array[IntakeDecisionProjection]
  bindings : Array[IntakeBindingProjection]
  publication_authority : Bool
  provider_execution_authority : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AssetVersionRefProjection {
  id : String
  version : Int32
  digest : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AssetFactorySpecProjection {
  asset_id : String
  asset_version : Int32
  kind : String
  capability : String
  title : String
  variant_limit : Int32
  retry_limit : Int32
  cost_ceiling_cny : Double
  dependent_shot_ids : Array[String]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AssetFactoryPlanProjection {
  plan : AssetVersionRefProjection
  project_id : String
  project_revision : Int32
  specs : Array[AssetFactorySpecProjection]
  total_cost_ceiling_cny : Double
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AssetFactoryDecisionProjection {
  plan : AssetVersionRefProjection
  decision : String
  actor : String
  actor_role : String
  decided_at : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AssetFactoryVariantProjection {
  variant_id : String
  asset_id : String
  asset_version : Int32
  variant : Int32
  modality : String
  state : String
  output_digest : String?
  cost_cny : Double
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AssetFactoryApprovedProjection {
  reference : Json
  variant_id : String
  modality : String
  approval_actor : String
  approval_digest : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AnimaticRenderRefProjection {
  id : String
  version : Int32
  digest : String
}

///|
#derive(FromJson)
struct AnimaticBudgetProjection {
  planned_cny : Double
  actual_cny : Double
  within_ceiling : Bool
  evidence_digest : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AnimaticRenderProjection {
  reference : AnimaticRenderRefProjection
  panel_count : Int32
  duration_seconds : Int32
  storyboard_sheet_digest : String
  video_digest : String
  budget : AnimaticBudgetProjection
  provider : String
  model : String
  immutable : Bool
}

///|
#derive(FromJson)
struct AnimaticAttemptProjection {
  attempt_id : String
  attempt : Int32
  state : String
  failure : String?
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AnimaticApprovalProjection {
  rendered : AnimaticRenderProjection
  actor : String
  actor_role : String
  approval_digest : String
}

///|
#derive(FromJson)
struct AnimaticWorkspaceProjection {
  plans : Array[Json]
  attempts : Array[AnimaticAttemptProjection]
  renders : Array[AnimaticRenderProjection]
  approvals : Array[AnimaticApprovalProjection]
  publication_authority : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct PostprocessTaskProjection {
  reference : AnimaticRenderRefProjection
  operation : String
  provider : String
  model : String
  cost_ceiling_cny : Double
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct PostprocessOutputProjection {
  reference : Json
  operation : String
  cost_cny : Double
  provenance_digest : String
  immutable : Bool
}

///|
#derive(FromJson)
struct PostprocessWorkspaceProjection {
  tasks : Array[PostprocessTaskProjection]
  outputs : Array[PostprocessOutputProjection]
  bindings : Array[Json]
  total_cost_cny : Double
  publication_authority : Bool
  provider_execution_authority : Bool
}

///|
#derive(FromJson)
struct AnalyzerTaskProjection {
  reference : AnimaticRenderRefProjection
  analyzer : String
  execution_mode : String
}

///|
#derive(FromJson)
struct AnalyzerFindingProjection {
  analyzer : String
  governance_dimension : String
  status : String
  evidence_digest : String
  human_decision_required : Bool
}

///|
#derive(FromJson)
struct AnalyzerWorkspaceProjection {
  tasks : Array[AnalyzerTaskProjection]
  receipts : Array[Json]
  findings : Array[AnalyzerFindingProjection]
  total_cost_cny : Double
  human_decisions : Int32
  provider_execution_authority : Bool
  publication_authority : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AssetFactoryBindingProjection {
  binding_id : String
  shot_id : String
  assets : Array[Json]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct AssetFactoryWorkspaceProjection {
  plans : Array[AssetFactoryPlanProjection]
  plan_decisions : Array[AssetFactoryDecisionProjection]
  variants : Array[AssetFactoryVariantProjection]
  findings : Array[Json]
  approved_assets : Array[AssetFactoryApprovedProjection]
  shot_bindings : Array[AssetFactoryBindingProjection]
  total_spent_cny : Double
  publication_authority : Bool
  provider_execution_authority : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct GateProjection {
  name : String
  status : String
  ready : Bool
  reasons : Array[String]
  receipt : Json?
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ArtifactDecisionProjection {
  decision : String
  actor : String
  actor_role : String
  note : String
  digest : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ArtifactProjection {
  artifact_id : String
  artifact_type : String
  version : Int32
  digest : String
  status : String
  content : Json
  latest_decision : ArtifactDecisionProjection?
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct SceneProjection {
  id : String
  title : String
  summary : String
  shot_ids : Array[String]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct EpisodeProjection {
  id : String
  title : String
  scenes : Array[SceneProjection]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ShotQcProjection {
  status : String
  findings : Array[Json]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ShotProjection {
  id : String
  episode_id : String
  scene_id : String
  order : Int32
  duration_seconds : Double
  prompt : String
  subtitle : String
  framing : String
  location : String
  status : String
  asset_id : String?
  provider_attempt_id : String?
  qc : ShotQcProjection
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct BudgetProjection {
  currency : String
  maximum : Double
  reserved : Double
  spent : Double
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct RoutingRetryProjection {
  maximum_attempts : Int32
  backoff_seconds : Int32
  retryable_failures : Array[String]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct RouteProjection {
  route_id : String
  capability : String
  asset_class : String
  asset_ids : Array[String]
  provider : String
  model : String
  model_version : String
  permitted_data_class : String
  fallback : Array[String]
  retry_policy : RoutingRetryProjection
  unit_estimate_cny : Double
  cost_ceiling_cny : Double
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct RoutingContentProjection {
  routes : Array[RouteProjection]
  estimated_total_cny : Double
  total_ceiling_cny : Double
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct RoutingPlanProjection {
  version : Int32
  digest : String
  content : RoutingContentProjection
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct EconomicsProjection {
  provider_cost_cny : Double
  recognized_revenue_cny : Double
  gross_margin_cny : Double
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct MasterMediaProjection {
  duration_seconds : Int32
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct MasterProjection {
  master_id : String
  version : Int32
  digest : String
  sha256 : String
  media : MasterMediaProjection
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct DeliveryPackageContentProjection {
  master_digest : String
  formats : Array[String]
  destinations : Array[String]
  provenance_included : Bool
  manifest_digest : String
  rights_ledger_digest : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct DeliveryPackageProjection {
  version : Int32
  digest : String
  content : DeliveryPackageContentProjection
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct HandoffRecordRefProjection {
  record_id : String
  record_version : String
  record_digest : String
  provenance_ref : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct FinalDeliverableHandoffProjection {
  record : HandoffRecordRefProjection
  episode_id : String
  export_job_id : String
  editor_output_digest : String
  prepared_at : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct OutcomeHandoffProjection {
  contract : String
  eligible_final_deliverables : Array[FinalDeliverableHandoffProjection]
  production_outcomes : Array[Json]
  external_handoff_requests : Array[Json]
  publication_authority : Bool
  payment_authority : Bool
  external_effect_authorized : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ProjectProjection {
  contract : String
  id : String
  title : String
  objective : String
  audience : String
  channels : Array[String]
  target_duration_seconds : Int32
  revision : Int32
  stage : String
  current_gate : String?
  gates : Map[String, GateProjection]
  brief : ArtifactProjection?
  rights : ArtifactProjection?
  bible : ArtifactProjection?
  script : ArtifactProjection?
  claims_ledger : ArtifactProjection?
  storyboard : ArtifactProjection?
  animatic : ArtifactProjection?
  episodes : Array[EpisodeProjection]
  shots : Array[ShotProjection]
  budget : BudgetProjection
  model_routing_plan : RoutingPlanProjection?
  generation_attempts : Json
  master : MasterProjection?
  delivery_package : DeliveryPackageProjection?
  delivery_milestone_acceptances : Array[Json]
  publication_authorizations : Array[Json]
  publication_receipts : Array[Json]
  performance_reviews : Array[Json]
  outcome_handoff : OutcomeHandoffProjection
  governance_invalidations : Array[String]
  economics : EconomicsProjection
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ProjectSummaryProjection {
  project_id : String
  title : String
  revision : Int32
  stage : String
  current_gate : String?
  next_gate : String?
  updated_at : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ProjectListProjection {
  projects : Array[ProjectSummaryProjection]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct RoutedShotBinding {
  shot_id : String
  route_id : String
  job_id : String
  cost_ceiling_cny : Double
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct RoutedExecutionSummary {
  execution_id : String
  revision : Int32
  state : String
  record_digest : String
  shots : Array[RoutedShotBinding]
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct RoutedListProjection {
  executions : Array[RoutedExecutionSummary]
  publication_authority : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct DeliveryBuildProjection {
  build_id : String
  build_digest : String
  state : String
  revision : Int32
  attempt_count : Int32
  recovery_count : Int32
  master_sha256 : String
  delivery_digest : String
  download_url : String?
  last_error : String?
  record_digest : String
  publication_authority : Bool
  cover_frames : Array[DeliveryCoverFrameProjection]?
  videos : Array[DeliveryVideoProjection]?
}

///|
#derive(FromJson)
struct DeliveryCoverFrameProjection {
  cover_id : String
  source_variant : String
  timestamp_seconds : Double
  format : String
  name : String
  sha256 : String
  preview_url : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct DeliveryListProjection {
  builds : Array[DeliveryBuildProjection]
  publication_authority : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ClientBrandProjection {
  name : String
  accent : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ClientPortalProjection {
  contract : String
  portal_id : String
  project_id : String
  master_sha256 : String
  delivery_digest : String
  build_id : String
  build_digest : String
  client_name : String
  brand : ClientBrandProjection
  scopes : Array[String]
  expires_at : String
  status : String
  revision : Int32
  created_by : String
  created_by_role : String
  created_at : String
  updated_at : String
  record_digest : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct PortalListProjection {
  portals : Array[ClientPortalProjection]
  publication_authority : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ClientPortalCreatedProjection {
  portal : ClientPortalProjection
  client_url : String
  raw_token_returned_once : Bool
  external_effect_performed : Bool
  publication_authority : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct BillingProjection {
  contract : String
  billing_id : String
  project_id : String
  kind : String
  currency : String
  amount : Double
  reference : String
  state : String
  quoted_at : String
  due_at : String?
  paid_at : String?
  waived_at : String?
  revision : Int32
  record_digest : String
  payment_effect_performed : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct BillingListProjection {
  entries : Array[BillingProjection]
  payment_effect_performed : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct LeadProjection {
  contract : String
  lead_id : String
  version : Int32
  digest : String
  customer : String
  customer_contact_ref : String
  payable_problem : String
  baseline_cost_cny : Double
  baseline_time_hours : Double
  channels : Array[String]
  measurable_acceptance : Array[String]
  repeat_hypothesis : String
  status : String
  qualification : Json?
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct QuotedProjectProjection {
  project_id : String
  title : String
  objective : String
  audience : String
  rights_owner : String
  target_duration_seconds : Int32
  production_budget_cny : Double
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct MarginProjection {
  quoted_revenue_cny : Double
  provider_cost_cny : Double
  labor_cost_cny : Double
  other_cost_cny : Double
  direct_cost_cny : Double
  gross_margin_cny : Double
  gross_margin_rate : Double
  contingency_cny : Double
  contribution_margin_cny : Double
  contribution_margin_rate : Double
  founder_hours : Double
  digest : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct QuoteProjection {
  contract : String
  quote_id : String
  version : Int32
  digest : String
  source_lead_id : String
  source_lead_version : Int32
  source_lead_digest : String
  project : QuotedProjectProjection
  deliverables : Array[String]
  revision_rounds : Int32
  provider_overage_policy : String
  milestones : Array[Json]
  restrictions : Json
  schedule : Json
  forecast : MarginProjection
  status : String
  internal_approvals : Json
  client_acceptance : Json?
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ResourceProjection {
  contract : String
  resource_id : String
  version : Int32
  digest : String
  name : String
  role : String
  skills : Array[String]
  weekly_hours : Double
  available_from : String
  available_to : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ReservationProjection {
  contract : String
  reservation_id : String
  revision : Int32
  digest : String
  quote_id : String
  quote_version : Int32
  quote_digest : String
  resource_id : String
  role : String
  skills : Array[String]
  start_date : String
  end_date : String
  hours : Double
  depends_on : Array[String]
  status : String
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct ConversionProjection {
  contract : String
  quote_id : String
  quote_version : Int32
  quote_digest : String
  capacity_digest : String
  project_id : String
  actor : String
  actor_role : String
  converted_at : String
  digest : String
  payment_effect_performed : Bool
  publication_authority : Bool
  initialization_status : String?
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct CommercialDashboardProjection {
  contract : String
  revision : Int32
  record_digest : String
  leads : Array[LeadProjection]
  quotes : Array[QuoteProjection]
  resources : Array[ResourceProjection]
  reservations : Array[ReservationProjection]
  conversions : Array[ConversionProjection]
  external_effects : Bool
}

///|
#derive(FromJson)
#warnings("-unused_field")
struct CapacityBoardProjection {
  contract : String
  quote_id : String
  quote_version : Int32
  quote_digest : String
  reservations : Array[ReservationProjection]
  utilization : Array[Json]
  conflicts : Array[Json]
  ready : Bool
  calculated_at : String
  digest : String
}

///|
#derive(FromJson)
struct TowerSpendPlanProjection {
  provider_cny : Double
  labor_cny : Double
  other_cny : Double
  direct_cny : Double
  contingency_cny : Double
  revenue_cny : Double
  gross_margin_cny : Double
  contribution_margin_cny : Double
  founder_hours : Double
}

///|
#derive(FromJson)
struct TowerProviderCostProjection {
  generation_attempts_cny : Double
  asset_factory_cny : Double
  animatic_cny : Double
  postprocess_cny : Double
  automated_qc_cny : Double
  operational_total_cny : Double
  confirmed_total_cny : Double?
  discrepancy_cny : Double?
  evidence_state : String
}

///|
#derive(FromJson)
struct TowerSpendActualProjection {
  provider : TowerProviderCostProjection
  labor_cny : Double?
  other_cny : Double?
  direct_cny : Double?
  revenue_cny : Double?
  gross_margin_cny : Double?
  contribution_margin_cny : Double?
  founder_hours : Double?
  completed_labor_hours : Double?
}

///|
#derive(FromJson)
struct TowerSpendVarianceProjection {
  provider_cny : Double?
  labor_cny : Double?
  other_cny : Double?
  direct_cny : Double?
  revenue_cny : Double?
  gross_margin_cny : Double?
  contribution_margin_cny : Double?
  founder_hours : Double?
}

///|
#derive(FromJson)
struct TowerRemainingProjection {
  total_shots : Int32
  shots_without_output : Int32
  shots_awaiting_qc : Int32
  creative_approvals_remaining : Int32
  routing_approval_remaining : Bool
  master_work_remaining : Bool
  client_acceptance_remaining : Bool
  delivery_work_remaining : Bool
  performance_review_remaining : Bool
  work_units_total : Int32
  work_units_complete : Int32
  completion_rate : Double
  next_actions : Array[String]
}

///|
#derive(FromJson)
struct TowerScheduleProjection {
  as_of_date : String
  start_date : String?
  promised_delivery_date : String?
  forecast_completion_date : String?
  drift_days : Int32?
  days_to_delivery : Int32?
  risk : String
  basis : Array[String]
}

///|
#derive(FromJson)
struct TowerRevisionProjection {
  included_rounds : Int32?
  used_rounds : Int32
  remaining_rounds : Int32?
  overage_rounds : Int32?
  state : String
}

///|
#derive(FromJson)
struct TowerAssignmentProjection {
  command_id : String
  exception_id : String
  exception_digest : String
  version : Int32
  owner : String
  owner_role : String
  action_due_date : String
  note : String
  assigned_by : String
  assigned_by_role : String
  assigned_at : String
  digest : String
}

///|
#derive(FromJson)
struct TowerExceptionProjection {
  exception_id : String
  project_id : String?
  kind : String
  severity : String
  summary : String
  evidence_refs : Array[String]
  digest : String
  assignment : TowerAssignmentProjection?
}

///|
#derive(FromJson)
struct TowerReallocationProjection {
  resource_id : String
  resource_name : String
  role : String
  available_hours : Double
  matched_skills : Array[String]
}

///|
#derive(FromJson)
struct TowerCapacityConflictProjection {
  conflict_id : String
  exception_id : String
  resource_id : String
  resource_name : String
  role : String
  reservation_ids : Array[String]
  project_ids : Array[String]
  overlap_start : String
  overlap_end : String
  reserved_hours : Double
  weekly_hours : Double
  overbooked_hours : Double
  reallocation_candidates : Array[TowerReallocationProjection]
  digest : String
}

///|
#derive(FromJson)
struct TowerProjectProjection {
  project_id : String
  project_revision : Int32
  title : String
  stage : String
  current_gate : String?
  quote_id : String?
  quote_version : Int32?
  quote_digest : String?
  actuals_version : Int32?
  actuals_digest : String?
  actuals_observed_at : String?
  actuals_evidence_refs : Array[String]
  planned : TowerSpendPlanProjection?
  actual : TowerSpendActualProjection
  variance : TowerSpendVarianceProjection?
  schedule : TowerScheduleProjection
  remaining : TowerRemainingProjection
  revisions : TowerRevisionProjection
  accepted_minutes : Double?
  cost_per_accepted_minute_cny : Double?
  capacity_conflict_ids : Array[String]
  exception_ids : Array[String]
  missing_evidence : Array[String]
  digest : String
}

///|
#derive(FromJson)
struct TowerTotalsProjection {
  project_count : Int32
  projects_with_accepted_quotes : Int32
  planned_revenue_cny : Double
  planned_direct_cost_cny : Double
  planned_contribution_margin_cny : Double
  actual_provider_cost_cny : Double
  actual_labor_cost_cny : Double?
  actual_other_cost_cny : Double?
  actual_revenue_cny : Double?
  actual_gross_margin_cny : Double?
  actual_contribution_margin_cny : Double?
  planned_founder_hours : Double
  actual_founder_hours : Double?
  projects_at_sla_risk : Int32
  open_exception_count : Int32
  unowned_exception_count : Int32
}

///|
#derive(FromJson)
struct ProductionControlTowerProjection {
  contract : String
  pack_id : String
  pack_version : String
  as_of_date : String
  projects : Array[TowerProjectProjection]
  capacity_conflicts : Array[TowerCapacityConflictProjection]
  exceptions : Array[TowerExceptionProjection]
  totals : TowerTotalsProjection
  missing_evidence : Array[String]
  publication_authority : Bool
  payment_effect_performed : Bool
  external_effect_authorized : Bool
  digest : String
}

///|
struct CreateForm {
  project_id : String
  title : String
  objective : String
  audience : String
  channels : String
  rights_owner : String
  rights_confirmed : Bool
  duration_seconds : String
  maximum_budget_cny : String
}

///|
struct OperatorForm {
  actor : String
  role : String
  recorded_at : String
  note : String
  human_confirmed : Bool
}

///|
struct CommercialForm {
  customer : String
  contact_ref : String
  payable_problem : String
  baseline_cost_cny : String
  baseline_hours : String
  measurable_acceptance : String
  repeat_hypothesis : String
}

///|
fn commercial_lead_form_ready(form : CommercialForm) -> Bool {
  let baseline_hours = @string.parse_double(form.baseline_hours) catch {
    _ => 0.0
  }
  let baseline_cost = @string.parse_double(form.baseline_cost_cny) catch {
    _ => -1.0
  }
  form.customer.trim() != "" &&
  form.payable_problem.trim() != "" &&
  form.measurable_acceptance.trim() != "" &&
  form.repeat_hypothesis.trim() != "" &&
  baseline_cost >= 0.0 &&
  baseline_hours > 0.0
}

///|
struct QuoteForm {
  project_id : String
  title : String
  objective : String
  audience : String
  rights_owner : String
  duration_seconds : String
  production_budget_cny : String
  start_date : String
  delivery_date : String
  deliverables : String
  quoted_revenue_cny : String
  provider_cost_cny : String
  labor_cost_cny : String
  other_cost_cny : String
  founder_hours : String
  contingency_percent : String
  deposit_cny : String
  animatic_cny : String
  master_cny : String
}

///|
struct CapacityForm {
  resource_name : String
  resource_role : String
  resource_skills : String
  weekly_hours : String
  available_from : String
  available_to : String
  resource_id : String
  reservation_skills : String
  depends_on : String
  reservation_start : String
  reservation_end : String
  reservation_hours : String
}

///|
struct ControlTowerActualsForm {
  provider_cost_confirmed_cny : String
  labor_cost_cny : String
  other_cost_cny : String
  recognized_revenue_cny : String
  founder_hours : String
  completed_labor_hours : String
  forecast_completion_date : String
  evidence_refs : String
  provider_cost_reconciled : Bool
}

///|
struct ControlTowerOwnershipForm {
  action_due_date : String
}

///|
struct RoutingForm {
  route_id : String
  provider : String
  model : String
  model_version : String
  permitted_data_class : String
  cost_ceiling_cny : String
  total_cost_ceiling_cny : String
  retry_limit : String
  fallback_route_ids : String
}

///|
struct QcForm {
  shot_id : String
  attempt_id : String
  route_id : String
  prompt_digest : String
  source_asset_digests : String
  cost_cny : String
  output_digest : String
  attempt_status : String
  dimension : String
  finding_status : String
  evidence_digest : String
  finding_version : String
  finding_digest : String
  note : String
}

///|
struct DeliveryGovernanceForm {
  video_digest : String
  audio_digest : String
  subtitle_digest : String
  provenance_digest : String
  ai_label : String
  destination_ids : String
  manifest_digest : String
  rights_ledger_digest : String
  destination_id : String
  publication_scope : String
  publication_expires_at : String
  publication_receipt_digest : String
  publication_authority_ref : String
  performance_status : String
  performance_evidence_digest : String
  reach : String
  completion_rate : String
  conversion_rate : String
  revenue_cny : String
  provider_cost_cny : String
  founder_hours : String
  repeat_purchase_status : String
}

///|
struct ClientOpsForm {
  client_name : String
  brand_name : String
  brand_accent : String
  expires_at : String
  billing_kind : String
  billing_state : String
  billing_currency : String
  billing_amount : String
  billing_due_at : String
  billing_reference : String
  repeat_project_id : String
  repeat_title : String
  repeat_objective : String
  repeat_audience : String
  repeat_rights_owner : String
  repeat_duration_seconds : String
  repeat_budget_cny : String
}

///|
struct Model {
  tab : StudioTab
  tab_generation : Int32
  loading : Bool
  busy : Bool
  projects : Array[ProjectSummaryProjection]
  selected_project_id : String
  project_generation : Int32
  project_selection_generation : Int32
  project_pending : Array[String]
  project_load_errors : Array[(String, String)]
  command_notices : Array[String]
  project : ProjectProjection?
  routed : Array[RoutedExecutionSummary]
  delivery_builds : Array[DeliveryBuildProjection]
  delivery_media_selection : (String, String, String)?
  delivery_media_generation : Int32
  delivery_caption_preview : String?
  delivery_caption_error : String?
  delivery_caption_loading : Bool
  delivery_caption_identity : (String, String, String)?
  delivery_transcript : DeliveryTranscript
  delivery_cut_drafts : Map[String, DeliveryCutDraftSet]
  cut_player : CutPlayer?
  cut_player_generation : Int32
  delivery_cut_storage_notices : Map[String, String]
  delivery_cut_storage_blocked : Array[String]
  delivery_cover_drafts : Map[String, DeliveryCoverDraftSet]
  delivery_cover_storage_notices : Map[String, String]
  delivery_cover_storage_blocked : Array[String]
  client_portals : Array[ClientPortalProjection]
  billing_entries : Array[BillingProjection]
  latest_client_url : String?
  client_urls : Map[String, String]
  commercial : CommercialDashboardProjection?
  capacity_board : CapacityBoardProjection?
  control_tower : ProductionControlTowerProjection?
  needs_intake : NeedsIntakeWorkspaceProjection?
  asset_factory : AssetFactoryWorkspaceProjection?
  asset_plan_draft : String
  animatic_workspace : AnimaticWorkspaceProjection?
  animatic_plan_draft : String
  postprocess_workspace : PostprocessWorkspaceProjection?
  postprocess_task_draft : String
  analyzer_workspace : AnalyzerWorkspaceProjection?
  analyzer_task_draft : String
  selected_intake_id : String
  intake_packet_draft : String
  intake_seed_project_id : String
  selected_lead_id : String
  selected_quote_id : String
  selected_artifact_kind : String
  artifact_draft : String
  artifact_drafts : Map[(String, String), String]
  create : CreateForm
  operator : OperatorForm
  commercial_form : CommercialForm
  quote_form : QuoteForm
  capacity_form : CapacityForm
  control_tower_actuals_form : ControlTowerActualsForm
  control_tower_ownership_form : ControlTowerOwnershipForm
  routing_form : RoutingForm
  qc_form : QcForm
  delivery_governance_form : DeliveryGovernanceForm
  client_ops_form : ClientOpsForm
  status : String
  error : String?
  command_sequence : Int32
}

///|
enum Msg {
  Bootstrap
  SelectTab(StudioTab)
  BeginProject
  SelectProject(String)
  RefreshProject
  LoadedProjects(Result[ProjectListProjection, Error])
  LoadedProject(ProjectRequest, Result[ProjectProjection, Error])
  LoadedRouted(ProjectRequest, Result[RoutedListProjection, Error])
  LoadedDeliveries(ProjectRequest, Result[DeliveryListProjection, Error])
  SelectDeliveryMedia(String, String)
  RetryDeliveryMedia
  SearchDeliveryTranscript(Int32, String)
  SeekDeliveryCue(Int32, Int32)
  DeliveryPlayerEvent(Int32, String, Double, Double)
  LoadedDeliveryMediaCaptions(
    Int32,
    String,
    Result[DeliveryCaptionPreviewProjection, Error],
  )
  LoadedPortals(ProjectRequest, Result[PortalListProjection, Error])
  LoadedBilling(ProjectRequest, Result[BillingListProjection, Error])
  CreatedClientPortal(
    ProjectRequest,
    Result[ClientPortalCreatedProjection, Error],
  )
  LoadedCommercial(Result[CommercialDashboardProjection, Error])
  LoadedCapacity(Result[CapacityBoardProjection, Error])
  LoadedControlTower(Result[ProductionControlTowerProjection, Error])
  RefreshControlTower
  SetControlTowerActualsField(String, String)
  ToggleProviderCostReconciled
  RecordControlTowerActuals
  SetControlTowerOwnershipDue(String)
  AssignControlTowerException(String)
  LoadedNeedsIntake(Result[NeedsIntakeWorkspaceProjection, Error])
  LoadedAssetFactory(
    ProjectRequest,
    Result[AssetFactoryWorkspaceProjection, Error],
  )
  SetAssetPlanDraft(String)
  RecordAssetPlan
  DecideAssetPlan(String)
  RunAssetFactory
  RecordAssetVariantQc(String)
  ApproveAssetVariant(String)
  BindAssetFactoryShots
  LoadedAnimaticWorkspace(
    ProjectRequest,
    Result[AnimaticWorkspaceProjection, Error],
  )
  SetAnimaticPlanDraft(String)
  RecordAnimaticPlan
  RenderAnimatic
  ApproveRenderedAnimatic
  LoadedPostprocessWorkspace(
    ProjectRequest,
    Result[PostprocessWorkspaceProjection, Error],
  )
  SetPostprocessTaskDraft(String)
  RecordPostprocessTask
  RunPostprocessTask
  LoadedAnalyzerWorkspace(
    ProjectRequest,
    Result[AnalyzerWorkspaceProjection, Error],
  )
  SetAnalyzerTaskDraft(String)
  RecordAnalyzerTask
  RunAnalyzerTask
  SelectIntake(String)
  SetIntakePacketDraft(String)
  SetIntakeSeedProjectId(String)
  ImportNeedsPacket
  DecideNeedsIntake(String)
  SeedProjectFromIntake
  ActionCompleted(ProjectRequest, String, Result[Json, Error])
  CreatedProject(ProjectRequest, Result[ProjectProjection, Error])
  SetCreateField(String, String)
  SetRightsConfirmed(Bool)
  CreateProject
  SelectArtifact(String)
  SetArtifactDraft(String)
  ReviseArtifact
  DecideArtifact(String)
  AdvanceGate(String)
  CreateRoutedExecution
  SetRoutingField(String, String)
  RecordRoutingPlan
  DecideRouting(String, String)
  SetQcField(String, String)
  SelectQcShot(String)
  RecordGenerationAttempt
  RecordQcFinding
  DecideQc(String)
  SetDeliveryGovernanceField(String, String)
  RecordMaster
  DecideMaster(String, String)
  RecordDeliveryPackage
  RecordDeliveryMilestone(String)
  AuthorizePublication(String)
  RecordPublicationObservation
  RecordPerformanceReview
  PrepareOutcomeHandoff(String)
  SetClientOpsField(String, String)
  CreateClientPortal
  ControlClientPortal(String, String)
  CreateBillingEntry
  TransitionBilling(String, String)
  CreateRepeatOrder
  RunRoutedShot(String, String, String)
  RunAllPendingShots(String)
  ConfirmBatchQc
  AddDeliveryCut
  EditDeliveryCut(Int32, String, String)
  ToggleDeliveryCut(Int32)
  RemoveDeliveryCut(Int32)
  RebindDeliveryCuts
  SaveDeliveryCutDrafts
  SelectCutPlayer(Int32)
  CloseCutPlayer
  RetryCutPlayer
  LoadedCutPlayer(Int32, Result[PromotedMasterPlayback, Error])
  CutPlayerEvent(Int32, String, Double, Double)
  MarkCutPlayer(Int32, String)
  PreviewCutPlayer(Int32)
  AddDeliveryCover
  EditDeliveryCover(Int32, String, String)
  ToggleDeliveryCover(Int32)
  RemoveDeliveryCover(Int32)
  RebindDeliveryCovers
  SaveDeliveryCoverDrafts
  CreateDeliveryBuild
  RunDeliveryAction(String, String)
  AcceptDelivery(String)
  SetOperatorField(String, String)
  SetHumanConfirmed(Bool)
  SetCommercialField(String, String)
  CreateLead
  SelectLead(String)
  QualifyLead(String)
  SetQuoteField(String, String)
  CreateOrReviseQuote
  SelectQuote(String)
  DecideQuote(String)
  SetCapacityField(String, String)
  CreateResource
  CreateReservation
  LoadCapacity
  ConvertQuote
  RefreshQuoteInitializations
  ResumeQuoteInitialization(String)
}

///|
fn starter_moonwiki_packet() -> String {
  let value =
    #|{
    #|  "contract": "moonwiki.mooncast-needs-export.v1",
    #|  "packet_id": "brand-episode-needs-001",
    #|  "packet_version": 1,
    #|  "exported_at": "2026-07-19T00:00:00+08:00",
    #|  "evidence_refs": [
    #|    {"source_id":"wiki-brief-001","source_version":"1","source_digest":"sha256:1111111111111111111111111111111111111111111111111111111111111111","provenance_ref":"moonwiki://projects/brand/brief"},
    #|    {"source_id":"wiki-bible-001","source_version":"1","source_digest":"sha256:2222222222222222222222222222222222222222222222222222222222222222","provenance_ref":"moonwiki://projects/brand/bible"},
    #|    {"source_id":"wiki-script-001","source_version":"1","source_digest":"sha256:3333333333333333333333333333333333333333333333333333333333333333","provenance_ref":"moonwiki://projects/brand/script"}
    #|  ],
    #|  "intent_refs": {
    #|    "brief":{"source_id":"wiki-brief-001","source_version":"1","source_digest":"sha256:1111111111111111111111111111111111111111111111111111111111111111","provenance_ref":"moonwiki://projects/brand/brief"},
    #|    "bible":{"source_id":"wiki-bible-001","source_version":"1","source_digest":"sha256:2222222222222222222222222222222222222222222222222222222222222222","provenance_ref":"moonwiki://projects/brand/bible"},
    #|    "script":{"source_id":"wiki-script-001","source_version":"1","source_digest":"sha256:3333333333333333333333333333333333333333333333333333333333333333","provenance_ref":"moonwiki://projects/brand/script"}
    #|  },
    #|  "client_need":{"customer":"Named design partner","payable_problem":"Produce a repeatable branded narrative episode faster than the current agency workflow","audience":"Customer-defined audience","channels":["review-only"],"acceptance_method":"Named client accepts the exact 3–8 minute master and provenance package","repeat_purchase_hypothesis":"Quarterly episode retainer"},
    #|  "contract_boundary":{"contract_ref":"contract:pending-signature","budget_ceiling_cny":20000,"revision_limit":2,"target_duration_seconds":240,"deliverables":["horizontal master","vertical master","subtitles","cover","provenance manifest"],"payment_milestones":["deposit","approved animatic","accepted master"]},
    #|  "constraints":{"rights_owner":"Named contract party","rights_confirmed":true,"rights_constraints":["licensed source assets only","named-human final review"],"confidentiality_class":"contract-confidential","permitted_provider_ids":["approved-provider"],"prohibited_provider_ids":[],"permitted_data_class":"rights-cleared-confidential"},
    #|  "creative_strategy":{"project_title":"Governed brand episode","objective":"Tell one complete branded story with measurable audience retention","narrative_proposition":"A character-led story demonstrates the product promise","tone":"confident, human, cinematic","claims":[],"success_metrics":["client acceptance","completion rate","repeat order"],"negative_constraints":["no invented product claims","no unlicensed identity"]},
    #|  "unresolved_questions":[],
    #|  "publication_authority":false,
    #|  "provider_execution_authority":false
    #|}
  value
}

///|
fn starter_asset_factory_plan(project : ProjectProjection) -> String {
  let shot_id = project.shots.get(0).map(shot => shot.id).unwrap_or("shot-001")
  let source_digest = "sha256:1111111111111111111111111111111111111111111111111111111111111111"
  let prompt_digest = "sha256:2222222222222222222222222222222222222222222222222222222222222222"
  let specs : Array[Json] = []
  for
    item in [
      ("hero", "character", "image"),
      ("main-location", "location", "image"),
      ("narrator", "voice", "voice"),
      ("episode-score", "music", "music"),
      ("hero-motion", "motion", "video"),
      ("style-copy", "text", "text"),
    ] {
    let (asset_id, kind, capability) = item
    specs.push({
      "asset_id": asset_id,
      "asset_version": 1,
      "kind": kind,
      "capability": capability,
      "title": asset_id,
      "intent": {
        "source_id": "moonwiki-" + asset_id,
        "source_version": "1",
        "source_digest": source_digest,
        "provenance_ref": "moonwiki://asset-intent/" + asset_id,
      },
      "prompt_digest": prompt_digest,
      "source_asset_refs": [],
      "rights_refs": ["rights://contract-cleared/" + asset_id],
      "continuity_key": "continuity:" + asset_id,
      "provider_adapter_id": "approved-" + capability,
      "provider": "approved-provider",
      "model": "approved-" + capability + "-model",
      "permitted_data_class": "rights-cleared-confidential",
      "variant_limit": 2,
      "retry_limit": 2,
      "cost_ceiling_cny": 0,
      "dependent_shot_ids": [shot_id],
    })
  }
  let value : Json = {
    "contract": "mooncast.asset-factory-plan.v1",
    "plan": { "id": "asset-factory:" + project.id, "version": 1, "digest": "" },
    "project_id": project.id,
    "project_revision": project.revision,
    "specs": specs,
    "total_cost_ceiling_cny": 0,
    "created_at": "2026-07-19T00:00:00+08:00",
    "publication_authority": false,
    "provider_execution_authority": false,
  }
  value.stringify(indent=2)
}

///|
fn starter_animatic_plan(
  project : ProjectProjection,
  factory : AssetFactoryWorkspaceProjection,
  current_version : Int32,
) -> String {
  guard project.bible is Some(bible) &&
    project.script is Some(script) &&
    project.storyboard is Some(storyboard) &&
    !factory.approved_assets.is_empty() else {
    return "{}"
  }
  let assets = factory.approved_assets.map(value => value.reference)
  let visual_ids : Array[String] = []
  let voice_ids : Array[String] = []
  let music_ids : Array[String] = []
  for approved in factory.approved_assets {
    match approved.reference {
      Object(fields) => {
        let id = match fields.get("asset_id") {
          Some(String(value)) => value
          _ => ""
        }
        let kind = match fields.get("kind") {
          Some(String(value)) => value
          _ => ""
        }
        if ["character", "location", "prop", "image", "motion"].contains(kind) {
          visual_ids.push(id)
        }
        if kind == "voice" {
          voice_ids.push(id)
        }
        if kind == "music" {
          music_ids.push(id)
        }
      }
      _ => ()
    }
  }
  let panels : Array[Json] = []
  for shot in project.shots {
    panels.push({
      "panel_id": "panel-" + shot.id,
      "scene_id": shot.scene_id,
      "shot_id": shot.id,
      "order": shot.order,
      "duration_ms": (shot.duration_seconds * 1000.0).to_int(),
      "caption": if shot.subtitle.trim() == "" {
        shot.prompt
      } else {
        shot.subtitle
      },
      "visual_asset_ids": visual_ids,
      "transition": "cut",
    })
  }
  let value : Json = {
    "contract": "mooncast.animatic-plan.v1",
    "reference": {
      "id": project.id + "-animatic-render-plan",
      "version": current_version,
      "digest": "",
    },
    "project_id": project.id,
    "project_revision": project.revision,
    "bible": {
      "id": bible.artifact_id,
      "version": bible.version,
      "digest": bible.digest,
    },
    "script": {
      "id": script.artifact_id,
      "version": script.version,
      "digest": script.digest,
    },
    "storyboard": {
      "id": storyboard.artifact_id,
      "version": storyboard.version,
      "digest": storyboard.digest,
    },
    "panels": panels,
    "approved_assets": assets,
    "temporary_voice_asset_ids": voice_ids,
    "temporary_music_asset_ids": music_ids,
    "caption_language": "zh-CN",
    "provider": "mooncast-native-storyboard",
    "model": "deterministic-animatic-v1",
    "cost_ceiling_cny": 1000,
    "retry_limit": 3,
    "created_at": "2026-07-19T00:00:00+08:00",
    "process_authority": false,
    "publication_authority": false,
  }
  value.stringify(indent=2)
}

///|
fn starter_postprocess_task(
  project : ProjectProjection,
  factory : AssetFactoryWorkspaceProjection,
) -> String {
  let sources = factory.approved_assets.map(value => value.reference)
  let value : Json = {
    "contract": "mooncast.postprocess-task.v1",
    "reference": {
      "id": project.id + "-lip-sync-task",
      "version": 1,
      "digest": "",
    },
    "project_id": project.id,
    "project_revision": project.revision,
    "operation": "lip-sync",
    "source_assets": sources,
    "prompt_digest": "sha256:3333333333333333333333333333333333333333333333333333333333333333",
    "rights_refs": ["rights://contract-cleared/postprocess"],
    "shot_ids": project.shots.map(shot => shot.id),
    "editor_project_id": project.id,
    "terminology_refs": [],
    "provider_adapter_id": "approved-lip-sync",
    "provider": "approved-provider",
    "model": "approved-lip-sync-model",
    "permitted_data_class": "rights-cleared-confidential",
    "cost_ceiling_cny": 1000,
    "retry_limit": 2,
    "created_at": "2026-07-19T00:00:00+08:00",
    "provider_execution_authority": false,
    "publication_authority": false,
  }
  value.stringify(indent=2)
}

///|
fn starter_analyzer_task(project : ProjectProjection) -> String {
  let shot = project.shots.iter().find_first(value => value.asset_id is Some(_))
  let shot_id = shot.map(value => value.id).unwrap_or("shot-required")
  let source = match shot {
    Some(value) => value.asset_id.unwrap_or("sha256:provider-output-required")
    None => "sha256:provider-output-required"
  }
  let duration_ms = shot
    .map(value => (value.duration_seconds * 1000.0).to_int())
    .unwrap_or(1000)
  let value : Json = {
    "contract": "mooncast.qc-analyzer-task.v1",
    "reference": {
      "id": project.id + "-codec-analysis",
      "version": 1,
      "digest": "",
    },
    "project_id": project.id,
    "project_revision": project.revision,
    "shot_id": shot_id,
    "attempt_digest": source,
    "source_artifact_digest": source,
    "analyzer": "codec",
    "execution_mode": "local-technical",
    "expected_duration_ms": duration_ms,
    "duration_tolerance_ms": 100,
    "subtitle_cue_count": 0,
    "subtitle_last_end_ms": 0,
    "subtitle_safe_area_ratio": 0.9,
    "identity_refs": [],
    "continuity_refs": [],
    "rights_refs": ["rights://contract-cleared/qc"],
    "permitted_data_class": "rights-cleared-confidential",
    "cost_ceiling_cny": 0,
    "retry_limit": 1,
    "created_at": "2026-07-19T00:00:00+08:00",
    "provider_execution_authority": false,
    "publication_authority": false,
  }
  value.stringify(indent=2)
}

///|
fn default_create_form() -> CreateForm {
  {
    project_id: "mooncast-episode-001",
    title: "Mooncast governed episode",
    objective: "Produce a complete 3–8 minute branded narrative episode",
    audience: "brand and IP content teams",
    channels: "review-only",
    rights_owner: "",
    rights_confirmed: false,
    duration_seconds: "240",
    maximum_budget_cny: "20000",
  }
}

///|
fn initial_model() -> Model {
  {
    tab: Overview,
    tab_generation: 0,
    loading: true,
    busy: false,
    projects: [],
    selected_project_id: "",
    project_generation: 0,
    project_selection_generation: 0,
    project_pending: [],
    project_load_errors: [],
    command_notices: [],
    project: None,
    routed: [],
    delivery_builds: [],
    delivery_media_selection: None,
    delivery_media_generation: 0,
    delivery_caption_preview: None,
    delivery_caption_error: None,
    delivery_caption_loading: false,
    delivery_caption_identity: None,
    delivery_transcript: empty_delivery_transcript(),
    delivery_cut_drafts: {},
    cut_player: None,
    cut_player_generation: 0,
    delivery_cut_storage_notices: {},
    delivery_cut_storage_blocked: [],
    delivery_cover_drafts: {},
    delivery_cover_storage_notices: {},
    delivery_cover_storage_blocked: [],
    client_portals: [],
    billing_entries: [],
    latest_client_url: None,
    client_urls: {},
    commercial: None,
    capacity_board: None,
    control_tower: None,
    needs_intake: None,
    asset_factory: None,
    asset_plan_draft: "",
    animatic_workspace: None,
    animatic_plan_draft: "",
    postprocess_workspace: None,
    postprocess_task_draft: "",
    analyzer_workspace: None,
    analyzer_task_draft: "",
    selected_intake_id: "",
    intake_packet_draft: starter_moonwiki_packet(),
    intake_seed_project_id: "brand-episode-001",
    selected_lead_id: "",
    selected_quote_id: "",
    selected_artifact_kind: "brief",
    artifact_draft: "{}",
    artifact_drafts: {},
    create: default_create_form(),
    operator: {
      actor: "creative-director",
      role: "creative-director",
      recorded_at: "",
      note: "Reviewed in Mooncast Studio against the exact displayed revision.",
      human_confirmed: false,
    },
    commercial_form: {
      customer: "",
      contact_ref: "",
      payable_problem: "",
      baseline_cost_cny: "0",
      baseline_hours: "",
      measurable_acceptance: "Accepted 3–8 minute master\nRights and provenance package",
      repeat_hypothesis: "Quarterly content-operation retainer",
    },
    quote_form: {
      project_id: "design-partner-episode-001",
      title: "Design partner episode",
      objective: "Deliver an accepted 3–8 minute branded narrative master",
      audience: "customer-defined audience",
      rights_owner: "",
      duration_seconds: "240",
      production_budget_cny: "20000",
      start_date: "",
      delivery_date: "",
      deliverables: "Horizontal master\nVertical master\nSubtitles\nCover images\nRights and provenance manifest",
      quoted_revenue_cny: "40000",
      provider_cost_cny: "6000",
      labor_cost_cny: "10000",
      other_cost_cny: "2000",
      founder_hours: "30",
      contingency_percent: "15",
      deposit_cny: "16000",
      animatic_cny: "12000",
      master_cny: "12000",
    },
    capacity_form: {
      resource_name: "",
      resource_role: "creative-director",
      resource_skills: "creative-direction, editorial-review",
      weekly_hours: "20",
      available_from: "",
      available_to: "",
      resource_id: "",
      reservation_skills: "creative-direction",
      depends_on: "",
      reservation_start: "",
      reservation_end: "",
      reservation_hours: "20",
    },
    control_tower_actuals_form: {
      provider_cost_confirmed_cny: "",
      labor_cost_cny: "",
      other_cost_cny: "",
      recognized_revenue_cny: "",
      founder_hours: "",
      completed_labor_hours: "",
      forecast_completion_date: "",
      evidence_refs: "",
      provider_cost_reconciled: false,
    },
    control_tower_ownership_form: { action_due_date: "", },
    routing_form: {
      route_id: "primary-video-route",
      provider: "configured-video-provider",
      model: "configured-video-model",
      model_version: "pinned-version",
      permitted_data_class: "contract-cleared-production-assets",
      cost_ceiling_cny: "300",
      total_cost_ceiling_cny: "6000",
      retry_limit: "2",
      fallback_route_ids: "",
    },
    qc_form: {
      shot_id: "",
      attempt_id: "attempt-001",
      route_id: "primary-video-route",
      prompt_digest: "sha256:prompt-evidence-required",
      source_asset_digests: "",
      cost_cny: "0",
      output_digest: "sha256:provider-output-required",
      attempt_status: "succeeded",
      dimension: "technical",
      finding_status: "pass",
      evidence_digest: "sha256:qc-evidence-required",
      finding_version: "1",
      finding_digest: "",
      note: "Independent QC evidence reviewed against the exact shot output.",
    },
    delivery_governance_form: {
      video_digest: "sha256:editor-video-master-required",
      audio_digest: "sha256:editor-audio-master-required",
      subtitle_digest: "sha256:subtitle-master-required",
      provenance_digest: "sha256:provenance-manifest-required",
      ai_label: "ai-assisted-production",
      destination_ids: "client-delivery",
      manifest_digest: "sha256:delivery-manifest-required",
      rights_ledger_digest: "sha256:rights-ledger-required",
      destination_id: "client-delivery",
      publication_scope: "exact accepted delivery package only",
      publication_expires_at: "",
      publication_receipt_digest: "",
      publication_authority_ref: "authority:",
      performance_status: "observed",
      performance_evidence_digest: "",
      reach: "0",
      completion_rate: "0",
      conversion_rate: "0",
      revenue_cny: "0",
      provider_cost_cny: "0",
      founder_hours: "0",
      repeat_purchase_status: "not-yet-observed",
    },
    client_ops_form: {
      client_name: "",
      brand_name: "Mooncast client",
      brand_accent: "#b8ff61",
      expires_at: "2026-08-26T23:59:59+08:00",
      billing_kind: "deposit",
      billing_state: "quoted",
      billing_currency: "CNY",
      billing_amount: "0",
      billing_due_at: "2026-07-26T23:59:59+08:00",
      billing_reference: "contract:milestone:",
      repeat_project_id: "repeat-episode-002",
      repeat_title: "Repeat episode",
      repeat_objective: "Produce the next episode using only explicitly selected reusable assets",
      repeat_audience: "customer-defined audience",
      repeat_rights_owner: "",
      repeat_duration_seconds: "240",
      repeat_budget_cny: "20000",
    },
    status: "Loading canonical Mooncast state…",
    error: None,
    command_sequence: 0,
  }
}

///|
fn artifact_for(
  project : ProjectProjection,
  kind : String,
) -> ArtifactProjection? {
  match kind {
    "brief" => project.brief
    "rights-ledger" => project.rights
    "ip-bible" => project.bible
    "script" => project.script
    "claims-ledger" => project.claims_ledger
    "storyboard" => project.storyboard
    "animatic" => project.animatic
    _ => None
  }
}

///|
fn next_gate(project : ProjectProjection) -> String? {
  for gate in ["G0", "G1", "G2", "G3", "G4", "G5", "G6", "G7"] {
    match project.gates.get(gate) {
      Some(value) if value.status != "passed" => return Some(gate)
      _ => ()
    }
  }
  None
}

///|
fn split_lines(value : String) -> Array[String] {
  value
  .split("\n")
  .filter_map(fn(line) {
    let trimmed = line.trim().to_owned()
    if trimmed == "" {
      None
    } else {
      Some(trimmed)
    }
  })
  .collect()
}

///|
fn split_csv(value : String) -> Array[String] {
  value
  .split(",")
  .filter_map(fn(item) {
    let trimmed = item.trim().to_owned()
    if trimmed == "" {
      None
    } else {
      Some(trimmed)
    }
  })
  .collect()
}
