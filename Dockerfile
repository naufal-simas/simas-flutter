# syntax=docker/dockerfile:1

# ---------- Stage 1: build the Flutter web bundle ----------
ARG FLUTTER_VERSION=3.50.1
FROM ghcr.io/cirruslabs/flutter:${FLUTTER_VERSION} AS build

# Dart defines are compile-time constants (String.fromEnvironment), so they
# must be supplied at build time. They end up in the public JS bundle: do not
# pass secrets here.
ARG baseUrl=""
ARG googleServerClientId=""
ARG ocrBaseUrl=""
ARG wilayahBaseUrl=""

WORKDIR /app

# Resolve dependencies first so this layer is cached when only code changes.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
RUN flutter build web --release \
      --dart-define=baseUrl=${baseUrl} \
      --dart-define=googleServerClientId=${googleServerClientId} \
      --dart-define=ocrBaseUrl=${ocrBaseUrl} \
      --dart-define=wilayahBaseUrl=${wilayahBaseUrl}

# ---------- Stage 2: serve the static files with nginx ----------
FROM nginx:1.27-alpine

COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 9092
CMD ["nginx", "-g", "daemon off;"]
