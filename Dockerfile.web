FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app

ARG GEMINI_API_KEY=""
ARG FOOD_VISION_API_BASE_URL="/api"

COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY lib ./lib
COPY web ./web
COPY assets ./assets
COPY analysis_options.yaml ./

RUN flutter build web --release \
  --dart-define=GEMINI_API_KEY=${GEMINI_API_KEY} \
  --dart-define=FOOD_VISION_API_BASE_URL=${FOOD_VISION_API_BASE_URL}

FROM nginx:1.27-alpine

COPY --from=build /app/build/web /usr/share/nginx/html
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://127.0.0.1:80/ >/dev/null || exit 1
