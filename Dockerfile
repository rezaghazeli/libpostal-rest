# Build stage
FROM rezaq/libpostal:alpine AS builder

RUN apk add --no-cache go git build-base pkgconfig
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=1 go build -o main .

# Final stage
FROM rezaq/libpostal:alpine

WORKDIR /app
COPY --from=builder /app/main .

EXPOSE ${LISTEN_PORT:-8080} ${PROMETHEUS_PORT:-9090}

ENV LISTEN_PORT=${LISTEN_PORT:-8080}
ENV PROMETHEUS_PORT=${PROMETHEUS_PORT:-9090}

CMD ["./main"]
