#!/bin/bash
export AWS_PROFILE=grc
out() { aws cloudformation describe-stacks --stack-name grc-assistant --region ap-southeast-2 --query "Stacks[0].Outputs[?OutputKey=='$1'].OutputValue" --output text; }
read -p "App email: " EMAIL
read -s -p "App password: " PW; echo
TOKEN=$(aws cognito-idp initiate-auth --region ap-southeast-2 --client-id "$(out ClientId)" --auth-flow USER_PASSWORD_AUTH --auth-parameters "USERNAME=$EMAIL,PASSWORD=$PW" --query AuthenticationResult.IdToken --output text) || exit 1
curl -s -X POST "$(out ApiUrl)/assess" -H "Authorization: Bearer $TOKEN" | python3 -c '
import json, sys
data = json.load(sys.stdin)
if "results" not in data:
    sys.exit(f"Error: {data}")
for r in data["results"]:
    print(r["id"], r["status"].upper(), "-", r["title"])
    print("   ", r["reason"])
    if r["fix"]:
        print("    Risk:", r["risk"], "| Fix:", r["fix"])
    if r["evidence"]:
        print("    Evidence:", r["evidence"], "[" + r["source"] + "]")
'
