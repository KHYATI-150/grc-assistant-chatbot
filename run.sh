#!/bin/bash
export AWS_PROFILE=grc
out() { aws cloudformation describe-stacks --stack-name grc-assistant --region ap-southeast-2 --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text; }
API=$(out ApiUrl); CLIENT=$(out ClientId)
if [ -z "$API" ] || [ -z "$CLIENT" ]; then
  echo "Missing values: log in to AWS or deploy first."; exit 1
fi
cd "$(dirname "$0")/frontend" && flutter run -d chrome --web-port=8081 --dart-define=CLIENT_ID="$CLIENT" --dart-define=API_URL="$API"
