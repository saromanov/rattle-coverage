# Review identity ignores display metadata and witness references.
def review_index:
  reduce .findings[] as $f ({};
    ($f | [.rule, .function, (if .function then null else .path end), .clause] | tojson) as $k
    | .[$k] = ((.[$k] // []) + [$f]));
def review_delta($x;$y):
  if $x == null or $y == null or
     $x.repository == null or $y.repository == null or
     $x.producer != $y.producer or $x.base != $y.base or
     $x.repository != $y.repository
  then null
  else
    ($x | review_index) as $old | ($y | review_index) as $new |
    ((($old | keys) + ($new | keys)) | unique) as $keys |
    {new_findings:[
       $keys[] as $k | ($new[$k] // []) as $head | ($old[$k] // []) as $base |
       $head[($base | length):][]],
     resolved_findings:[
       $keys[] as $k | ($old[$k] // []) as $base | ($new[$k] // []) as $head |
       $base[($head | length):][]],
     unmatched_base:0,
     unmatched_head:0}
  end;
def guarantees:
  .proved | if index("total") then (. + ["never_panics"] | unique) else sort end;
def results:
  (.verification // {}).results // {};
def rates:
  .verification as $v |
  if $v != null and $v.inventory == "complete" and $v.verdict == "checked" then
    {functions:(.functions|length),
     proved_postconditions: ([$v.results[] | select(.proved | index("ensures")) |
                              .ensures | length] | add // 0)} +
    (reduce ("ensures","never_panics","total") as $g
      ({}; .[$g] = ([$v.results[] | guarantees | select(index($g))]|length)))
  else null end;
def transitions($x;$y):
  if $x == null or $y == null or $x.control != "passed" or $y.control != "passed" or
     ($x|del(.mutants,.extent)) != ($y|del(.mutants,.extent))
  then null else
    {mode:$y.mode, rejected_to_survived:[
      $y.mutants | to_entries[] | .key as $k | $x.mutants[$k] as $old |
      select(.value.outcome=="survived" and $old.outcome=="rejected" and
        (.value|del(.outcome,.artifact,.triage,.proof_followup)) == ($old|del(.outcome,.artifact,.triage,.proof_followup))) | $k
    ]} end;
def build_key:
  if .build == null then null else .build | del(.revision) end;
# A textual change cannot establish logical weakening or strengthening.
def classify:
  if (.field=="ensures" or .field=="always") and (.removed|length)>0 then "potential_regression"
  elif .field=="requires" and (.added|length)>0 then "potential_regression"
  elif .field=="proved" and (.removed|length)>0 then "proof_loss"
  elif .field=="proved" then "proof_gain"
  elif .field=="ensures" then "postcondition_added"
  elif .field=="always" then "always_added"
  else "precondition_removed" end;
.[0] as $a | .[1] as $b |
if length != 2 or ($a|build_key) != ($b|build_key)
then error("expected two comparable builds") else
{base:($a|rates),head:($b|rates),
 changes:[ (($b|results) | keys[]) as $id |
   ($a|results)[$id] as $x | ($b|results)[$id] as $y |
   select($x != null) |
   ("requires", "ensures",
    (if ($x|has("always")) and ($y|has("always")) then "always" else empty end),
    (if $a.verification.verdict=="checked" and $b.verification.verdict=="checked" then "proved" else empty end)) as $field |
   (if $field=="proved" then ($x|guarantees) else $x[$field] end) as $p |
   (if $field=="proved" then ($y|guarantees) else $y[$field] end) as $q |
   select(($p|sort)!=($q|sort)) |
   {function:$id,field:$field,removed:($p-$q),added:($q-$p)} |
   .classification=classify],
 removed_functions:(if ($a.verification // {}).inventory=="complete" and ($b.verification // {}).inventory=="complete"
   then [($a.functions|keys)-($b.functions|keys) | .[] as $id |
     {function:$id,ensures:($a|results)[$id].ensures}]
   else null end),
 implementation:transitions($a.implementation;$b.implementation),
 review:review_delta($a.review;$b.review),
 contract:transitions($a.contract;$b.contract)} end
