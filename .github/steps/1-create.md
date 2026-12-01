## Step 1 · Create your own certificate

In this step you play two roles: a **certificate authority (CA)**, which vouches for identities, and a **server**, which needs a certificate. Run the commands **one at a time** in the codespace terminal. Before each one, read what it does; after it, compare your output with the expected one.

> 📤 You never run `git` in this lab. When a command saves evidence, the terminal sends it for you and the checker answers here.

### 1.1 · Create the CA

```bash
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -days 30 -keyout ca.key -out ca.crt -subj "/CN=Lab Root CA"
```

| Part | What it does |
|---|---|
| `req -x509` | Creates a certificate signed with its own key: a **self-signed root CA** |
| `-newkey ec -pkeyopt ec_paramgen_curve:prime256v1` | Generates a new key pair (ECDSA, curve P-256) |
| `-nodes` | Leaves the private key unencrypted: fine for a lab, never in production |
| `-days 30` | The certificate is valid for 30 days |
| `-keyout ca.key` · `-out ca.crt` | Where the private key and the certificate are saved |
| `-subj "/CN=Lab Root CA"` | The CA's identity (Common Name) |

**✔ Expected output:** nothing, or a line of dashes. Run `ls ca.*` and you see `ca.crt  ca.key`.

### 1.2 · Create the server key and its request (CSR)

```bash
openssl req -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -keyout server.key -out server.csr -subj "/CN=web.lab" -addext "subjectAltName=DNS:web.lab"
```

| Part | What it does |
|---|---|
| `req` without `-x509` | Creates a **certificate signing request (CSR)**, not a certificate |
| `-keyout server.key` | The server's private key: it never leaves the server |
| `-subj "/CN=web.lab"` | The identity the server asks for |
| `-addext "subjectAltName=DNS:web.lab"` | The exact name clients will check (Subject Alternative Name) |

**✔ Expected output:** nothing. The CSR contains the server's public key and the requested name, and it is signed with the server's private key.

### 1.3 · The CA signs the request

```bash
openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out server.crt -days 30 -copy_extensions copy
```

| Part | What it does |
|---|---|
| `x509 -req -in server.csr` | Turns the request into a certificate |
| `-CA ca.crt -CAkey ca.key` | The CA signs it with **its** private key |
| `-CAcreateserial` | Gives the certificate a unique serial number |
| `-copy_extensions copy` | Keeps the Subject Alternative Name from the request |

**✔ Expected output:**

```text
Certificate request self-signature ok
subject=CN = web.lab
```

The first line proves the requester owns the private key that matches the request.

### 1.4 · Verify the chain of trust · evidence

```bash
openssl verify -CAfile ca.crt server.crt | tee evidence/step1-verify.txt
```

| Part | What it does |
|---|---|
| `verify -CAfile ca.crt` | Checks that `server.crt` was signed by a CA you trust |
| `\| tee evidence/step1-verify.txt` | Shows the output **and** saves it as evidence |

**✔ Expected output:** `server.crt: OK`

Then watch the terminal: **📤 Evidence saved and sent**, followed by **⏳ Checking step 1**. In about 30 seconds the verdict appears there, and the explanation of your output plus Step 2 appear here.

> 🤖 **Practice with Copilot (optional):** open Copilot Chat (`Ctrl+Alt+I`) and ask: *"Explain what each option of this command does: `openssl x509 -req -in server.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out server.crt -days 30 -copy_extensions copy`"*
