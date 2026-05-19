# Use official Node.js image
FROM node:20-alpine

# Create app directory
WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm install

# Copy project files
COPY . .

RUN npm run build

# Expose application port
EXPOSE 3000

# Start application
CMD ["npm", "run", "dev"]