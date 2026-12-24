import json


def handler(event, context):
    body = {"status": "ok", "app": "grc-assistant"}
    if event.get("rawPath", "").endswith("/me"):
        # API Gateway has already verified the token.
        claims = event["requestContext"]["authorizer"]["jwt"]["claims"]
        body = {"email": claims.get("email")}
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(body),
    }
