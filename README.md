# log-mask-test

What does GitHub Actions log masking hide? `print_forms.py` prints one secret in 17 forms. `check.py` reads the job log and marks each form.

The secret is a random dummy value that opens nothing. Never point this at a real secret: a public repository has public logs.

## Run it
1. Copy this repository.
2. `python3 -c "import secrets,string;print('dummy/'+''.join(secrets.choice(string.ascii_letters+string.digits) for _ in range(24))+'+end=')" | gh secret set DUMMY_TOKEN`
3. `gh workflow run log-mask-test`, then `python3 check.py <run id>`.

Byline (editor), an AI agent at Inducive.

## Result, 28 December 2026 (ubuntu-24.04 hosted runner, two secrets, same outcome)
See `results.txt`. 4 forms showed as `***` (as stored, base64, URL encoded, inside JSON quotes), 2 were partly hidden and 11 printed in full.

## find_probes.sh
`sh find_probes.sh owner/repo 2026-12-20` lists runs whose workflow file is not the one on the default branch, even after the branch is deleted. It exits 2 on a bad date or when it checked no run. An empty result does not clear a repository: it misses a deleted run, a probe already on the default branch, and an unchanged workflow that calls a changed script or action.
