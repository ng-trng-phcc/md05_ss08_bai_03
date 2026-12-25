# syntax=docker/dockerfile:1
FROM eclipse-temurin:17-jdk-alpine@sha256:c4ca466f9ff25bdb4d28ff87199655c027d37b00226469e61d53f5fa11aae873 AS builder

WORKDIR /app

COPY . .

RUN chmod +x ./gradlew \
    && ./gradlew --no-daemon --max-workers=2 bootJar

FROM eclipse-temurin:17-jre-alpine@sha256:2b4113ae80e31f103b284dd3bc3e008add670cf8555417b5b289fa1128f2f0a3

WORKDIR /app

COPY --from=builder /app/build/libs/user-service.jar /app/app.jar

LABEL org.opencontainers.image.source="https://github.com/ng-trng-phcc/md05_ss08_bai_03" \
      org.opencontainers.image.version="1.0.0" \
      org.opencontainers.image.title="QuickBite user-service (payment-service assignment alias)" \
      org.opencontainers.image.description="QuickBite user-service application; payment-service is the required educational GHCR package alias only. No payment functionality is claimed." \
      io.rikkei.source.commit="5734a76ee28cc9a4fd164294fc3ac2b0080b2b9a"

USER 10001:10001

EXPOSE 8081

ENTRYPOINT ["java", "-jar", "app.jar"]
