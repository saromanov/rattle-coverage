# Accept a deliberately narrow subset of file modules. Fail on ambiguous syntax.
BEGIN { OFS="\t"; prefix[ARGV[1]]=crate }
function fail(reason) { print FILENAME ":" FNR ": " reason > "/dev/stderr"; exit 1 }
function emit(kind,value) { print id,dir FILENAME,line,kind,value }
{
    raw=$0
    gsub(/"([^"\\]|\\.)*"/, "\"\"", raw)
    sub(/\/\/.*/, "", raw)
    gsub(/[ \t]+/," ",raw)
    check=raw
    gsub(/""/, "", check)
    sub(/^[ \t]+/, "", raw)
    sub(/[ \t]+$/, "", raw)
    if (!length(raw)) next
    if (testmod) {
        if (raw !~ /^(pub )?mod [A-Za-z0-9_]+;$/) fail("expected test module")
        testmod=0
        next
    }
    if (!depth && !pending && !flag && raw=="#[cfg(test)]") { testmod=1; next }
    if (check ~ /"|\/\*|#\[cfg/ || raw ~ /r#*"/) fail("unsupported syntax")
    if (!depth && !pending && !flag && raw=="#![targets(\"\")]") next
    if (clause || (pending && match(raw,/^(requires|ensures|always)([ \t]+[A-Za-z_][A-Za-z_0-9]*)?[ \t]*\{/,m))) {
        if (!clause) {
            clause=m[1]
            label=m[2]
            sub(/^[ \t]+/,"",label)
            raw=substr(raw,RLENGTH+1)
            value=""
        }
        closed=sub(/\}$/,"",raw)
        if (raw ~ /[{}"]/) fail("unsupported contract")
        sub(/^ /,"",raw)
        sub(/ $/,"",raw)
        if (raw!="") value=value (value!="" ? " " : "") raw
        if (closed) {
            if (value=="") fail("empty contract")
            key=(label!="" ? label ": " : "") value
            if (seen[id,clause,key]++) fail("duplicate clause")
            if (label!="" && labels[id,clause,label]++) fail("duplicate clause name")
            print id,dir FILENAME,line,clause,value,label
            clause=""
        }
        next
    }
    if (raw ~ /^#\[derive\(.*\)\]$/) next
    if (depth == 0) {
        if (flag && raw !~ /^(pub(\([^)]*\))? )?fn /) fail("expected fn after attribute")
        if (raw ~ /[};][ \t]*(pub[ \t]+)?fn[ \t]/) fail("multiple items per line")
        if (match(raw,/^(pub )?mod ([A-Za-z0-9_]+);$/,m)) {
            path="src/" m[2] ".rt"
            if (FILENAME!=ARGV[1] || path in prefix) fail("unsupported module layout")
            prefix[path]=crate "::" m[2]
            ARGV[ARGC++]=path
            next
        }
        if (raw ~ /^#\[(total|never_panics)\]$/) {
            flag=substr(raw,3,length(raw)-3)
            next
        }
        if (match(raw,/^(pub(\([^)]*\))? )?fn +([a-zA-Z_][a-zA-Z_0-9]*)[(<]/,m)) {
            if (pending || raw ~ /(ensures|requires)( +[A-Za-z_0-9]+)? *\{/ ||
                raw ~ /[ \t]always([ \t]+[A-Za-z_0-9]+)?[ \t]*\{/) fail("put contract clauses on separate lines")
            id=prefix[FILENAME] "::" m[3]
            line=FNR
            emit("function",flag)
            flag=""
            pending=1
        } else if (pending && raw !~ /^\{/) fail("unsupported signature or contract")
        else if (raw ~ /(^| )(mod|impl|trait|fn) |! *[({]|^#\[/) fail("unsupported item")
        else if (flag) fail("attribute must immediately precede fn")
    }
    if (depth && raw ~ /(^| )fn /) fail("nested function")
    if (raw ~ /\{/) pending=0
    depth+=gsub(/\{/,"",raw)-gsub(/\}/,"",raw)
    if (depth<0) fail("unbalanced braces")
}
ENDFILE { if (pending || depth || flag || testmod) fail("incomplete item") }
