<!-- step3 -->
### What your Step 2 output means

You read the five fields that answer the three questions for any certificate: **who** it identifies (subject and alternative name), **who vouches** for it (issuer) and **until when** (validity). The fingerprint lets you confirm it is exactly the certificate you expect.

---

## Step 3 · Test it

Now use your certificate the way a website does: start a small HTTPS server and connect to it three ways.

### 3.1 · Start an HTTPS server with your certificate

```bash
openssl s_server -accept 8443 -cert server.crt -key server.key -www -quiet > /dev/null 2>&1 &
```

| Part | What it does |
|---|---|
| `s_server -accept 8443` | Starts a TLS server on port 8443 |
| `-cert server.crt -key server.key` | Presents your certificate and proves it owns the private key |
| `-www` | Answers each request with a simple web page |
| `&` | Runs it in the background so you keep the terminal |

**✔ Expected output:** a job number, for example `[1] 12345`.

### 3.2 · Connect as a client that trusts your CA · evidence

```bash
curl -s -o /dev/null -w "HTTP %{http_code}\n" --cacert ca.crt --resolve web.lab:8443:127.0.0.1 https://web.lab:8443/ | tee evidence/step3-trusted.txt
```

| Part | What it does |
|---|---|
| `--cacert ca.crt` | The client trusts your CA |
| `--resolve web.lab:8443:127.0.0.1` | Sends `web.lab` to this machine, with no DNS needed |
| `-w "HTTP %{http_code}"` | Prints only the HTTP status code |

**✔ Expected output:** `HTTP 200`: the signature, the name and the dates all check out.

### 3.3 · Connect as a client that does not know your CA · evidence

```bash
curl -sS -o /dev/null --resolve web.lab:8443:127.0.0.1 https://web.lab:8443/ 2>&1 | tee evidence/step3-untrusted.txt
```

Same request, but without `--cacert`. `2>&1` saves the error message as evidence.

**✔ Expected output:** `curl: (60) SSL certificate problem: unable to get local issuer certificate`. The error **is** the expected result: the client refuses a certificate it cannot trace to a trusted CA.

### 3.4 · Connect with the wrong name · evidence

```bash
curl -sS -o /dev/null --cacert ca.crt https://localhost:8443/ 2>&1 | tee evidence/step3-wrongname.txt
```

The client trusts the CA, but asks for `localhost` instead of `web.lab`.

**✔ Expected output:** `curl: (60) SSL: no alternative certificate subject name matches target host name 'localhost'`. A valid certificate for another name is refused too.

### 3.5 · Stop the server

```bash
kill %1
```

**✔ Expected output:** `[1]+  Terminated ...`

> 🤖 **Practice with Copilot (optional):** ask Copilot Chat: *"Why did curl accept the connection in 3.2 but refuse it in 3.3 and 3.4? Answer in three bullet points."*
