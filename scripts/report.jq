($symbols | split("\n") | INDEX(.)) as $known |
def require_symbol($key):
  if $mode == "checked" and ($known | has($key) | not)
  then error("missing theorem symbol: " + $key) else . end;
{version:"0.5", build:{$repository,$revision,crate:$name,$target,features:[],scope:"all",tests:false,toolchain:$tool},
 functions:{}, verification:({producer:"rattle-coverage@0.5",inventory:"complete",verdict:$mode,results:{}}
 + if $mode=="checked" then {artifact:($name+".verdict")} else {} end)} |
reduce (inputs | split("\t")) as [$id,$path,$line,$kind,$value,$label] (.;
  ("Rattle-"+$name+"-contracts."+($id|split("::")[1:]|join("-"))) as $key |
  if $kind=="function" then
    if .functions[$id] then error("duplicate function "+$id) else . end |
    (if $value=="total" then require_symbol($key+"-total_if") elif $value=="never_panics" then require_symbol($key+"-panics_only_if") else . end) |
    .functions[$id]={path:$path,line:($line|tonumber)} |
    .verification.results[$id]={requires:[],ensures:[],always:[],proved:(
      if $mode=="checked" and $value!="" then [$value] else [] end)}
  else
    (if $kind != "always" then
      require_symbol($key+"-"+$kind+"-as-written") |
      if ($label // "") != "" then require_symbol($key+"-"+$kind+"-"+$label) else . end
    else . end) |
    .verification.results[$id][$kind] += [
      if ($label // "") != "" then $label+": "+$value else $value end] |
    if $mode=="checked" and $kind=="ensures" then
      .verification.results[$id].proved |= (["ensures"] + (. - ["ensures"]))
    else . end
  end
) | if .functions=={} then error("no functions found") else . end
