# Readiness Probe

## Parameters

Probe is installed in Kubernetes as a sidecar for extending its probe.

<!-- markdownlint-disable line-length -->
| Parameter             | Type   | Mandatory | Default value          | Description                                                                                   |
|-----------------------|--------| --------- | ---------------------- | --------------------------------------------------------------------------------------------- |
| `namespace`           | String | False     | `tracing`              | The name of the namespace for deploying liveness probe                                        |
| `host`                | String | True      | `-`                    | The host address (`protocol://host:port`) for checking liveness probe                         |
| `port`                | Int    | False     | `-`                    | The port (`protocol://host:port`) for checking liveness probe                                 |
| `authSecretName`      | String | True      | `-`                    | The name of the secret with username and password fields for authorization to access endpoint |
| `caPath`              | String | False     | `-`                    | The path for ca-cert.pem file                                                                 |
| `crtPath`             | String | False     | `-`                    | The path for client-cert.pem file                                                             |
| `keyPath`             | String | False     | `-`                    | The path for client-key.pem file                                                              |
| `tlsEnabled`          | String | False     | `-`                    | Enabling TLS for connection to the storage                                                    |
| `insecureSkipVerify`  | String | False     | `-`                    | Disabling host verification for TLS                                                           |
| `retries`             | Int    | False     | `3`                    | The number of non-200 OpenSearch responses that count as one failed attempt                   |
| `errors`              | Int    | False     | `3`                    | The number of failed attempts after which one check reports the storage as unhealthy          |
| `timeout`             | Int    | False     | `5`                    | Seconds to connect to Cassandra or to wait for one OpenSearch attempt, `0` for no limit       |
| `queryTimeout`        | Int    | False     | `0`                    | Seconds after which one Cassandra test query fails, `0` to use `timeout`                      |
| `retryDelay`          | Int    | False     | `5`                    | The number of seconds between two attempts of one check                                       |
| `storage`             | String | False     | `cassandra`            | The type of storage in the endpoint, possible values: `cassandra`, `opensearch`               |
| `servicePort`         | Int    | False     | `8080`                 | The port for running liveness-probe container                                                 |
| `shutdownTimeout`     | Int    | False     | `5`                    | The number of seconds for graceful shutdown before connections are cancelled                  |
| `datacenter`          | String | False     | `datacenter1`          | Data center for the Cassandra database                                                        |
| `keyspace`            | String | False     | `jaeger`               | Keyspace for the Cassandra database                                                           |
| `testtable`           | String | False     | `service_names`        | Table name for getting test data from the Cassandra database                                  |
<!-- markdownlint-enable line-length -->

Example:

```shell
/app/probe -storage=opensearch -host=http://opensearch.opensearch.svc:9200 -authSecretName=auth-secret
```

## Cassandra timeouts

`-timeout` limits the connection to Cassandra. The test query limit depends on `-queryTimeout`:

* Without `-queryTimeout`, `-timeout` limits the whole query, and `-timeout=0` sets no limit. The Cassandra driver
  also limits each request of the query to 11 seconds. This is the behavior of probe `0.29.0`, so an upgrade from
  it needs no changes.
* With `-queryTimeout`, the query limit is exactly that number of seconds, also above 11. The driver limit grows
  with it.

Session setup requests use the Cassandra driver limit of 11 seconds, or `-queryTimeout` if it is longer.

Probe images up to and including `0.29.0` do not support `-queryTimeout` and exit with
`flag provided but not defined: -queryTimeout`. In `0.28.0` and earlier, `-timeout` limits only the connection,
and only the driver limits the query. To get close to that behavior after an upgrade, set `-queryTimeout=11`.

## HWE and Limits

Probe is installed in Kubernetes as a sidecar container in the pod.

It requires:

* CPU: till 50 millicores
* RAM: till 64 MiB

But usually will use much much less

## Command line arguments

The entrypoint of is `/app/probe`.
