///|
test "publication requires rights safety provenance and human approval" {
  let incomplete : @mooncast.DeliveryGate = {
    rights_cleared: true,
    safety_passed: true,
    human_approved: false,
    provenance_complete: true,
  }
  assert_false(@mooncast.publication_ready(Packaged, incomplete))
  assert_true(
    @mooncast.publication_ready(Packaged, {
      ..incomplete,
      human_approved: true,
    }),
  )
}

///|
test "Mooncast manifest validates and all external effects require review" {
  let value = @mooncast.manifest()
  assert_true(@pack.validate_manifest(value).ok)
  assert_false(@pack.has_authority(value, PhysicalEffect))
  assert_true(
    value.tools
    .filter(tool => tool.authority == ExternalEffect)
    .all(tool => tool.review_required),
  )
}

///|
test "workspace catalogue is derived from every manifest tool" {
  let value = @mooncast.manifest()
  let catalog = @mooncast.workspace_node_catalog()
  let additional_builtins = @mooncast.builtin_workspace_catalog().filter(definition => {
    !value.tools.any(tool => tool.id == definition.tool_id)
  })
  assert_eq(
    catalog.length(),
    value.tools.length() + additional_builtins.length(),
  )
  for tool in value.tools {
    assert_true(
      catalog.any(node => {
        node.tool_id == tool.id && node.review_required == tool.review_required
      }),
    )
  }
}

///|
async test "checked-in Mooncast repository is an installable pack" {
  let inspection = @installer.inspect_source(".")
  assert_true(inspection.plan.validation.ok)
  assert_true(inspection.issues.is_empty())
  assert_eq(
    @pack.encode_manifest(inspection.manifest),
    @pack.encode_manifest(@mooncast.manifest()),
  )
}
