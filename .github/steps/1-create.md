## Step 1 · Create your own certificate

A certificate binds a **public key** to an **identity**, and a **certificate authority (CA)** signs it.
You will play both roles: first create a small CA, then a server certificate that the CA signs.

Open your codespace terminal and run, from the repository root:

```bash
# 1. Create a CA (key + self-signed certificate)
openssl req -x509 -newkey rsa:2048 -nodes -days 30 \
  -keyout ca.key -out ca.crt -subj "/CN=Lab Root CA"

# 2. Create the server key and certificate request (CSR)
openssl req -newkey rsa:2048 -nodes -keyout server.key -out server.csr \
  -subj "/CN=web.lab" -addext "subjectAltName=DNS:web.lab"

# 3. The CA signs the request
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial \
  -out server.crt -days 30 -copy_extensions copy

# 4. Verify the chain of trust and save the evidence
openssl verify -CAfile ca.crt server.crt | tee evidence/step1-verify.txt
```

Expected: `server.crt: OK`. The private keys (`*.key`) never leave your codespace.

Push your evidence:

```bash
git add evidence && git commit -m "Step 1: certificate created" && git push
```

The next step appears here in about 20 seconds.
