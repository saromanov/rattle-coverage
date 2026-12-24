# Only compare findings that identify both a branch and a result component.
def review_index:
  [.findings[] | select(.branch_selector and .result_projection) |
    {key:([.rule, .function, (if .function then null else .path end), .branch_selector, .result_projection] | tojson),
     value:.}] |
  if (unique_by(.key)|length) != length then error("ambiguous review finding identity")
  else from_entries end;
def review_delta($x;$y):
  if $x == null or $y == null or $x.producer != $y.producer or $x.base != $y.base
  then null
  else ($x | review_index) as $old | ($y | review_index) as $new |
    {new_findings:[(($new|keys)-($old|keys))[] | $new[.]],
     resolved_findings:[(($old|keys)-($new|keys))[] | $old[.]],
     unmatched_base:(($x.findings|length)-($old|length)),
     unmatched_head:(($y.findings|length)-($new|length))}
  end;
def guarantees:
  .proved | if index("total") then (. + ["never_panics"] | unique) else sort end;
def rates:
  .verification as $v |
  if $v.inventory == "complete" and $v.verdict == "checked" then
    {functions:(.functions|length),
     proved_postconditions: ([$v.results[] | select(.proved | index("ensures")) |
                              .ensures | length] | add // 0)} +
    (reduce ("ensures","never_panics","total") as $g
      ({}; .[$g] = ([$v.results[] | guarantees | select(index($g))]|length)))
  else null end;
def transitions($x;$y):
  if $x.control != "passed" or $y.control != "passed" or
     ($x|del(.mutants,.extent)) != ($y|del(.mutants,.extent))
  then null else
    {mode:$y.mode, rejected_to_survived:[
      $y.mutants | to_entries[] | .key as $k | $x.mutants[$k] as $old |
      select(.value.outcome=="survived" and $old.outcome=="rejected" and
        (.value|del(.outcome,.artifact,.triage,.proof_followup)) == ($old|del(.outcome,.artifact,.triage,.proof_followup))) | $k
    ]} end;
# A textual change cannot establish logical weakening or strengthening.
def classify:
  if .field=="ensures" and (.removed|length)>0 then "potential_regression"
  elif .field=="requires" and (.added|length)>0 then "potential_regression"
  elif .field=="proved" and (.removed|length)>0 then "proof_loss"
  elif .field=="proved" then "proof_gain"
  elif .field=="ensures" then "postcondition_added"
  else "precondition_removed" end;
.[0] as $a | .[1] as $b |
if length != 2 or ($a.build|del(.revision)) != ($b.build|del(.revision))
then error("expected two comparable builds") else
{base:($a|rates),head:($b|rates),
 changes:[ $b.verification.results // {} | keys[] as $id |
   $a.verification.results[$id] as $x | $b.verification.results[$id] as $y |
   select($x != null) |
   (if $a.verification.verdict=="checked" and $b.verification.verdict=="checked"
    then ["requires","ensures","proved"] else ["requires","ensures"] end)[] as $field |
   (if $field=="proved" then ($x|guarantees) else $x[$field] end) as $p |
   (if $field=="proved" then ($y|guarantees) else $y[$field] end) as $q |
   select(($p|sort)!=($q|sort)) |
   {function:$id,field:$field,removed:($p-$q),added:($q-$p)} |
   .classification=classify],
 removed_functions:(if $a.verification.inventory=="complete" and $b.verification.inventory=="complete"
   then [($a.functions|keys)-($b.functions|keys) | .[] as $id |
     {function:$id,ensures:$a.verification.results[$id].ensures}]
   else null end),
 implementation:transitions($a.implementation;$b.implementation),
 review:review_delta($a.review;$b.review),
 contract:transitions($a.contract;$b.contract)} end
