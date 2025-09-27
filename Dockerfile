# Use Node.js base image with Alpine (lightweight Linux)  
# Alpine keeps the image small and Node.js provides the runtime for React  
FROM node:20-alpine  

# Create a new group 'app' and user 'app' to avoid running the app as root  
# Running as non-root prevents attackers from gaining root access if the app is compromised  
RUN addgroup app && adduser -S -G app app  

# Set the working directory to /app inside the container  
# All subsequent commands (COPY, RUN, CMD) will be executed in this directory  
WORKDIR /app  

# Copy only package.json and package-lock.json to the working directory  
# This allows Docker to cache dependency installation when source code changes  
COPY package*.json ./  

# Install project dependencies (React, Vite, etc.) inside the container  
# This creates node_modules in /app which is needed before copying source files  
RUN npm install  

# Copy all source code (React app files) into the container’s /app directory  
# This step comes after installing dependencies to use Docker layer caching  
COPY . .  

# Change ownership of /app and its contents to the 'app' user  
# This ensures node_modules and .vite-temp are writable by the non-root user  
RUN chown -R app:app /app  

# Switch from root user to the non-root 'app' user  
# Improves container security by running the app with limited permissions  
USER app  

# Expose port 5173, which is Vite’s default development server port  
# This makes the app accessible from outside the container on that port  
EXPOSE 5173  

# Start the development server using npm  
# 'npm run dev' is the default command to run a Vite-powered React app  
CMD ["npm", "run", "dev"]  
