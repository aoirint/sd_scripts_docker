# sd-scripts-docker

Dockerfile for [kohya-ss/sd-scripts](https://github.com/kohya-ss/sd-scripts).

## Documentation

- [Run sd-scripts tasks in Docker](docs/guides/run-sd-scripts.md)
- [Documentation index](docs/README.md)

## License

This repository's Dockerfile, documentation, and project-specific files are
licensed under the MIT License. See [LICENSE](LICENSE).

The published Docker image bundles
[kohya-ss/sd-scripts](https://github.com/kohya-ss/sd-scripts) at the commit
specified by `SD_SCRIPTS_VERSION` in the Dockerfile. sd-scripts is primarily
licensed under the Apache License 2.0, with some portions under separate license
terms. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and the upstream
license information for details.

The image also uses the
[NVIDIA CUDA container image](https://hub.docker.com/r/nvidia/cuda) specified by
`CUDA_RUNTIME_IMAGE` in the Dockerfile. Its container license is included at
`/NGC-DL-CONTAINER-LICENSE` in the published image. See
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and the
NVIDIA Deep Learning Container License:
<https://developer.download.nvidia.com/licenses/NVIDIA_Deep_Learning_Container_License.pdf>.
