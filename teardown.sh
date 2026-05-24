#!/bin/bash
set -e

echo "============================================"
echo "  S3-Glue-S3 Pipeline - TEARDOWN"
echo "============================================"
echo ""

PROJECT_NAME="deh-cfn-lab"
STACK_NAME="${PROJECT_NAME}-stack"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET_NAME="${PROJECT_NAME}-${ACCOUNT_ID}"

echo "[1/3] Emptying S3 bucket..."
aws s3 rm s3://${BUCKET_NAME} --recursive 2>/dev/null || true

echo ""
echo "[2/3] Deleting CloudFormation stack..."
aws cloudformation delete-stack --stack-name ${STACK_NAME}

echo ""
echo "[3/3] Waiting for stack deletion..."
aws cloudformation wait stack-delete-complete --stack-name ${STACK_NAME}

echo ""
echo "============================================"
echo "  TEARDOWN COMPLETE!"
echo "============================================"
echo "  All resources have been deleted."
echo "============================================"
