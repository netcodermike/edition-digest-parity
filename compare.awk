BEGIN { FS = OFS = "\t" }

{
    sub(/\r$/, "")
    line[edition]++
    if (line[edition] == 1) {
        if ($0 != "sha256\tpath") {
            print FILENAME ": expected sha256 and path columns" > "/dev/stderr"
            bad = 1
        }
        next
    }

    if (NF != 2 || length($1) != 64 || $1 !~ /^[[:xdigit:]]+$/ ||
        $2 == "" || $2 ~ /[[:cntrl:]]/ || $2 ~ /^\// || $2 ~ /(^|\/)\.\.?($|\/)/ ||
        $2 ~ /\/\// || $2 ~ /\/$/ || $2 ~ /[\\:]/ || ((edition, $2) in digests)) {
        print FILENAME ": invalid digest or path on line " FNR > "/dev/stderr"
        bad = 1
        next
    }

    digests[edition, $2] = tolower($1)
    if (edition == "previous") previous[$2] = tolower($1)
    else current[$2] = tolower($1)
}

END {
    if (bad) exit 2
    if (!line["previous"] || !line["current"]) {
        print "Both manifests require a header." > "/dev/stderr"
        exit 2
    }

    for (path in previous) {
        if (path in current) {
            if (previous[path] != current[path]) print "changed", path, path
            else if (!changes_only) print "unchanged", path, path
        } else {
            removed_count[previous[path]]++
            removed_path[previous[path]] = path
        }
    }
    for (path in current) {
        if (!(path in previous)) {
            added_count[current[path]]++
            added_path[current[path]] = path
        }
    }
    for (path in previous) {
        if (path in current) continue
        digest = previous[path]
        if (removed_count[digest] == 1 && added_count[digest] == 1) {
            print "same digest, new path", path, added_path[digest]
            matched[digest] = 1
        } else {
            print "removed", path, ""
        }
    }
    for (path in current) {
        if (!(path in previous) && !matched[current[path]]) print "added", "", path
    }
}
