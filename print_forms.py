import os
from forms import forms
for name, value in forms(os.environ["DUMMY"]):
    print(f"{name} => {value}", flush=True)
