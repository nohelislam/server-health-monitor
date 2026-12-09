# Use a lightweight Ubuntu base image
FROM ubuntu:22.04

# Install required packages (curl for Discord, procps for top/free, bc for math)
RUN apt-get update && \
    apt-get install -y curl procps bc && \
    rm -rf /var/lib/apt/lists/*

# Set working directory inside the container
WORKDIR /app

# Copy the monitoring script into the container
COPY health_monitor.sh .
RUN chmod +x health_monitor.sh

# Run the script when the container starts
CMD ["./health_monitor.sh"]
