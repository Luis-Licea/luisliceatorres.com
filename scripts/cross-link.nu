#!/usr/bin/env nu

cd (git rev-parse --show-toplevel)

let files = git ls-files -z 'content/posts/wcs/*.md' | split row (char nul) | drop

let indexes = $files | where (basename $it) == _index.md | each {|file|
    let content = open $file
    let title = $content | where type == yaml | first | get attrs.value | from yaml | get title
    return [[file title]; [$file $title]]
} | flatten

let file2title = ($indexes | transpose  -r -d)
# print $indexes
# print $file2title

let arrow = '→'
let rootFile = 'content/posts/wcs/_index.md'
let rootTitle = $file2title | get $rootFile
for file in $files {
    if $file in $indexes.file {
        continue
    }
    let index = (dirname $file)/_index.md
    let root = (dirname (dirname $file))/_index.md
    if $root != $rootFile {
        error make { msg: $"Unexpected root: ($root)" }
    }
    # print $"($file): ($index)"
    let title = $file2title | get $index
    let goBack = $"($arrow) [($rootTitle)] ($arrow) [($title)]"

    let contents = open --raw $file
    if not ($contents | str contains $arrow) {
        let fixedContent = $contents | str replace --regex '(?s)(-{3})(.*?)?(-{3})' $"$0\n\n($goBack)"
        $fixedContent | save $file --force
    } else {
        let fixedContent = $contents | str replace --multiline --regex $"^($arrow).*$" $"($goBack)"
        $fixedContent | save $file --force
    }
}

# Place posts, like positions and handholds, in the correct places.
# Can sequences be auto-generated?


nu ($env.FILE_PWD)/links.nu