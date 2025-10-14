# Multi-stage build for Spring Boot PollApp

# Stage 1: Build stage
FROM gradle:8.11-jdk23-alpine AS build

# Set working directory
WORKDIR /app

# Copy gradle files first for better caching
COPY build.gradle.kts settings.gradle.kts ./
COPY gradle ./gradle

# Download dependencies (cached if build.gradle.kts hasn't changed)
RUN gradle dependencies --no-daemon

# Copy source code
COPY src ./src

# Build the application
RUN gradle bootJar --no-daemon

# Stage 2: Runtime stage
FROM eclipse-temurin:23-jre-alpine

# Create a non-root user
RUN addgroup -S pollapp && adduser -S pollapp -G pollapp

# Set working directory
WORKDIR /app

# Copy the built jar from build stage
COPY --from=build /app/build/libs/*.jar app.jar

# Change ownership to non-root user
RUN chown -R pollapp:pollapp /app

# Switch to non-root user
USER pollapp

# Expose the application port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8080/polls || exit 1

# Run the application
CMD ["java", "-jar", "app.jar"]