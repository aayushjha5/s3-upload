#!/bin/bash
set -e

echo "============================================"
echo "  S3-Glue-S3 Pipeline - CloudFormation Setup"
echo "============================================"
echo ""

PROJECT_NAME="deh-cfn-lab"
STACK_NAME="${PROJECT_NAME}-stack"
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
BUCKET_NAME="${PROJECT_NAME}-${ACCOUNT_ID}"

echo "[1/3] Deploying CloudFormation stack..."
echo "       Stack Name: ${STACK_NAME}"
echo ""

aws cloudformation deploy \
  --template-file template.yaml \
  --stack-name ${STACK_NAME} \
  --parameter-overrides ProjectName=${PROJECT_NAME} \
  --capabilities CAPABILITY_NAMED_IAM \
  --no-fail-on-empty-changeset

echo ""
echo "[2/3] Uploading Glue script to S3..."
aws s3 cp glue_script.py s3://${BUCKET_NAME}/scripts/glue_script.py

echo ""
echo "[3/3] Uploading sample data to source bucket..."
aws s3 cp sales.csv s3://${BUCKET_NAME}/input/sales.csv

echo ""
echo "============================================"
echo "  SETUP COMPLETE!"
echo "============================================"
echo ""
echo "Resources created:"
echo "  - S3 Bucket: ${BUCKET_NAME}"
echo "  - Glue Job: ${PROJECT_NAME}-etl-job"
echo "  - IAM Role: ${PROJECT_NAME}-glue-role"
echo ""
echo "Bucket structure:"
echo "  - input/sales.csv      (raw data)"
echo "  - scripts/glue_script.py (ETL script)"
echo "  - output/              (processed data - after job runs)"
echo ""
echo "Next: Go to AWS Glue Console and run the job!"
echo ""
