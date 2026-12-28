import json, re, subprocess, sys
NAMES = None
run = sys.argv[1]
job = json.loads(subprocess.check_output(["gh", "api", f"repos/{{owner}}/{{repo}}/actions/runs/{run}/jobs"]))["jobs"][0]
log = subprocess.check_output(["gh", "api", f"repos/{{owner}}/{{repo}}/actions/jobs/{job['id']}/logs", "--allow-escape-sequences"], text=True)
rows = re.findall(r"Z (\d\d [^=\n]+?) => (.*)", log)
if len(rows) != 17:
    sys.exit(f"expected 17 lines, found {len(rows)}: no result")
for name, shown in rows:
    shown = shown.rstrip("\r")
    state = "hidden" if shown.strip(chr(34)) == "***" else "partly hidden" if "***" in shown else "PRINTED"
    print(f"{state:14} {name:34} {shown}")
