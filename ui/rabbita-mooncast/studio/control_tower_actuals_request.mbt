///|
/// Match the native derived DTO: absent options are omitted, present values
/// are bare scalars. Invalid text must never become invented zero evidence.
fn control_tower_actuals_body(
  model : Model,
  project_revision : Int32,
  actuals_version : Int32?,
  actuals_digest : String?,
) -> Result[Json, String] {
  let form = model.control_tower_actuals_form
  let fields : Map[String, Json] = {
    "command_id": Json(
      "tower-actuals-" + (model.command_sequence + 1).to_string(),
    ),
    "expected_project_revision": Json(project_revision),
    "provider_cost_reconciled": Json(form.provider_cost_reconciled),
    "evidence_refs": Json(split_lines(form.evidence_refs)),
    "actor": Json(model.operator.actor),
    "actor_role": Json(model.operator.role),
    "observed_at": Json(model.operator.recorded_at),
    "human_confirmed": Json(model.operator.human_confirmed),
  }
  match actuals_version {
    Some(value) => fields["expected_actuals_version"] = Json(value)
    None => ()
  }
  match actuals_digest {
    Some(value) => fields["expected_actuals_digest"] = Json(value)
    None => ()
  }
  for
    (key, text) in [
      ("provider_cost_confirmed_cny", form.provider_cost_confirmed_cny),
      ("labor_cost_cny", form.labor_cost_cny),
      ("other_cost_cny", form.other_cost_cny),
      ("recognized_revenue_cny", form.recognized_revenue_cny),
      ("founder_hours", form.founder_hours),
      ("completed_labor_hours", form.completed_labor_hours),
    ] {
    if text.trim() == "" {
      continue
    }
    let number = @string.parse_double(text.trim()) catch {
      _ =>
        return Err(
          key + ": enter a finite nonnegative number or leave it blank.",
        )
    }
    if !(number >= 0.0 && number <= 1.7976931348623157e308) {
      return Err(key + ": enter a finite nonnegative number or leave it blank.")
    }
    fields[key] = Json(number)
  }
  if form.forecast_completion_date.trim() != "" {
    fields["forecast_completion_date"] = Json(form.forecast_completion_date)
  }
  Ok(Json::object(fields))
}
