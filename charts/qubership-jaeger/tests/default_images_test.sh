#!/usr/bin/env bash
#
# Verifies that the images built in this repository default to a release tag, not to a mutable tag such as main.
# The Kind installation in CI overrides these images, so it does not cover the defaults.

set -euo pipefail

chart_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
work_dir="$(mktemp -d)"
rendered_file="${work_dir}/rendered.yaml"
trap 'rm -rf "${work_dir}"' EXIT

# assert_release_tag <image> <count>: the image is rendered <count> times, each time with an X.Y.Z tag.
assert_release_tag() {
    local image="$1" expected="$2" image_re references total released

    # Match the image name literally: a dot in a regular expression matches any character.
    image_re="${image//./\\.}"

    references="$(grep -E "^[[:space:]]*(- )?image:[[:space:]]+\"?${image_re}[:@\"]?" "${rendered_file}" || true)"
    total="$(grep -c . <<<"${references}" || true)"
    released="$(grep -Ec "${image_re}:[0-9]+\.[0-9]+\.[0-9]+(@sha256:[a-f0-9]{64})?\"?[[:space:]]*$" \
        <<<"${references}" || true)"

    if [[ "${total}" -ne "${expected}" || "${released}" -ne "${expected}" ]]; then
        echo "FAIL: expected ${expected} references to ${image} with a release tag, found ${released} of ${total}:" >&2
        echo "${references}" >&2
        exit 1
    fi
}

helm template jaeger "${chart_dir}" \
    --namespace jaeger \
    --set integrationTests.install=true >"${rendered_file}"

# The collector and query pods each run a readiness probe.
assert_release_tag ghcr.io/netcracker/jaeger-readiness-probe 2
assert_release_tag ghcr.io/netcracker/jaeger-integration-tests 1

echo "Default image tests passed."
