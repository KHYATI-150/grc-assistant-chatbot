# Demo script (about 4 minutes)

1. **Problem (30s):** "Checking policies against frameworks by hand is slow. This gives a first-pass review with evidence."
2. **Login (20s):** Sign in with Cognito.
3. **Upload (40s):** Upload the backup policy and wait for Ready.
4. **First gap analysis (40s):** Show how many controls are missing.
5. **Improve (40s):** Upload the security policy and run it again. Show what changed.
6. **Evidence and risk (30s):** Open a met control and a high-risk gap. Switch frameworks.
7. **Chat (30s):** "How long are backups kept?" then "What is our breach notification deadline?" (it should say it can't find it).
8. **Report and monitoring (30s):** Download the report and show the CloudWatch dashboard.

## Likely questions
- **Why RAG?** Answers come from the organisation's own documents and can be traced.
- **How do you limit made-up answers?** The prompt restricts answers to retrieved text, and gap evidence is matched against it. This reduces errors but doesn't remove them.
- **Why is risk rule-based?** It is consistent and easy to explain.
- **What next?** More controls, per-user data isolation, MFA and document deletion.
