#!/usr/bin/env nu

cd (git rev-parse --show-toplevel)

let files = git ls-files -z 'content/posts/wcs/*.md' | split row (char nul) | drop

for file in $files {
    if (basename $file == '_index') {
        continue
    }
    let dir = dirname $file
}

if $edits {
    error make {
        msg: "Some edits were made. Consider committing them before pushing."
    }
}