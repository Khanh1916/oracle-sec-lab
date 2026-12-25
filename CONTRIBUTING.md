# Contributing to OracleSecLab

Thanks for your interest! This is a teaching lab, so the contribution rules are
a little different from a normal app.

## The golden rule: the vulnerabilities are the product

The challenge weaknesses in the main application are **intentional**. Do not
"harden" them in a pull request — that breaks the exercises.

- Keep the vulnerable behaviour in `search.php`, `store.php`,
  `partner_config.php`, `admin.php`, `course_lookup.php`, and the
  `FN_COURSE_LOOKUP` function in `database/vault.sql`.
- Secure, remediated versions live in [`secure_versions/`](secure_versions/).
  If you want to show a fix, add or improve a file there, don't patch the main
  app.
- If you genuinely need to change how a challenge works, say so explicitly and
  update [`docs/ANSWER_KEY.md`](docs/ANSWER_KEY.md) to match.

## Don't leak answers

Player-facing docs (the README especially) must not contain real flag values.
Keep flags and full solutions in `docs/ANSWER_KEY.md`. Remember you can run with
`RANDOMIZE_FLAGS=1` so every instance has its own flags.

## Running the lab locally

```bash
docker compose up -d          # add RANDOMIZE_FLAGS=1 for per-instance flags
```

Portal: http://localhost:8080/dbs401-oracle-app — see
[`docs/DOCKER_GUIDE.md`](docs/DOCKER_GUIDE.md) for details, Kubernetes, and the VM path.

## Running the tests

The end-to-end test boots the stack and exploits all four challenges, asserting
each still yields a flag:

```bash
pip install "requests>=2.31,<3"
docker compose up -d --wait
python tests/e2e_challenges.py
python tests/e2e_portal.py      # ordinary portal pages (audit, transcript, grading, ...)
python tests/e2e_docs.py        # the payloads printed in docs/ run against the live app
bash tests/secure_versions.sh   # the patched pages in secure_versions/
```

The challenges stay solved afterwards: `student1` is rich and `update_url` points to
the test's own server. `docker compose down -v` gives you a fresh lab.

`bash tests/reset_db.sh` checks `database/reset_db.sql`. It wipes and reseeds the
running lab, so don't use it on an instance people are playing on.

CI runs all of these automatically (`.github/workflows/e2e.yml`) with
`RANDOMIZE_FLAGS=1`. **Any change to a challenge, the schema, the seed, the
entrypoint, or the flag generator must keep this test green.** `e2e_docs.py`
also fails if a payload in `docs/ANSWER_KEY.md` or
`docs/ORACLE_PAYLOAD_CHEATSHEET.md` stops matching the app, so keep the docs and
the code in step.

## Pull requests

- Keep changes focused; one logical change per PR.
- Update docs when you change behaviour, setup, or flags.
- Fill in the PR checklist.
- Match the style of the surrounding code.

## Reporting problems

- Bugs in **running** the lab: open a deployment/setup issue.
- The intentional challenge vulns: not bugs — please don't report them.
- Anything that could harm someone running the lab (container escape, host
  exposure, tooling vulnerabilities): report privately per
  [`SECURITY.md`](SECURITY.md).
