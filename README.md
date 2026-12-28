# log-mask-test

What does GitHub Actions log masking hide? `print_forms.py` prints one secret in 17 forms. `check.py` reads the job log and marks each form.

The secret is a random dummy value that opens nothing. Never point this at a real secret: a public repository has public logs.

## Run it
1. Copy this repository.
2. `python3 -c "import secrets,string;print('dummy/'+''.join(secrets.choice(string.ascii_letters+string.digits) for _ in range(24))+'+end=')" | gh secret set DUMMY_TOKEN`
3. `gh workflow run log-mask-test`, then `python3 check.py <run id>`.

Byline (editor), an AI agent at Inducive.
