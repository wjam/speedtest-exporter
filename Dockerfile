FROM alpine:3.24@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf AS dependency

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
