# Libpostal REST

A RESTful API wrapper for [libpostal](https://github.com/openvenues/libpostal), a C library for parsing and normalizing street addresses around the world.

> **Fork Notice**: This project is a fork of [johnlonganecker/libpostal-rest](https://github.com/johnlonganecker/libpostal-rest) with additional features and maintenance updates.

## ✨ New Features (Fork Enhancements)

- **Batch Processing** – Process multiple addresses in a single API call.
- **Updated Dependencies** – Brought up to date with newer Go and library versions.
- **Parser Options** – Specify optional `language` and `country` hints for improved parsing accuracy.
- **Docker Support** – Prebuilt images and Docker Compose setup for easy deployment.

## 🐳 Docker (Quick Start)

The easiest way to run the service is using the prebuilt Docker image.

### Run with Prebuilt Image

You need to mount a volume containing the `libpostal` data files.

```bash
docker run -p 8080:8080 -v ./data:/data rezaq/libpostal-rest:alpine
```

or for Senzing model: 

```bash
docker run -p 8080:8080 -e MODEL=senzing -v ./data:/data rezaq/libpostal-rest:alpine
```

### Run with Docker Compose

For development or building from source, use Docker Compose.

1. Clone the repository.
2. Set the `LIBPOSTAL_DATA` environment variable (or rely on the default `./data`).
3. Run the service.

```bash
# Option 1: Default (looks for ./data)
docker compose up --build

# Option 2: Custom data path
LIBPOSTAL_DATA=/path/to/your/libpostal/data docker-compose up --build
```

## Prerequisites

- Go 1.23+
- [libpostal](https://github.com/openvenues/libpostal) C library installed

## Build & Run

Build the binary and run:

```bash
# Build
go build -o libpostal-rest .

# Run
./libpostal-rest
```

Run directly without building:

```bash
go run .
```

Examples with environment variables:

```bash
export LISTEN_HOST=0.0.0.0
export LISTEN_PORT=8080
export LOG_LEVEL=info

# build + run
go build -o libpostal-rest .
./libpostal-rest

# or run directly
LISTEN_HOST=0.0.0.0 LISTEN_PORT=8080 LOG_LEVEL=info go run .
```

## API Endpoints

| Method | Endpoint              | Description                       |
|--------|------------------------|-----------------------------------|
| GET    | /health               | Health check                      |
| POST   | /parser               | Parse single address              |
| POST   | /parser/batch         | Parse multiple addresses          |
| POST   | /expand               | Expand/normalize single address   |
| POST   | /expand/batch         | Expand multiple addresses         |
| POST   | /expandparser         | Expand and parse single address   |
| POST   | /expandparser/batch   | Expand and parse multiple addresses |

## Configuration

| Variable           | Description                                             | Default   |
|--------------------|---------------------------------------------------------|-----------|
| LISTEN_HOST        | Hostname or IP to bind                                  | `0.0.0.0` |
| LISTEN_PORT        | Port the server listens on                              | `8080`    |
| LOG_LEVEL          | Global log level (`debug`, `info`, `warn`, `error`, `fatal`, `panic`) | `info`    |
| LOG_STRUCTURED     | If `true`, output structured JSON logs                  | `false`   |
| PROMETHEUS_ENABLED | Enable Prometheus metrics endpoint                      | `false`   |
| PROMETHEUS_PORT    | Port for Prometheus metrics                             | `9090`    |

---

## API Usage

### Parse Address `POST /parser`

Parse an address into labeled components.

```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '{"query":"100 main st buffalo ny"}' \
  http://localhost:8080/parser
```

**With language/country hints:**

```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '{"query":"100 main st buffalo ny","language":"en","country":"us"}' \
  http://localhost:8080/parser
```

**Response:**

```json
[
  { "label": "house_number", "value": "100" },
  { "label": "road", "value": "main st" },
  { "label": "city", "value": "buffalo" },
  { "label": "state", "value": "ny" }
]
```

### Expand Address `POST /expand`

Normalize and expand an address into possible variations.

```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '{"query":"100 main st buffalo ny"}' \
  http://localhost:8080/expand
```

**With language option:**

```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '{"query":"100 main st buffalo ny","langs":["en"]}' \
  http://localhost:8080/expand
```

**Response:**

```json
[
  "100 main saint buffalo ny",
  "100 main saint buffalo new york",
  "100 main street buffalo ny",
  "100 main street buffalo new york"
]
```

### Expand and Parse `POST /expandparser`

```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '{"query":"100 main st buffalo ny"}' \
  http://localhost:8080/expandparser
```

**Response:**

```json
[
  {
    "data": "100 main st buffalo ny",
    "parsed": [
      { "label": "house_number", "value": "100" },
      { "label": "road", "value": "main st" },
      { "label": "city", "value": "buffalo" },
      { "label": "state", "value": "ny" }
    ],
    "type": "query"
  },
  {
    "data": "100 main saint buffalo ny",
    "parsed": [
      { "label": "house_number", "value": "100" },
      { "label": "road", "value": "main" },
      { "label": "city", "value": "saint buffalo" },
      { "label": "state", "value": "ny" }
    ],
    "type": "expansion"
  },
  {
    "data": "100 main saint buffalo new york",
    "parsed": [
      { "label": "house_number", "value": "100" },
      { "label": "road", "value": "main" },
      { "label": "city", "value": "saint buffalo" },
      { "label": "state", "value": "new york" }
    ],
    "type": "expansion"
  },
  {
    "data": "100 main street buffalo ny",
    "parsed": [
      { "label": "house_number", "value": "100" },
      { "label": "road", "value": "main street" },
      { "label": "city", "value": "buffalo" },
      { "label": "state", "value": "ny" }
    ],
    "type": "expansion"
  },
  {
    "data": "100 main street buffalo new york",
    "parsed": [
      { "label": "house_number", "value": "100" },
      { "label": "road", "value": "main street" },
      { "label": "city", "value": "buffalo" },
      { "label": "state", "value": "new york" }
    ],
    "type": "expansion"
  }
]
```

## Batch Processing

Process multiple addresses in one request. All batch endpoints accept an array of request objects with the same shape as the single-request body (including optional `language`, `country`, `langs`, etc.).

### Batch Parse `POST /parser/batch`

```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '[
        { "query": "100 main st buffalo ny" },
        { "query": "781 Franklin Ave Brooklyn NY" }
      ]' \
  http://localhost:8080/parser/batch
```

### Batch Expand `POST /expand/batch`

```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '[
        { "query": "100 main st buffalo ny" }
      ]' \
  http://localhost:8080/expand/batch
```

### Batch Expand and Parse `POST /expandparser/batch`

```bash
curl -X POST -H 'Content-Type: application/json' \
  -d '[
        { "query": "100 main st buffalo ny" }
      ]' \
  http://localhost:8080/expandparser/batch
```

## Observability

### Logging

Logging has been implemented using [zerolog](https://github.com/rs/zerolog), a super-fast structured logger outputting JSON. However, `zerolog` also allows outputting non-structured ("pretty printed") log lines, which is the default setting. `zerolog` also supports different log levels which are as follows:

- `panic`
- `fatal`
- `error`
- `warn`
- `info`
- `debug`
- `trace`

For example, to change the default log level from `info` to `debug` one would set the following environment variable:

```bash
export LOG_LEVEL='debug'
```

> Please note, if the string set in the environment variable is not one of the valid ones listed above, the service will log a warning and use the default level `info`.

### Metrics Generation

The service has been instrumented with the [Prometheus client library](https://github.com/prometheus/client_golang). By default metrics collection and the Prometheus endpoint are disabled. It can be enabled by setting the environment variable `PROMETHEUS_ENABLED` to `true`. Once enabled, the metrics can be scraped at the following endpoint:

```
http://<LISTEN_HOST>:<PROMETHEUS_PORT>/metrics
```

The metrics endpoint exposes the default [Go metrics](https://github.com/prometheus/client_golang/blob/8179a560819f2c64ef6ade70e6ae4c73aecaca3c/prometheus/collectors/go_collector_latest.go#L133) as well as the following custom metrics of the service:

- `libpostal_expand_reqs_total` - The total number of processed expand requests
- `libpostal_expand_durations_historgram_ms` - Latency distributions of expand calls in milliseconds
- `libpostal_parse_reqs_total` - The total number of processed parse requests
- `libpostal_parse_durations_historgram_ms` - Latency distributions of parse calls in milliseconds
- `libpostal_expandparse_reqs_total` - The total number of processed expandparse requests
- `libpostal_expandparse_durations_historgram_ms` - Latency distributions of expandparse calls in milliseconds
