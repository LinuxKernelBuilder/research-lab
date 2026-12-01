"""Record blobs at fixed upstream revisions used by the platform."""
import json
from pathlib import Path
import subprocess
import tempfile

PROJECTS = [
    ("lfs", "https://git.linuxfromscratch.org/lfs.git", "f0b3f9227374d70a90af83fc9a885bdef20e4123",
     ["index.xml", "packages.ent", "appendices/creat-comm.xml"]),
    ("jhalfs", "https://git.linuxfromscratch.org/jhalfs.git", "a13fd9828b8c28d02dfde824a441cd7dd3a1643d",
     ["LICENSE", "menu/LICENSE.txt", "LFS/master.sh", "common/libs/func_book_parser"]),
    ("kernel-center", "https://github.com/XXTX-TOP/Linux-kernel_deb_builder", "f2478feb4b5ae805b635c56e5d15e2e4961cf35a",
     ["LICENSE", "openwrt/build.py", "scripts/kernel-mcp/server.py", ".github/workflows/kernel.yml"])
]

def record(name, url, sha, paths):
    with tempfile.TemporaryDirectory() as tmp:
        def git(*args):
            return subprocess.check_output(["git", "-C", tmp, *args], text=True).strip()
        git("init", "-q")
        git("fetch", "-q", "--depth=1", url, sha)
        if git("rev-parse", "FETCH_HEAD") != sha:
            raise ValueError("unexpected revision")
        files = [dict(path=p, oid=git("rev-parse", f"{sha}:{p}")) for p in paths]
    return dict(project=name, repository=url, revision=sha, files=files)

if __name__ == "__main__":
    print(json.dumps([record(*project) for project in PROJECTS], indent=2))
