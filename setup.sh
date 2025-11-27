#!/bin/bash

set -e

# Paths to the environment files
ENV_FILE="api/.env"
CLIENT_ENV_FILE="client/.env"

# Function to generate a random string for secrets
generate_secret() {
  LC_ALL=C tr -dc A-Za-z0-9 </dev/urandom | head -c 40 ; echo ''
}

# Function to generate a base64-encoded 32-byte string for keys
generate_base64_key() {
  openssl rand -base64 32
}

# Function to set or update an environment variable within a file
set_env_value() {
  local file=$1
  local key=$2
  local value=$3
  local delimiter="|"

  if grep -q "^$key=" "$file"; then
    # Use different sed syntax based on the operating system
    if [[ "$OSTYPE" == "darwin"* ]]; then
      # macOS uses BSD sed, which requires an argument for -i
      sed -i '' "s${delimiter}^$key=.*${delimiter}$key=$value${delimiter}" "$file"
    else
      # Linux uses GNU sed, which does not require an argument for -i
      sed -i "s${delimiter}^$key=.*${delimiter}$key=$value${delimiter}" "$file"
    fi
  else
    # Append a newline and the new key-value pair
    echo -e "\n$key=$value" >> "$file"
  fi
}

# Secure your OpnForm instance with a unique APP_KEY
APP_KEY=$(generate_base64_key)
set_env_value "$ENV_FILE" "APP_KEY" "base64:$APP_KEY"

# Generate a JWT_SECRET to sign your tokens
JWT_SECRET=$(generate_secret)
set_env_value "$ENV_FILE" "JWT_SECRET" "$JWT_SECRET"

# Generate a shared secret for the client
SHARED_SECRET=$(generate_secret)
set_env_value "$ENV_FILE" "FRONT_API_SECRET" "$SHARED_SECRET"
set_env_value "$CLIENT_ENV_FILE" "NUXT_API_SECRET" "$SHARED_SECRET"

# Create LetsEncrypt direktory
mkdir letsencrypt
