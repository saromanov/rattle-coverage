def counts: group_by(.) | map({key:.[0],value:length}) | from_entries;
def summarize:
  if . == null then null else
    [.mutants[]] as $rows |
    {outcomes:([$rows[].outcome]|counts),
     survivor_triage:([$rows[]|select(.outcome=="survived")|.triage.classification // "unreviewed"]|counts),
     rejected_followup:([$rows[]|select(.outcome=="rejected")|.proof_followup.result // "unreported"]|counts)}
  end;
{implementation:(.implementation|summarize),contract:(.contract|summarize)}
