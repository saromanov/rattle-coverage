# Accept a deliberately narrow subset of file modules. Fail on ambiguous syntax.
BEGIN { OFS="\t"; prefix[ARGV[1]]=crate }
function fail(reason) { print FILENAME ":" FNR ": " reason > "/dev/stderr"; exit 1 }
function emit(kind,value) { print id,FILENAME,line,kind,value }
{
    raw=$0
    gsub(/"([^"\\]|\\.)*"/, "\"\"", raw)
    sub(/\/\/.*/, "", raw)
    check=raw
    gsub(/""/, "", check)
    if (check ~ /"|\/\*|#\[cfg/ || raw ~ /r#*"/) fail("unsupported syntax")
    sub(/^[ \t]+/, "", raw)
    sub(/[ \t]+$/, "", raw)
    if (!length(raw)) next
    if (raw ~ /^#\[derive\(.*\)\]$/) next
    if (depth == 0) {
        if (flag && raw !~ /^(pub(\([^)]*\))? )?fn /) fail("expected fn after attribute")
        if (raw ~ /[};][ \t]*(pub[ \t]+)?fn[ \t]/) fail("multiple items per line")
        if (match(raw,/^(pub )?mod ([A-Za-z0-9_]+);$/,m)) {
            path="src/" m[2] ".rt"
            if (FILENAME!="src/main.rt" || path in prefix) fail("unsupported module layout")
            prefix[path]=crate "::" m[2]
            ARGV[ARGC++]=path
            next
        }
        if (raw ~ /^#\[(total|never_panics)\]$/) {
            flag=substr(raw,3,length(raw)-3)
            next
        }
        if (match(raw,/^(pub(\([^)]*\))? )?fn +([a-zA-Z_][a-zA-Z_0-9]*)[(<]/,m)) {
            if (pending || raw ~ /(ensures|requires) *\{/) fail("put contract clauses on separate lines")
            id=prefix[FILENAME] "::" m[3]
            line=FNR
            emit("function",flag)
            flag=""
            pending=1
        } else if (pending && match(raw,/^(requires|ensures) *\{ *([^{}]+)\}$/,m)) {
            value=m[2]
            sub(/ +$/, "", value)
            if (raw ~ /"/ || !length(value)) fail("unsupported contract")
            gsub(/\t/," ",value)
            emit(m[1],value)
            next
        } else if (pending && raw !~ /^\{/) fail("unsupported signature or contract")
        else if (raw ~ /(^| )(mod|impl|trait|fn) |! *[({]|^#\[/) fail("unsupported item")
        else if (flag) fail("attribute must immediately precede fn")
    }
    if (depth && raw ~ /(^| )fn /) fail("nested function")
    if (raw ~ /\{/) pending=0
    depth+=gsub(/\{/,"",raw)-gsub(/\}/,"",raw)
    if (depth<0) fail("unbalanced braces")
}
ENDFILE { if (pending || depth || flag) fail("incomplete item") }
