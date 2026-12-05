#!/usr/bin/env bash
# Upload the site to S3 and invalidate CloudFront. Usage: aws/deploy.sh [stack-name]
set -euo pipefail
STACK="${1:-libredel-site}"
cd "$(dirname "$0")/.."
out() { aws cloudformation describe-stacks --region us-east-1 --stack-name "$STACK" \
        --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text; }
BUCKET=$(out BucketName); DIST=$(out DistributionId)
aws s3 sync . "s3://$BUCKET" --delete \
  --exclude ".git/*" --exclude ".github/*" --exclude "aws/*" --exclude "CNAME" --exclude "README*"
aws cloudfront create-invalidation --distribution-id "$DIST" --paths "/*"
