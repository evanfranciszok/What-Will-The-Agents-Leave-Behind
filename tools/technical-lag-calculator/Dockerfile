# Use a multi-stage build for smaller final image size
# Stage 1: Build the application
FROM eclipse-temurin:21-jdk-jammy AS build

WORKDIR /app

# Copy only necessary files for dependency resolution and build
COPY gradle gradle
COPY build.gradle.kts settings.gradle.kts gradle.properties gradlew ./
COPY src src

# Build the application
RUN ./gradlew installDist

# Stage 2: Create the production image
FROM eclipse-temurin:21-jdk-jammy

# Install necessary packages
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gnupg \
    git \
    && rm -rf /var/lib/apt/lists/*


# Install .NET 6 SDK (required by nuget-inspector's MSBuildLocator) and .NET 8 SDK
RUN apt-get update && \
    apt-get install -y --no-install-recommends dotnet-sdk-6.0 dotnet-sdk-8.0 && \
    rm -rf /var/lib/apt/lists/* && \
    curl -fsSL "https://github.com/aboutcode-org/nuget-inspector/releases/download/v0.10.0/nuget-inspector-v0.10.0-linux-x64.tar.gz" | tar -xz --strip-components=1 -C /usr/local/bin

# RUN apt-get update && \
#     apt-get install -y --no-install-recommends dotnet-sdk-6.0 dotnet-sdk-8.0 && \
#     rm -rf /var/lib/apt/lists/* && \
#     NUGET_INSPECTOR_URL=$(curl -s https://api.github.com/repos/aboutcode-org/nuget-inspector/releases/latest \
#       | grep "browser_download_url.*linux-x64.tar.gz" \
#       | cut -d '"' -f 4) && \
#     curl -fsSL "$NUGET_INSPECTOR_URL" | tar -xz --strip-components=1 -C /usr/local/bin

ENV DOTNET_ROOT=/usr/lib/dotnet

# Keep all persistent package-manager and tool caches under one mount point.
ENV TOOL_LAG_CACHE_DIR=/cache/deps-dev \
    GRADLE_USER_HOME=/cache/gradle \
    NUGET_PACKAGES=/cache/nuget/packages \
    NUGET_HTTP_CACHE_PATH=/cache/nuget/http-cache

RUN mkdir -p /cache/ort /cache/maven/repository /root/.m2 && \
    ln -s /cache/ort /root/.ort && \
    ln -s /cache/maven/repository /root/.m2/repository

# Install Node.js and Yarn
RUN curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /usr/share/keyrings/nodesource.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/nodesource.gpg] https://deb.nodesource.com/node_21.x nodistro main" | tee /etc/apt/sources.list.d/nodesource.list && \
    apt-get update && \
    apt-get install -y nodejs && \
    npm install -g yarn && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*

RUN curl -fsSL https://get.pnpm.io/install.sh | /bin/bash -

RUN curl -y --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

RUN git config --global --add safe.directory '*'

WORKDIR /app

# Copy the built application from the build stage
COPY --from=build /app/build /app/build

# Set the entrypoint and default command
ENTRYPOINT ["sh", "-c", "mkdir -p /cache/deps-dev /cache/ort/cache/analyzer/maven/remote-artifacts /cache/gradle /cache/maven/repository /cache/nuget/packages /cache/nuget/http-cache && exec ./build/install/technical-lag-calculator/bin/technical-lag-calculator \"$@\"", "--"]
CMD ["--help"]
