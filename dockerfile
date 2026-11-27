FROM node:22-alpine AS builder

WORKDIR /app

RUN apk add --no-cache git

COPY package*.json ./

RUN npm ci

COPY . .

RUN git init \
    && git config user.email "build@localhost" \
    && git config user.name "Docker Build" \
    && git add -A \
    && git commit -m "build"

ENV VITE_ROUTER_TYPE=hash

RUN npm run build


FROM nginx:1.27-alpine

COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 80