FROM alpine:3.25@sha256:69447917796609cfd4bc55d0e4989e311549510ca3c5ee4eb768e25dce5f78bc AS dependency

WORKDIR /

RUN wget -O /tmp/speedtest.tgz "https://install.speedtest.net/app/cli/ookla-speedtest-1.2.0-linux-$(apk info --print-arch).tgz" && tar xvfz /tmp/speedtest.tgz speedtest

FROM golang:1.27-alpine3.24@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS builder

WORKDIR /src
COPY go.mod .
COPY go.sum .

RUN go mod download

COPY . .

RUN CGO_ENABLED=0 go build -o speedtest-exporter -ldflags "-w -s" -trimpath

FROM gcr.io/distroless/static-debian13@sha256:4c2cd1dee442c9a99924a378c7c126fac8fef14771579ef567c3f2bdd7a5122a
EXPOSE 9876
WORKDIR /usr/local/bin

COPY --from=builder /src/speedtest-exporter .
COPY --from=dependency /speedtest .

ENTRYPOINT ["/usr/local/bin/speedtest-exporter"]
