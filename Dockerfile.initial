# LABORATOIRE : Dockerfile volontairement faible, jamais fusionne dans main.
FROM eclipse-temurin:21-jdk
WORKDIR /app
COPY . .
RUN apt-get update && apt-get install -y unzip
RUN sh mvnw -B -ntp package -Dmaven.test.skip=true
EXPOSE 8080
CMD ["java", "-jar", "target/secure-tasks-api.jar"]
