#!/bin/bash
set -e
echo "Running integration tests against: $STAGING_URL"
curl -f "$STAGING_URL/health"
BODY=$(curl -s "$STAGING_URL/")
echo "Page response: $BODY"
echo "$BODY" | grep -q "Hello from Microservices API!"
echo "All integration tests PASSED!"
version: 0.2

env:
  parameter-store:
    APP_ENV: "/microservices/prod/app_env"
    API_URL: "/microservices/prod/api_url"

phases:
  pre_build:
    commands:
      - echo Logging in to Amazon ECR...
      - AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
      - REPOSITORY_URI_FRONTEND=$AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com/frontend-repo
      - REPOSITORY_URI_API=$AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com/api-repo
      - aws ecr get-login-password --region $AWS_DEFAULT_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_DEFAULT_REGION.amazonaws.com
      - IMAGE_TAG=$(echo $CODEBUILD_RESOLVED_SOURCE_VERSION | cut -c 1-7)
  build:
    commands:
      - echo Building API Docker image...
      - docker build -t $REPOSITORY_URI_API:$IMAGE_TAG ./api
      - echo Building Frontend Docker image...
      - docker build -t $REPOSITORY_URI_FRONTEND:$IMAGE_TAG ./frontend
  post_build:
    commands:
      - echo Pushing images to ECR...
      - docker push $REPOSITORY_URI_API:$IMAGE_TAG
      - docker push $REPOSITORY_URI_FRONTEND:$IMAGE_TAG
      - sed -i "s|<FRONTEND_IMAGE>|$REPOSITORY_URI_FRONTEND:$IMAGE_TAG|g" taskdef.json
      - sed -i "s|<API_IMAGE>|$REPOSITORY_URI_API:$IMAGE_TAG|g" taskdef.json
      - sed -i "s|<AWS_ACCOUNT_ID>|$AWS_ACCOUNT_ID|g" taskdef.json
      - sed -i "s|<AWS_REGION>|$AWS_DEFAULT_REGION|g" taskdef.json
      - sed -i "s|<APP_ENV>|$APP_ENV|g" taskdef.json
      - sed -i "s|<API_URL>|$API_URL|g" taskdef.json
      - printf '[{"name":"frontend-container","imageUri":"%s"},{"name":"api-container","imageUri":"%s"}]' $REPOSITORY_URI_FRONTEND:$IMAGE_TAG $REPOSITORY_URI_API:$IMAGE_TAG > imagedefinitions.json

artifacts:
  files:
    - imagedefinitions.json
    - taskdef.json
    - appspec.yml
