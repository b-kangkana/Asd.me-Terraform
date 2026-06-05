#!/bin/bash
# deploy.sh - Run on EC2 after infrastructure is provisioned
# Usage: scp this file to EC2, then run: chmod +x deploy.sh && ./deploy.sh
# Note: S3 and RDS IAM auth use the EC2 instance role — no AWS keys needed.

set -e

# --- Configuration (update these before running) ---
BACKEND_IMAGE="asdme-backend"
ADMIN_IMAGE="asdme-admin"
FRONTEND_IMAGE="asdme-frontend"

# RDS endpoint from terraform output (without port)
DB_HOST="REPLACE_WITH_RDS_ENDPOINT"
DB_USER="postgres"
DB_NAME="asdme_db"
DB_PASSWORD="REPLACE_WITH_DB_PASSWORD"

# App config
JWT_SECRET="REPLACE_WITH_JWT_SECRET"
ENCRYPTION_SECRET_KEY="REPLACE_WITH_ENCRYPTION_KEY"
AWS_REGION="us-west-2"
S3_BUCKET="asd-infinitra"

# Vonage
VONAGE_APPLICATION_ID="e9879c40-888f-415e-beca-ce3501807053"

# --- Stop existing containers ---
echo "Stopping existing containers..."
docker stop asdme-backend asdme-admin asdme-frontend 2>/dev/null || true
docker rm asdme-backend asdme-admin asdme-frontend 2>/dev/null || true

# --- Create network ---
docker network create asdme-net 2>/dev/null || true

# --- Run Backend (port 5050) ---
echo "Starting backend..."
docker run -d --name asdme-backend \
  --network asdme-net \
  --restart unless-stopped \
  -p 5050:5050 \
  -e NODE_ENV=production \
  -e APP_PORT=5050 \
  -e HOST=0.0.0.0 \
  -e DB_HOST=$DB_HOST \
  -e DB_USER=$DB_USER \
  -e DB_PASSWORD=$DB_PASSWORD \
  -e DB_NAME=$DB_NAME \
  -e JWT_SECRET="$JWT_SECRET" \
  -e ENCRYPTION_SECRET_KEY="$ENCRYPTION_SECRET_KEY" \
  -e VONAGE_APPLICATION_ID=$VONAGE_APPLICATION_ID \
  -e VONAGE_PRIVATE_KEY_PATH=./vonage_private.key \
  -e AWS_REGION=$AWS_REGION \
  -e AWS_S3_BUCKET=$S3_BUCKET \
  -e AWS_S3_PUBLIC_BASE_URL="https://${S3_BUCKET}.s3.${AWS_REGION}.amazonaws.com" \
  $BACKEND_IMAGE

# --- Run Admin Frontend (port 4001) ---
echo "Starting admin frontend..."
docker run -d --name asdme-admin \
  --network asdme-net \
  --restart unless-stopped \
  -p 4001:4001 \
  -e NEXT_PUBLIC_API_URL=http://localhost:5050 \
  $ADMIN_IMAGE

# --- Run Frontend (port 4000) ---
echo "Starting frontend..."
docker run -d --name asdme-frontend \
  --network asdme-net \
  --restart unless-stopped \
  -p 4000:4000 \
  -e NEXT_PUBLIC_API_URL=http://localhost:5050 \
  $FRONTEND_IMAGE

echo ""
echo "=== Deployment complete ==="
docker ps
