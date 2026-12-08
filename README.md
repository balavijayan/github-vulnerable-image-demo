# GitHub Vulnerable Container Image Demo

A minimal GitHub repository that builds a Docker image, scans it with Wiz CLI, and publishes it to GitHub Container Registry (GHCR) only when the Wiz scan passes.

> **Lab use only:** the Dockerfile intentionally uses the end-of-life `python:3.8-slim` base image to help demonstrate vulnerability detection. Do not deploy this image or expose it to the internet.

## Repository contents

```text
.
├── .github/
│   └── workflows/
│       └── build-image.yml
├── .dockerignore
├── Dockerfile
├── app.py
└── README.md
```

## 1. Create the GitHub repository

1. In GitHub, select **New repository**.
2. Name it `github-vulnerable-image-demo`.
3. Choose **Public** or **Private**, then create the repository.
4. Upload these files while preserving the folder structure, or clone the empty repository and copy these files into it.
5. Commit the files to the `main` branch.

## 2. Configure Wiz credentials

Create a Wiz CLI service account in your Wiz tenant and configure these GitHub values:

| GitHub setting | Type | Value |
|---|---|---|
| `WIZ_CLIENT_ID` | Actions variable | Wiz CLI service-account client ID |
| `WIZ_CLIENT_SECRET` | Actions secret | Wiz CLI service-account client secret |
| `WIZ_CONTAINER_POLICY` | Actions variable | Exact name of the Wiz container policy to enforce |
| `WIZ_SCAN_ON_PR` | Optional Actions variable | Set to `true` if pull requests should run the Wiz scan |

You can add these under **Repository → Settings → Secrets and variables → Actions**. For organization-wide use, create the client ID and policy as organization variables and the client secret as an organization secret, then grant access to the target repositories.

## 3. Configure the Wiz policy

In Wiz, create or select a container-image vulnerability policy that blocks the severities you want to enforce:

- Critical vulnerabilities: Block
- High vulnerabilities: Block

Use the exact policy name in `WIZ_CONTAINER_POLICY`. The CLI returns a failing exit code when the selected policy is violated, so the workflow stops before publishing.

The `--by-policy-hits=BLOCK` option controls which policy hits are shown in the output; the actual severity threshold and blocking behavior must be configured in the Wiz policy itself.

## 4. Run the pipeline

1. Push a commit to `main`, or select **Actions → Build, scan and publish container image → Run workflow**.
2. GitHub Actions builds the image locally.
3. Wiz CLI scans that local image.
4. If the policy passes, GitHub Actions logs in to GHCR and pushes the exact scanned image.
5. If the policy blocks the image, the job fails and the push step is skipped.

The image tag is based on the commit SHA, for example:

`ghcr.io/OWNER/github-vulnerable-image-demo:demo-a1b2c3d`

## 5. Build locally (optional)

```bash
docker build -t vulnerable-image-demo:local .
docker run --rm -p 8080:8080 vulnerable-image-demo:local
```

Open `http://localhost:8080`.

## Important notes

- This is a deliberately vulnerable training image, not a production template.
- The sample workflow expects the Wiz CLI service account and policy variables to be configured. It intentionally fails if they are missing.
- For organization-level rollout, configure organization secrets/variables and use repository access policies to target repositories.
- Pin third-party GitHub Actions to reviewed full commit SHAs before adopting this in a production organization.
