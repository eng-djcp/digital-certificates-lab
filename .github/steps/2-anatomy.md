<!-- step2 -->
## ✅ Step 1 done · Step 2 · Read the anatomy

Your certificate is valid because the CA's signature checks out. Now read what is inside it:

```bash
openssl x509 -in server.crt -noout -subject -issuer -dates \
  -ext subjectAltName -fingerprint -sha256 | tee evidence/step2-fields.txt
```

| Line in the output | Field | What it tells you |
|---|---|---|
| `subject=` | Subject | Who the certificate belongs to |
| `issuer=` | Issuer | The CA that signed it |
| `notBefore=` / `notAfter=` | Validity | When it starts and stops being valid |
| `Subject Alternative Name` | Extension | The exact names it is valid for |
| `Fingerprint` | Fingerprint | A unique hash to recognize this exact certificate |

Want every field, including the public key and the signature? Run `openssl x509 -in server.crt -noout -text`.

Push your evidence:

```bash
git add evidence && git commit -m "Step 2: anatomy" && git push
```
