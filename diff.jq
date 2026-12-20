def guarantees:
  .proved | if index("total") then (. + ["never_panics"] | unique) else sort end;
def rates:
  .verification as $v |
  if $v.inventory == "complete" and $v.verdict == "checked" then
    {functions:(.functions|length)} +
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
        (.value|del(.outcome,.artifact)) == ($old|del(.outcome,.artifact))) | $k
    ]} end;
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
   {function:$id,field:$field,removed:($p-$q),added:($q-$p)}],
 implementation:transitions($a.implementation;$b.implementation),
 contract:transitions($a.contract;$b.contract)} end
