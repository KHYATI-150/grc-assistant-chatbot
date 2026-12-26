#!/bin/bash
set -e
export AWS_PROFILE=grc
cd "$(dirname "$0")"
out() { aws cloudformation describe-stacks --stack-name grc-assistant --region ap-southeast-2 --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text; }
SITE=$(out SiteBucketName)
(cd frontend && flutter build web --dart-define=CLIENT_ID="$(out ClientId)" --dart-define=API_URL="$(out ApiUrl)")
aws s3 sync frontend/build/web "s3://$SITE" --delete
aws cloudfront create-invalidation --distribution-id "$(out SiteId)" --paths '/*' >/dev/null
echo "Live at: $(out SiteUrl)"
