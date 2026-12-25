
# syntax=docker/dockerfile:1

# -----------------------------------------
# Stage 1: Build application
# -----------------------------------------
FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /app

# Copy Maven configuration first
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./

# Cache Maven dependencies across builds (BuildKit)
RUN --mount=type=cache,target=/root/.m2 \
    chmod +x mvnw && \
    ./mvnw dependency:go-offline -B

# Copy application source
COPY src/ src/

# Build executable JAR
RUN --mount=type=cache,target=/root/.m2 \
    ./mvnw clean package -DskipTests -B


# -----------------------------------------
# Stage 2: Minimal runtime
# -----------------------------------------
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Create non-root application user
RUN addgroup -S appgroup && \
    adduser -S appuser -G appgroup

# Copy only the executable JAR
COPY --from=build --chown=appuser:appgroup \
    /app/target/*.jar /app/app.jar

# Application port
EXPOSE 8080

# Run without root privileges
USER appuser

# JVM container memory awareness
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75.0", "-jar", "/app/app.jar"]
