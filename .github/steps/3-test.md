<!-- step3 -->
## ✅ Step 2 done · Step 3 · Test it

Start an HTTPS server with your certificate, then connect three ways with `curl`:

```bash
openssl s_server -accept 8443 -cert server.crt -key server.key -www -quiet >/dev/null 2>&1 &
SERVER_PID=$!; sleep 1
{
  echo "== 1. Trusted CA, right name =="
  curl -s -o /dev/null -w "HTTP %{http_code}\n" --cacert ca.crt \
    --resolve web.lab:8443:127.0.0.1 https://web.lab:8443/
  echo "== 2. CA not trusted =="
  curl -sS -o /dev/null --resolve web.lab:8443:127.0.0.1 https://web.lab:8443/ 2>&1
  echo "== 3. Wrong name =="
  curl -sS -o /dev/null --cacert ca.crt https://localhost:8443/ 2>&1
} | tee evidence/step3-test.txt
kill $SERVER_PID
```

Expected:

1. `HTTP 200`: the client trusts your CA and the name matches.
2. `SSL certificate problem`: the client does not know your CA, so it refuses to connect.
3. A name error: the certificate is valid only for `web.lab`, not for `localhost`.

This is the security a certificate gives: a client connects only when it can verify **who** it is talking to.

Push your evidence:

```bash
git add evidence && git commit -m "Step 3: tested" && git push
```
