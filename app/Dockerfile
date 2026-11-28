# syntax=docker/dockerfile:1

# ---- Giai doan build: co Gradle + JDK 17 ----
FROM gradle:8.10.2-jdk17 AS build
WORKDIR /home/gradle/src
COPY --chown=gradle:gradle settings.gradle build.gradle ./
COPY --chown=gradle:gradle src ./src
RUN gradle bootJar --no-daemon -x test

# ---- Giai doan chay: chi co JRE 17 + tep jar ----
FROM eclipse-temurin:17-jre-alpine
ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}
WORKDIR /app

# Tao user thuong, khong chay bang root
RUN addgroup -S shoplite && adduser -S shoplite -G shoplite

COPY --from=build --chown=shoplite:shoplite /home/gradle/src/build/libs/shoplite.jar /app/shoplite.jar

USER shoplite
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
