# Socialpranker/rattle-explain exports only the survivors of each run.
# Preserve their run-local IDs and locations without inventing build evidence.
def counts: group_by(.) | map({key:.[0],value:length}) | from_entries;
if any(.crates[]; .mutants.survived != (.survivors|length)) then error("crate count mismatch") else . end |
[.crates[] as $c | $c.survivors[] |
  if .outcome!="survived" or (.id|type)!="string" or .id=="" or (.triage|type)!="object"
  then error("expected labeled survivor with ID") else . end |
  {id,crate:$c.crate,crate_path:$c.path,path,line,public,
   mutant:{function,operator,change,outcome,triage}}] as $records |
if ($records|unique_by(.id)|length)!=($records|length) then error("duplicate mutant ID") else . end |
([ $records[].mutant.triage.classification ] | counts) as $classes |
([ $records[].mutant.triage | .classification+"/"+.reason ] | counts) as $reasons |
if $classes!=.summary.classifications or $reasons!=.summary.reasons or
   .summary.mutants.survived!=($records|length)
then error("inconsistent triage summary") else . end |
{repository,revision,producer,run,method,notes,status,records:$records,
 summary:{classifications:$classes,reasons:$reasons}}
