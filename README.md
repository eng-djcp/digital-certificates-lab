# Digital Certificates Lab

A short, guided lab: **create your own certificate, read its anatomy and test it.**
About 10 minutes. Everything runs in your browser with GitHub Codespaces; nothing to install.

## Start here

1. Select **Use this template** > **Create a new repository**.
2. Owner: your account. Visibility: **Public**. Select **Create repository**.
3. Wait about 30 seconds and open the **Issues** tab. Issue **#1 "Digital Certificates Lab"** has your first step.
   - No issue after one minute? Go to **Actions** > **Start lab** > **Run workflow**.
4. In your new repository, select **Code** > **Codespaces** > **Create codespace on main**.
5. Follow the issue. Each time you push your evidence, the next step appears as a new comment.

## What you will do

| Step | You do | You learn |
|---|---|---|
| 1 | Create a CA and a server certificate | Key pair, certificate request (CSR), CA signature |
| 2 | Read the certificate fields | Subject, issuer, validity, public key, signature |
| 3 | Test it with an HTTPS server and curl | Why clients trust it, and when they refuse it |
| ✓ | Lab complete | Recap of what you proved |

## Without Codespaces (Docker)

```bash
docker run -it --rm -v "$PWD":/lab -w /lab ubuntu:24.04 \
  bash -c "apt-get update && apt-get install -y openssl curl && bash"
```

Run the commands from the issue inside the container, then commit the `evidence/` files from your machine.

Requires OpenSSL 3.0 or later. Keys and certificates are ignored by Git; only the `evidence/` text files are committed.
