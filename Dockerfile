# Etape 1 : construction. Rien de cette etape (JDK, Maven, sources) n'arrive dans l'image finale.
FROM eclipse-temurin:24-jdk-alpine-3.22@sha256:8fdbcb6bc6b846640cea7058e6eeb56c311fae4efaa506a213789134065c6b90 AS build
WORKDIR /src
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
COPY src/main/ src/main/
# Les tests sont executes par le gate G1, avant la construction de l'image.
RUN --mount=type=cache,target=/root/.m2 sh mvnw -B -ntp package -Dmaven.test.skip=true

# Etape 2 : execution. JRE seul, version exacte et digest fixes.
FROM eclipse-temurin:24-jre-alpine-3.22@sha256:4044b6c87cb088885bcd0220f7dc7a8a4aab76577605fa471945d2e98270741f
# Applique les correctifs Alpine parus depuis la publication de l'image de base.
RUN apk upgrade --no-cache \
  && addgroup -S -g 10001 app && adduser -S -D -H -u 10001 -G app app
WORKDIR /app
# Le fichier appartient a root en lecture seule : l'application ne peut pas se modifier.
COPY --from=build --chown=root:root --chmod=0444 /src/target/secure-tasks-api.jar app.jar
USER 10001:10001
EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=3s --start-period=40s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/actuator/health || exit 1
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "app.jar"]
