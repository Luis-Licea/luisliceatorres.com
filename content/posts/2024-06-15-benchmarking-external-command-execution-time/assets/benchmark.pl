#!/usr/bin/env nix-shell
#! nix-shell -i perl -p nodejs_26 nushell hyperfine bat-extras.prettybat
use strict;
use warnings;
use feature 'say';
use experimental 'for_list'; # Allows `for my ($key, $value) (%hash)`.
use File::Basename;

system qw(hyperfine ./test.bash ./test.pl ./test.nu ./test.mjs ./test.py --export-markdown output.md);

open my $file, ">", "result.md";
my $result = `prettybat output.md`;
print $file $result;
