#!/usr/bin/env nu

cd (git rev-parse --show-toplevel)

let files = git ls-files -z 'content/posts/wcs/*.md' | split row (char nul) | drop


# let files = $rawFiles | each {|file| open $file}

mut file2title = {}
mut title2file = {}
mut file2hasDefinition = {}
mut file2Definition = {}
for file in $files {
    # print $file
    let entries = open $file
    let title = $entries | get 0.attrs.value | from yaml | get title
    if ($title in $file2title) {
        error make { msg: $"Duplicate title found: ($title)" }
    }

    $file2title = ($file2title | upsert $file $title)
    $title2file = ($title2file | upsert $title $file)

    # Add a newline if a definition is not found last.
    let hasDefLast = ($entries | where type == definition or type == footnote | last | default {type: 'none'} | get type) == definition

    $file2hasDefinition = ($file2hasDefinition | upsert $file $hasDefLast)
    $file2Definition = ($file2Definition | upsert $file ($entries | where type == definition))
}

# Place posts, like positions and handholds, in the correct places.
# Use spaces in filenames
# Can sequences be auto-generated?
# Replace all [] matches with titles!
def findDeadLinks [content: any] {
    mut strings = []
    for entry in $content {
        # TODO: Remove h2 and h4 from the list
        if $entry.type in [yaml code definition link_ref html h2 h4 footnote footnoteref emphasis link] {
            continue;
        }
        if $entry.type == text {
            $strings = ($strings | append $entry.attrs.value)
            continue;
        }
        if $entry.type == list {
            for child in $entry.children {
                $strings = ($strings | append (findDeadLinks $child))
            }
            continue;
        }
        print $entry
        print $entry.attrs
        print $entry.children.0.attrs
        error make {
            msg: $"Unknown type ($entry)"
        }
    }
    return ($strings | parse --regex '(\[\w.+?\])' | get capture0);
}

mut deadLinkFiles = {}
for file in $files {
    try {
        let links = findDeadLinks (open $file)
        if ($links | is-empty) {
            continue;
        }
        $deadLinkFiles = ($deadLinkFiles | upsert $file ($links | uniq))
    } catch {|error|
        print $file
        print (open --raw $file)
        exit 1
    }
}
def getRelativePath [fromFile: string, toFile: string] {
    mut path = realpath $fromFile --relative-to (dirname $toFile)
    $path = $path | str replace --all ' ' '%20'
    return $path
}

mut edits = false;
# print $deadLinkFiles
for deadLinkFile in ($deadLinkFiles | columns) {
    let deadLinks = $deadLinkFiles | get $deadLinkFile
    print "" $deadLinkFile ($deadLinks | table)
    mut addNewLine = not ($file2hasDefinition | get $deadLinkFile)
    for deadLink in $deadLinks {
        let title = $deadLink | str substring 1..-2
        if not ($title in $title2file) {
            # print $"($deadLinkFile): [($title)] not found"
            continue;
        }
        let file = $title2file | get $title
        # print $deadLinkFile
        let path = getRelativePath $file $deadLinkFile
        # print $path
        if $addNewLine {
            "\n" | save --append $deadLinkFile
            $addNewLine = false;
        }
        $"($deadLink): ($path)\n" | save --append $deadLinkFile
        $edits = true;
    }
}


for file in ($file2Definition | columns) {
    let definitions = $file2Definition | get $file
    if ($definitions | is-empty) {
        continue
    }
    print $file
    for definition in $definitions {
        # print $definition.attrs
        if $definition.attrs.label in $title2file {
            let file2 = ($title2file | get $definition.attrs.label)
            # print 'files: ' $file $file2
            let path = getRelativePath $file2 $file
            # print $path
            if $path != $definition.attrs.url {
                let currentDef = $"[($definition.attrs.label)]: ($definition.attrs.url)"
                let expectedDef = $"[($definition.attrs.label)]: ($path)"
                print $"($file) saw ($currentDef), expected ($expectedDef)"
                let correctedText = open --raw $file | str replace $currentDef $expectedDef
                $correctedText | save --force $file
                $edits = true;
            }
        }
    }
}

if $edits {
    error make {
        msg: "Some edits were made. Consider committing them before pushing."
    }
}