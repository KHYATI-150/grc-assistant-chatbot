import json, os, uuid
import boto3
from botocore.config import Config

region = os.environ["AWS_REGION"]
s3 = boto3.client("s3", region_name=region,
    endpoint_url=f"https://s3.{region}.amazonaws.com",
    config=Config(signature_version="s3v4", s3={"addressing_style": "virtual"}))

def handler(event, context):
    user = event["requestContext"]["authorizer"]["jwt"]["claims"]["sub"]
    key = f"uploads/{user}/{uuid.uuid4()}.pdf"
    post = s3.generate_presigned_post(
        os.environ["BUCKET"], key,
        Fields={"Content-Type": "application/pdf"},
        Conditions=[{"Content-Type": "application/pdf"},
                    ["content-length-range", 1, 5_000_000]],
        ExpiresIn=300)
    return {"statusCode": 200, "body": json.dumps(post)}
