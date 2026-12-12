///|
test "notes on the second B have their own position, version and decision" {
 let d=CutRoom::new().draft.append(7000,8000).append(0,500).append(7000,8000)
 let first:CutVersion={draft:d,url:"wide",shape:"wide",accepted:true,notes:[]}
 let next=first.annotate(1500,"Check this name")
 assert_eq(next.notes[0].occurrence,3)
 assert_eq(next.notes[0].source_ms,7000)
 assert_false(next.accepted)
 assert_true(first.accepted)
 assert_true(first.notes.is_empty())
}
