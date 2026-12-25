# Build Angular application
FROM node:22-alpine AS build

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build -- --configuration production

# Copy the generated Angular browser output
# Angular's application builder may place it under dist/<project>/browser.
RUN mkdir -p /frontend-output \
    && INDEX_FILE="$(find dist -type f -name index.html -print -quit)" \
    && test -n "$INDEX_FILE" \
    && cp -a "$(dirname "$INDEX_FILE")"/. /frontend-output/

# Serve Angular using Nginx
FROM nginx:alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /frontend-output/ /usr/share/nginx/html/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
