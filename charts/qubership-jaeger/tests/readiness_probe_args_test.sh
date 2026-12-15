#!/usr/bin/env bash
#
# Verifies the -retryDelay argument that the chart generates for the readiness probe.
# * OpenSearch with the default image: -retryDelay=0, so that non-200 responses are retried at once.
# * OpenSearch with readinessProbe.image: no -retryDelay, because images before 0.29.0 reject the flag.
# * Cassandra: no -retryDelay, so the probe keeps its default delay.

set -euo pipefail

chart_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

# retry_delay_args <deployment> [helm args...] prints the -retryDelay arguments of the deployment.
retry_delay_args() {
    local deployment="$1"
    shift
    helm template jaeger "${chart_dir}" \
        --namespace jaeger \
        --show-only "templates/${deployment}/deployment.yaml" \
        "$@" | grep -E '^[[:space:]]*- "-retryDelay' || true
}

opensearch=(
    --set jaeger.storage.type=elasticsearch
    --set elasticsearch.client.url=elasticsearch.example.svc:9200
    --set elasticsearch.client.username=admin
    --set elasticsearch.client.password=admin
)

for deployment in collector query; do
    args="$(retry_delay_args "${deployment}" "${opensearch[@]}")"
    [[ "$(echo "${args}" | tr -d '[:space:]')" == '-"-retryDelay=0"' ]] ||
        fail "${deployment}: expected -retryDelay=0 for OpenSearch with the default image, got: ${args:-nothing}"

    args="$(retry_delay_args "${deployment}" "${opensearch[@]}" \
        --set readinessProbe.image=ghcr.io/netcracker/jaeger-readiness-probe:main)"
    [[ -z "${args}" ]] || fail "${deployment}: expected no -retryDelay with readinessProbe.image, got: ${args}"

    args="$(retry_delay_args "${deployment}" --set jaeger.storage.type=cassandra)"
    [[ -z "${args}" ]] || fail "${deployment}: expected no -retryDelay for Cassandra, got: ${args}"
done

echo "Readiness probe argument tests passed."
