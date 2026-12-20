# Input: unmodified contract-census --json. Never copy a local absolute path.
def shapes: ["absent","bound","equation","implication","predicate"];
def counts:
  if type!="object" or (keys - shapes | length)>0 or
     any(.[]; type!="number" or .<0 or floor!=.)
  then error("unknown shape or invalid count") else
    . as $row | reduce shapes[] as $s ({}; .[$s]=($row[$s] // 0))
  end;
def aggregate($side):
  reduce .[][$side] as $row ({}; reduce shapes[] as $s (.; .[$s]+=$row[$s])) | counts;
if (.per_example|type)!="object" or (.tree|type)!="string" or
   (.ensures_totals|keys)!=shapes then error("expected contract-census --json") else . end |
(.per_example | with_entries(
  .value |= (
    if keys!=["ensures","requires"] then error("expected both sides") else . end |
    map_values(counts) |
    if (.requires|add)!=(.ensures|add) then error("inconsistent group counts") else . end
  )
)) as $groups |
($groups | aggregate("ensures")) as $ens |
if $ens!=.ensures_totals then error("ensures totals disagree with groups") else . end |
{version:"0.3-draft",kind:"source_census",
 source:{$repository,$revision,$root},
 producer:{name:"Zdgsd/rattle-pm/contract-census",revision:$producer_revision},
 unit:"fn_regex_match", groups:$groups,
 totals:{requires:($groups|aggregate("requires")),ensures:$ens}}
