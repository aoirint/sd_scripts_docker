# Publish Docker images

Use the root `VERSION` file and the Git tags on GitHub to publish Docker images.
To update the bundled sd-scripts version before publishing, follow
[Updating sd-scripts](update-sd-scripts.md) first.

## Prerequisites

- Permission to merge the release change into `main`.

## Set the release version

Set `VERSION` to the version to publish. Stable releases use a SemVer version
without a prerelease suffix. Prereleases use a suffix such as `-rc.1`.

## Merge the release change

Commit the `VERSION` change and merge it into `main`.

## Verify what was published

Open the [Main workflow run](https://github.com/aoirint/sd_scripts_docker/actions/workflows/main.yml) for the resulting
commit. The workflow uses the version and whether `v<VERSION>` already exists:

- A new stable version creates a GitHub Release and publishes the image with
  `v<VERSION>` and `latest` tags.
- A new prerelease creates a prerelease and publishes the `edge` image.
- `0.0.0` or a version whose tag already exists publishes only the `edge` image.

Check the workflow result and the tags expected for the selected version.
