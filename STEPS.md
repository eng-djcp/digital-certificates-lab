# Digital Certificates Lab · Steps

Run each step in the terminal below.

## Step 1 · Create

Create a root CA, then a server certificate signed directly by it.

```bash
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -days 30 -keyout ca.key -out ca.crt -subj "/CN=Lab Root CA"
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -days 30 -CA ca.crt -CAkey ca.key -keyout server.key -out server.crt -subj "/CN=web.lab" -addext "subjectAltName=DNS:web.lab" -addext "basicConstraints=critical,CA:FALSE"
```

**✔ Expected output:** no errors; `ca.crt` and `server.crt` now exist.

## Step 2 · Read

```bash
openssl verify -CAfile ca.crt server.crt
openssl x509 -in server.crt -noout -subject -issuer -dates -ext subjectAltName
```

**✔ Expected output:** `server.crt: OK` (the chain of trust is valid), then `subject=CN = web.lab`, `issuer=CN = Lab Root CA`, 30-day validity dates and `DNS:web.lab`.

## Step 3 · Test

```bash
openssl s_server -accept 8443 -cert server.crt -key server.key -www -quiet >/dev/null 2>&1 & sleep 1; curl -s -o /dev/null -w "HTTP %{http_code}\n" --cacert ca.crt --resolve web.lab:8443:127.0.0.1 https://web.lab:8443/; kill $!
```

**✔ Expected output:** `HTTP 200`

Lab complete. Go back to the session for the wrap-up.
