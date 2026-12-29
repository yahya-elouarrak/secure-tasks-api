# Etape 1 : construction. Rien de cette etape (JDK, Maven, sources) n'arrive dans l'image finale.
FROM eclipse-temurin:21-jdk-alpine-3.24@sha256:c07bb82e004a166b5d3d63b84ad70e2e822f228505e2e0c0b8dfdc2890d22f13 AS build
WORKDIR /src
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
COPY src/main/ src/main/
# Les tests sont executes par le gate G1, avant la construction de l'image.
RUN --mount=type=cache,target=/root/.m2 sh mvnw -B -ntp package -Dmaven.test.skip=true

# Etape 2 : execution. JRE seul, version exacte et digest fixes.
FROM eclipse-temurin:21-jre-alpine-3.24@sha256:5d7689f47d670aca766b9503a70bccc2d73b4eb9221ae8f714ae958313c4ce70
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
