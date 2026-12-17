# Этап сборки Go-приложения
FROM golang:1.22-alpine AS builder

WORKDIR /src

# Сначала копируем файлы зависимостей для кеширования слоёв
COPY go.mod go.sum ./
RUN go mod download

# Копируем исходный код и собираем приложение
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /parcel-app .

# Финальный образ для запуска приложения
FROM alpine:3.21

RUN apk add --no-cache ca-certificates \
    && addgroup -S app \
    && adduser -S -G app app

WORKDIR /app

COPY --from=builder /parcel-app ./parcel-app
COPY --chown=app:app tracker.db ./tracker.db

RUN chown -R app:app /app

USER app

CMD ["./parcel-app"]
