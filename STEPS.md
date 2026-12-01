# Digital Certificates Lab · Steps

Run each command **one at a time** in the terminal below. Read what it does, run it, and compare your output with the expected one. After each step, wait for **✅ Step N verified** in the terminal before you continue.

## Step 1 · Create your own certificate

You play two roles: a **certificate authority (CA)**, which vouches for identities, and a **server**, which needs a certificate.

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

**✔ Expected output:** a line of dashes `-----`.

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

**✔ Expected output:** a line of dashes `-----`.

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

### 1.4 · Verify the chain of trust

```bash
openssl verify -CAfile ca.crt server.crt 2>&1 | tee evidence/step1-verify.txt
```

| Part | What it does |
|---|---|
| `verify -CAfile ca.crt` | Checks that `server.crt` was signed by the CA you trust |
| `2>&1 \| tee evidence/step1-verify.txt` | Shows the output and saves it as evidence |

**✔ Expected output:** `server.crt: OK`, then **✅ Step 1 verified** in about 30 seconds.

## Step 2 · Read the anatomy

Each command shows one field of your certificate.

### 2.1 · Subject: who the certificate belongs to

```bash
openssl x509 -in server.crt -noout -subject 2>&1 | tee evidence/step2-subject.txt
```

`-noout` prints only the field you ask for.

**✔ Expected output:** `subject=CN = web.lab`

### 2.2 · Issuer: who vouches for it

```bash
openssl x509 -in server.crt -noout -issuer 2>&1 | tee evidence/step2-issuer.txt
```

**✔ Expected output:** `issuer=CN = Lab Root CA`

### 2.3 · Validity: when it is valid

```bash
openssl x509 -in server.crt -noout -dates 2>&1 | tee evidence/step2-dates.txt
```

**✔ Expected output:** `notBefore=` (today) and `notAfter=` (30 days later).

### 2.4 · Subject Alternative Name: the exact names it covers

```bash
openssl x509 -in server.crt -noout -ext subjectAltName 2>&1 | tee evidence/step2-san.txt
```

**✔ Expected output:**

```text
X509v3 Subject Alternative Name:
    DNS:web.lab
```

### 2.5 · Fingerprint: the certificate's unique hash

```bash
openssl x509 -in server.crt -noout -fingerprint -sha256 2>&1 | tee evidence/step2-fingerprint.txt
```

**✔ Expected output:** `sha256 Fingerprint=` followed by 32 pairs of hexadecimal digits, then **✅ Step 2 verified**.

## Step 3 · Test it

Start a small HTTPS server with your certificate and connect to it three ways.

### 3.1 · Start the HTTPS server

```bash
openssl s_server -accept 8443 -cert server.crt -key server.key -www -quiet > /dev/null 2>&1 &
```

| Part | What it does |
|---|---|
| `s_server -accept 8443` | Starts a TLS server on port 8443 |
| `-cert server.crt -key server.key` | Presents your certificate and its private key |
| `-www` | Answers each request with a simple web page |
| `&` | Runs it in the background so you keep the terminal |

**✔ Expected output:** a job number, for example `[1] 12345`.

### 3.2 · A client that trusts your CA

```bash
curl -s -o /dev/null -w "HTTP %{http_code}\n" --cacert ca.crt --resolve web.lab:8443:127.0.0.1 https://web.lab:8443/ 2>&1 | tee evidence/step3-trusted.txt
```

| Part | What it does |
|---|---|
| `--cacert ca.crt` | The client trusts your CA |
| `--resolve web.lab:8443:127.0.0.1` | Sends `web.lab` to this machine, with no DNS needed |
| `-w "HTTP %{http_code}"` | Prints only the HTTP status code |

**✔ Expected output:** `HTTP 200`

### 3.3 · A client that does not know your CA

```bash
curl -sS -o /dev/null --resolve web.lab:8443:127.0.0.1 https://web.lab:8443/ 2>&1 | tee evidence/step3-untrusted.txt
```

Same request, without `--cacert`.

**✔ Expected output:** `curl: (60) SSL certificate problem: unable to get local issuer certificate`. Here the error is the expected result.

### 3.4 · The wrong name

```bash
curl -sS -o /dev/null --cacert ca.crt https://localhost:8443/ 2>&1 | tee evidence/step3-wrongname.txt
```

The client trusts the CA but asks for `localhost` instead of `web.lab`.

**✔ Expected output:** `curl: (60) SSL: no alternative certificate subject name matches target host name 'localhost'`, then **✅ Step 3 verified**.

### 3.5 · Stop the server

```bash
kill %1
```

**✔ Expected output:** `[1]+  Terminated ...`

Lab complete. Go back to the session for the wrap-up.
