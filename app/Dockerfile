FROM debian:stable-slim AS build
RUN apt-get update \
    && apt-get install --yes --no-install-recommends ca-certificates curl git unzip xz-utils \
    && rm -rf /var/lib/apt/lists/*

# There is no official Flutter image, so the SDK comes straight from the official repository.
ARG FLUTTER_VERSION=3.50.4
RUN git clone --quiet --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git /flutter
ENV PATH="/flutter/bin:${PATH}"
RUN flutter --disable-analytics && flutter precache --web --no-android --no-ios

WORKDIR /source

# Load packages first so this layer stays cached until the dependencies change.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get --enforce-lockfile

COPY . .
# The web server passes /api on to the backend, so the app can use its own address.
RUN flutter build web --no-web-resources-cdn --dart-define=API_URL=/

FROM nginx:stable-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /source/build/web /usr/share/nginx/html
