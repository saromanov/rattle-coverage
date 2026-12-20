. as $r |
if any((.verification.results // {} | keys[]), (.implementation.mutants[]?, .contract.mutants[]?, .review.findings[]? | .function // empty); . as $id | $r.functions | has($id) | not)
then error("unknown function")
elif .verification.inventory == "complete" and (.functions|keys) != (.verification.results|keys)
then error("incomplete verification inventory")
elif any(.implementation,.contract; .mode == "checked" and any(.mutants[]; .outcome == "survived" and (.artifact | not)))
then error("missing mutant verdict")
else true end
