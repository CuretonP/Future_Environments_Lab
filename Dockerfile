FROM node:22-alpine
WORKDIR /app
COPY package.json package-lock.json* ./
RUN npm install --omit=dev --no-audit --no-fund
COPY server.js ./
COPY public ./public
ENV PORT=8080 DATA_FILE=/data/tables.json
VOLUME ["/data"]
EXPOSE 8080
CMD ["node", "server.js"]
