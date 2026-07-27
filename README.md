# LuisLiceaTorres.com Source Code

This is a personal website for writing about things I am interested about.

## NixOS Setup

```bash
# Install dependencies.
nix-shell

# Serve the website.
serve # hugo serve --buildDrafts
```

## To create new posts

```sh
hugo new content/posts/$(date -u +%Y-%m-%d)-<post-name>.md
# or
post <post-name>
```

## Update Hugo

Update the `HUGO_VERSION` variable in `main.yaml`.

## Update Congo theme

```sh
hugo mod get -u
```

## Set git hooks

```sh
git config --local core.hooksPath .githooks/
```
