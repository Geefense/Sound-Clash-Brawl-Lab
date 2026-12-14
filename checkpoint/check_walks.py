"""Check original right-facing source frames. Optional arguments are the two installed walk folders."""
import hashlib, io, sys, zipfile
from pathlib import Path

if len(sys.argv) not in (1,3):
    sys.exit("Usage: check_walks.py [feedback_dir lickshot_dir]")
pack = Path(__file__).with_name("Both-Walks-Review.zip")
errors = []
with zipfile.ZipFile(pack) as outer:
    for i, name in enumerate(("Feedback-Walk-Clarks-Fit", "Lickshot-Walk-Idle-Match")):
        with zipfile.ZipFile(io.BytesIO(outer.read(name+".zip"))) as z:
            manifest = dict(line.split()[::-1] for line in z.read("SHA256SUMS").decode().splitlines())
            for n in range(6):
                key = f"walk_{n}.png"
                source = z.read(key)
                if hashlib.sha256(source).hexdigest() != manifest[key]:
                    errors.append(f"Invalid checkpoint: {name}/{key}")
                if len(sys.argv)==3:
                    path = Path(sys.argv[i+1])/key
                    if not path.is_file() or path.read_bytes()!=source:
                        errors.append(f"Missing or changed: {path}")
if errors:
    sys.exit("\n".join(errors))
print("12 walk PNGs verified:", "checkpoint and supplied folders" if len(sys.argv)==3 else "checkpoint only")
print("Facing, hand and animation still require runtime review.")
