import json
import os
import re
import uuid

import boto3
from botocore.config import Config

region = os.environ["AWS_REGION"]
s3 = boto3.client("s3", region_name=region,
    endpoint_url=f"https://s3.{region}.amazonaws.com",
    config=Config(signature_version="s3v4", s3={"addressing_style": "virtual"}))
agent = boto3.client("bedrock-agent")


def reply(status, body):
    return {"statusCode": status, "body": json.dumps(body)}


def handler(event, context):
    user = event["requestContext"]["authorizer"]["jwt"]["claims"]["sub"]
    path = event.get("rawPath", "")
    ids = {"knowledgeBaseId": os.environ["KB_ID"], "dataSourceId": os.environ["DS_ID"]}

    if path.endswith("/ingest"):
        job_id = (event.get("queryStringParameters") or {}).get("job")
        if job_id:
            job = agent.get_ingestion_job(**ids, ingestionJobId=job_id)["ingestionJob"]
        else:
            try:
                job = agent.start_ingestion_job(**ids)["ingestionJob"]
            except agent.exceptions.ConflictException:
                return reply(409, {"error": "Indexing is busy."})
        stats = job.get("statistics", {})
        return reply(200, {"job": job["ingestionJobId"], "status": job["status"],
                           "failed": stats.get("numberOfDocumentsFailed", 0)})

    name = str(json.loads(event.get("body") or "{}").get("name", ""))
    name = re.sub(r"\.pdf$", "", name, flags=re.I)
    name = re.sub(r"[^A-Za-z0-9_-]+", "-", name)[:60] or "policy"
    key = f"uploads/{user}/{name}-{uuid.uuid4().hex[:8]}.pdf"
    return reply(200, s3.generate_presigned_post(
        os.environ["BUCKET"], key,
        Fields={"Content-Type": "application/pdf"},
        Conditions=[{"Content-Type": "application/pdf"},
                    ["content-length-range", 1, 5_000_000]],
        ExpiresIn=300))
