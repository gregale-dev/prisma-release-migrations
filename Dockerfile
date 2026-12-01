FROM node:22-bookworm-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates openssl && rm -rf /var/lib/apt/lists/*
COPY --chown=node:node package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY --chown=node:node prisma.config.ts server.ts ./
COPY --chown=node:node prisma ./prisma
RUN npm run generate
USER node
EXPOSE 8080
CMD ["npm", "start"]
