# AI-Powered Cloud GRC & Compliance Assistant

A serverless app on AWS that checks security policies against a small set of controls, using Retrieval-Augmented Generation (RAG). Built with Flutter and Python.

## Features
- Sign-in with Amazon Cognito
- PDF policy upload and indexing
- Chat that answers from your policies and names its sources
- Gap analysis of 8 controls, mapped to ISO 27001, GDPR, SOC 2 and NIST CSF
- Rule-based risk levels and recommended fixes
- Downloadable HTML report
- Recent chat history
- CloudWatch dashboard, alarms and 14-day logs

## Architecture
```mermaid
flowchart LR
  U[User] --> CF[CloudFront] --> W[(S3: web app)]
  U --> C[Cognito]
  U --> API[API Gateway + JWT check]
  U -- presigned upload --> D[(S3: documents)]
  API --> L[Lambda functions]
  L --> KB[Bedrock Knowledge Base]
  D --> KB
  KB --> V[(S3 Vectors)]
  L --> N[Amazon Nova Lite]
  L --> DB[(DynamoDB)]
  K[KMS key] -.-> D
  K -.-> DB
  L --> CW[CloudWatch] --> SNS[Email alert]
```
Embeddings use Amazon Titan Text Embeddings V2. Infrastructure is defined in `template.yaml` (AWS SAM), in `ap-southeast-2`.

## Run it
Needs AWS CLI, SAM CLI, Python 3.13, Flutter and an AWS profile named `grc`.

```bash
aws login --profile grc
export AWS_PROFILE=grc
eval "$(aws configure export-credentials --profile grc --format env)"
sam build && sam deploy --stack-name grc-assistant --region ap-southeast-2 --resolve-s3 --capabilities CAPABILITY_IAM
bash run.sh       # local, http://localhost:8081
bash publish.sh   # public HTTPS site
bash shutdown.sh  # deletes the stack and its data
```
Self sign-up is disabled. Create users with `aws cognito-idp admin-create-user` and `admin-set-user-password`.

## Security
- Private S3 buckets, KMS encryption for documents and history
- JWT authorisation on protected routes, request throttling, restricted CORS
- Retrieved text is filtered to the user's own files and shared demo files
- A control is only marked covered if the quoted evidence appears in the retrieved text

## Limitations
- 8 controls only. Results are AI-assisted observations, not a certification or legal advice.
- Framework references are indicative and need checking against official sources.
- All users share one Knowledge Base. Separation is done by filtering in Lambda.
- Login uses the Cognito password flow over HTTPS, not SRP. No MFA yet.
- No screen for deleting documents. Chat does not remember earlier questions.
- Use made-up documents only.
