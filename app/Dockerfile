FROM node:18-slim

WORKDIR /usr/src/app

COPY package*.json ./

# Install production dependencies only
RUN npm install --only=production

COPY . .

# Ensure we don't include tests in production build
RUN rm -rf tests

EXPOSE 80

CMD [ "node", "app.js" ]
