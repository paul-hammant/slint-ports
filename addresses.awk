# Finds, in the C that aetherc makes, strings compared by where they are and not by what is
# in them, which GAPS.md tells of: a comparison with a literal's address, and a string field
# of a constant table that is compared, or put in an int.
/^(typedef )?struct [A-Za-z_0-9]+ \{/ { for (i = 1; i <= NF; i++) if ($i == "struct") of = $(i + 1); next }
of != "" && /const char\* [a-z_A-Z0-9]+;/ { f = $0; sub(/.*const char\* /, "", f); sub(/;.*/, "", f); text[of "." f] = 1; next }
of != "" && /^\}/ { of = ""; next }
/^static const [A-Za-z_0-9]+ ae_const_[A-Za-z_0-9]+\[/ { name = $4; sub(/\[.*/, "", name); kind[name] = $3; next }
/[!=]= \(\(const char\*\)&_ae_slit/ { print where ": " $0; bad = 1; next }
/^#line/ { where = $3 ":" $2; next }
/ae_const_[A-Za-z_0-9]+\[.*\]\.[a-z_A-Z0-9]+( [!=]=|;)/ {
    if ($0 !~ /^ *int [a-z_0-9]+ = ae_const_/ && $0 !~ /\]\.[a-z_A-Z0-9]+ [!=]= /) next
    name = $0; sub(/.*ae_const_/, "ae_const_", name); sub(/\[.*/, "", name)
    f = $0; sub(/.*\]\./, "", f); sub(/[^a-z_A-Z0-9].*/, "", f)
    if (text[kind[name] "." f]) { print where ": " $0; bad = 1 }
}
END { exit bad }
