# Severity if the control is absent, and how to fix it.
RULES = {
    "AC-01": ("High", "Give each person their own account and remove shared logins."),
    "AC-02": ("High", "Require MFA for administrator and sensitive access."),
    "AC-03": ("Medium", "Name an owner and review access rights every quarter."),
    "AC-04": ("High", "Remove access on the leaving or role-change date, using a checklist."),
    "IR-01": ("High", "Write an incident plan with roles, reporting and response steps."),
    "IR-02": ("High", "State who decides on breach notification and the deadline."),
    "DP-01": ("Medium", "Schedule restore tests and record the results."),
    "DP-02": ("High", "Require encryption of sensitive data at rest and in transit."),
}
ORDER = {"High": 0, "Medium": 1, "Low": 2, "None": 3}


def add_risk(results):
    for r in results:
        severity, fix = RULES[r["id"]]
        if r["status"] == "met":
            r["risk"], r["fix"] = "None", ""
            continue
        # A partly covered control is one level less severe.
        if r["status"] == "partial":
            severity = {"High": "Medium", "Medium": "Low"}[severity]
        r["risk"], r["fix"] = severity, fix
    return sorted(results, key=lambda r: ORDER[r["risk"]])
