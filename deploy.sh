#!/usr/bin/env bash
# Uploads the page to the S3 bucket and clears CloudFront's cache so everyone gets the new version.
# Usage: ./deploy.sh <stack-name> [path-to-page-folder]
set -euo pipefail
STACK="${1:?Usage: ./deploy.sh <stack-name> [page-folder]}"
DIR="${2:-../frontend}"
out() { aws cloudformation describe-stacks --stack-name "$STACK" --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text; }
BUCKET="$(out BucketName)"
DIST="$(out DistributionId)"
[ -f "$DIR/index.html" ] || { echo "No index.html in $DIR"; exit 1; }
[ -f "$DIR/sw.js" ] || echo "Note: no sw.js in $DIR - copy it from your old public folder so notifications keep working."
aws s3 sync "$DIR" "s3://$BUCKET" --delete
aws cloudfront create-invalidation --distribution-id "$DIST" --paths '/*' >/dev/null
echo "Done: https://$(out CloudFrontAddress)"
