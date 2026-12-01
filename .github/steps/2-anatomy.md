<!-- step2 -->
### What your Step 1 output means

`server.crt: OK` means OpenSSL found the issuer of `server.crt` in `ca.crt` and the CA's signature is valid: the chain of trust is complete. If anyone changed even one byte of the certificate, the signature check would fail.

---

## Step 2 · Read the anatomy

Now read what is inside your certificate, **one field at a time**. Each command shows one field and saves it as evidence.

### 2.1 · Subject: who the certificate belongs to

```bash
openssl x509 -in server.crt -noout -subject | tee evidence/step2-subject.txt
```

`-noout` prints only the field you ask for, not the encoded certificate.

**✔ Expected output:** `subject=CN = web.lab`

### 2.2 · Issuer: who vouches for it

```bash
openssl x509 -in server.crt -noout -issuer | tee evidence/step2-issuer.txt
```

**✔ Expected output:** `issuer=CN = Lab Root CA`. On a real website, this is a public CA that browsers already trust.

### 2.3 · Validity: when it is valid

```bash
openssl x509 -in server.crt -noout -dates | tee evidence/step2-dates.txt
```

**✔ Expected output:** two lines, `notBefore=` (today) and `notAfter=` (30 days later). Outside these dates, clients refuse the certificate.

### 2.4 · Subject Alternative Name: the exact names it covers

```bash
openssl x509 -in server.crt -noout -ext subjectAltName | tee evidence/step2-san.txt
```

**✔ Expected output:**

```text
X509v3 Subject Alternative Name:
    DNS:web.lab
```

Browsers compare the address you visit with this list, not with the Common Name.

### 2.5 · Fingerprint: the certificate's unique hash

```bash
openssl x509 -in server.crt -noout -fingerprint -sha256 | tee evidence/step2-fingerprint.txt
```

**✔ Expected output:** `sha256 Fingerprint=` followed by 32 pairs of hexadecimal digits. Any change to the certificate changes this value.

> 🤖 **Practice with Copilot (optional):** run `openssl x509 -in server.crt -noout -text`, select the output and ask Copilot Chat: *"In this certificate, which lines are the public key and which is the CA's signature?"*
