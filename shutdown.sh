#!/bin/bash
set -e
export AWS_PROFILE=grc
cd "$(dirname "$0")"
out() { aws cloudformation describe-stacks --stack-name grc-assistant --region ap-southeast-2 --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text; }
SITE=$(out SiteBucketName)
aws s3 rm "s3://$SITE" --recursive
aws s3 rm "s3://$(out DocumentsBucketName)" --recursive
sam delete --stack-name grc-assistant --region ap-southeast-2
