#!/bin/bash

set -euo pipefail

AWS_REGION="eu-west-2"
AWS_ACCOUNT_ID="123456789123"
ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
SECRET_NAME="ecr-registry-secret"

echo "Getting ECR authentication token..."

ECR_PASSWORD=$(aws ecr get-login-password --region "$AWS_REGION")

for NAMESPACE in kyverno default; do
    echo "Updating ECR secret in namespace: $NAMESPACE"

    kubectl create secret docker-registry "$SECRET_NAME" \
        --docker-server="$ECR_REGISTRY" \
        --docker-username=AWS \
        --docker-password="$ECR_PASSWORD" \
        --namespace="$NAMESPACE" \
        --dry-run=client -o yaml | kubectl apply -f -
done

unset ECR_PASSWORD

echo "ECR registry secrets refreshed successfully."