<!-- finish -->
### What your Step 3 output means

One certificate, three outcomes: **accepted** when the client trusts the CA and the name matches, **refused** when the CA is unknown, and **refused** when the name does not match. That is the protection a certificate gives: a client connects only when it can verify who it is talking to.

---

## 🎉 Congratulations, you completed the Digital Certificates Lab!

| Objective | Your proof |
|---|---|
| Build our own certificate | `server.crt: OK` |
| Define what a certificate is | Subject, issuer, validity, alternative name and fingerprint |
| Explain how it secures communication | `HTTP 200` only when the CA and the name check out |
| Recognize why it is essential | Unknown CA or wrong name: connection refused |

Go back to the session for the wrap-up. This issue will now close.
