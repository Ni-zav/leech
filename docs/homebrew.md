# Publish a Homebrew cask

This is a maintainer workflow for Apple Silicon Macs running macOS 15 or later. The token is `leech-disk` because Homebrew already distributes a different app as `leech`.

1. Prepare a signed `dist/Leech.app` containing `Contents/MacOS/Leech`. Set the bundle short version to a new three-part number, such as `0.1.0`, before signing. For public distribution use Developer ID signing, notarize the app and staple the ticket. An ad hoc signature can pass local verification and still be rejected by Gatekeeper.
2. Run `./scripts/homebrew-release.sh` from the source checkout. Forks can pass their own GitHub repository as `owner/repo`. The script prepares a ZIP containing the app and license, then generates a cask with the archive's SHA-256. It does not publish anything.
3. Attach that exact ZIP to the corresponding GitHub release, for example `v0.1.0`. Repacking the app changes the checksum.
4. Commit `dist/Casks/leech-disk.rb` as `Casks/leech-disk.rb` in the publisher's public `homebrew-tap` repository. See the [Homebrew tap guide](https://docs.brew.sh/How-to-Create-and-Maintain-a-Tap).
5. On a clean Mac, replace `OWNER` below with the publisher's GitHub login and verify the download, app launch and CLI before announcing the release.

```sh
brew install --cask OWNER/tap/leech-disk
open -a "Leech Disk"
leech "$HOME/Documents" --time
```

The cask installs **Leech Disk.app** and links the `leech` command. Check for older manual installations with `which -a leech`. For later releases, repeat the workflow with a new version and update the tap. Users can then run `brew upgrade --cask OWNER/tap/leech-disk`.
