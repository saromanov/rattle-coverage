. as $r |
if (.functions != null) and any(
    (.verification.results // {} | keys[]),
    (.implementation.mutants[]?, .contract.mutants[]?, .review.findings[]? | .function // empty);
    . as $id | $r.functions | has($id) | not)
then error("unknown function")
elif (.verification != null) and .verification.inventory == "complete" and
  ((.functions // {})|keys) != (.verification.results|keys)
then error("incomplete verification inventory")
elif any(.implementation,.contract; .mode == "checked" and any(.mutants[]; .outcome == "survived" and (.artifact | not)))
then error("missing mutant verdict")
elif any(.implementation.mutants[]?, .contract.mutants[]?;
  has("proof_followup") and .outcome != "rejected")
then error("invalid mutation metadata")
elif any(.replay.rules[]?; .changed > .reached or .reached > .cases)
then error("expected changed <= reached <= cases for each replay rule")
elif .build != null and .review != null and
  ((.review.repository != .build.repository) or (.review.head != .build.revision))
then error("review subject mismatch")
else true end
