#!/usr/bin/env nu

cd (git rev-parse --show-toplevel)

let files = git ls-files -z 'content/posts/wcs/*.md' | split row (char nul) | drop


# let files = $rawFiles | each {|file| open $file}

mut file2title = {}
mut title2file = {}
mut file2hasDefinition = {}
for file in $files {
    # print $file
    let entries = open $file
    let title = $entries | get 0.attrs.value | from yaml | get title
    if ($title in $file2title) {
        error make { msg: $"Duplicate title found: ($title)" }
    }

    $file2title = ($file2title | upsert $file $title)
    $title2file = ($title2file | upsert $title $file)
    $file2hasDefinition = ($file2hasDefinition | upsert $file ($entries | where type == definition or type == footnote | is-not-empty))
}

# def checkMatter [file: string] {
#     let matter = open $file | get 0.attrs.value | from yaml
#     let hasTitle = $matter.title | is-not-empty
#     let hasDate = $matter.date | is-not-empty
#     let hasTags = $matter.tags | is-not-empty
#     let hasCategories = $matter.tags | is-not-empty
#     # let hasRhythm = $matter.params?.rhythm | is-not-empty
#     if not $hasTitle or not $hasDate or not $hasTags or not $hasCategories {
#         error make {
#             msg: $file
#         }
#     }
# }

# Check that if post titles appear in other posts.
# Cross-link urls found in all posts, for example sugar-push-to-closed -> and closed -> sugar-push-to-closed.
# Remove possible duplicated posts.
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
        $deadLinkFiles = ($deadLinkFiles | upsert $file $links)
    } catch {|error|
        print $file
        print (open --raw $file)
        exit 1
    }
}

print $deadLinkFiles
for deadLinkFile in ($deadLinkFiles | columns) {
    let deadLinks = $deadLinkFiles | get $deadLinkFile
    # print ""
    # print $deadLinkFile
    # print $deadLinks
    mut addNewLine = not ($file2hasDefinition | get $deadLinkFile)
    for deadLink in $deadLinks {
        let title = $deadLink | str substring 1..-2
        if not ($title in $title2file) {
            # print $"($deadLinkFile): [($title)] not found"
            continue;
        }
        let file = $title2file | get $title
        # print $deadLinkFile
        # let path = $deadLinkFile | path relative-to $file
        mut path = realpath $file --relative-to (dirname $deadLinkFile)
        # mut path = realpath $deadLinkFile --relative-to $file
        # $path = $path | str substring 0..-4 | str replace --all ' ' '%20'
        $path = $path | str replace --all ' ' '%20'
        # print $path
        if $addNewLine {
            "\n" | save --append $deadLinkFile
            $addNewLine = false;
        }
        $"($deadLink): ($path)\n" | save --append $deadLinkFile
    }
}
