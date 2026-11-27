# Web application testing methodology

A practical approach to finding web vulnerabilities, written to pair with
[Lab 06 (VulnBox)](../../labs/06-web-exploitation/guide.md). It follows the shape
of the [OWASP Testing Guide](https://owasp.org/www-project-web-security-testing-guide/)
and the [OWASP Top 10](https://owasp.org/www-project-top-ten/), scaled down for
the range.

---

## 1. Map the application

Before attacking, understand what's there.

```bash
# What's served, and what headers come back?
curl -s -i http://<target>/vulnbox/ | head -n 20
# Walk the links / endpoints
curl -s http://<target>/vulnbox/ | grep -oE 'href="[^"]+"'
```

For each page, note: its parameters (`?host=`, `?page=`), the HTTP methods it
accepts (GET/POST), and what it seems to *do* with your input.

## 2. Review the source and comments

Client-side source often leaks secrets, endpoints, or hints.

- In a browser: `view-source:` the page.
- `curl -s <url>` and read the HTML, including `<!-- comments -->`.

(VulnBox leaves a credential in a comment — a real and common mistake:
information disclosure, CWE-200.)

## 3. Test each input against common vulnerability classes

### Injection (OWASP A03)
Whenever input might reach a shell, SQL query, or interpreter, test it:

- **OS command injection:** append command separators — `; && | $(...) \`...\``.
  Example: `127.0.0.1; id`. If `id` output appears, you have remote code
  execution. → VulnBox ping tool.
- **SQL injection:** classic probes `'`, `' OR '1'='1`, `1;--`. (VulnBox has no
  database, but the mindset is the same: does my input change how a query/command
  is parsed?)

### Path traversal / Local File Inclusion (OWASP A01/A05)
When a parameter names a file or page, try to escape the intended directory:

- `?page=../../../../etc/passwd`
- `?page=/absolute/path/to/secret`

If you can read arbitrary files, that's LFI (CWE-98) or path traversal (CWE-22).
→ VulnBox knowledge base.

### Broken authentication / access control (OWASP A01/A07)
- Default or hardcoded credentials (try what you found in step 2).
- Can you reach admin functions without logging in? Can you tamper with cookies?

### Other classes to keep in mind
- **XSS** (reflected input rendered as HTML) — try `<script>alert(1)</script>`.
- **SSRF**, **insecure deserialization**, **misconfiguration** (directory
  listing, verbose errors).

## 4. From web flaw to system compromise (chaining)

Command injection or file upload usually lands you as the **web user**
(`www-data`), not root. That's a *foothold*, not the end:

1. Get a stable shell (e.g. a reverse shell, or just run commands via the
   injection).
2. Run the [Linux privesc methodology](linux-privesc-methodology.md).
3. Exploit a local misconfiguration (labs 01–05) to reach root.

This web → shell → privesc → root chain is how most real intrusions unfold.

## 5. Report and remediate

For each finding, record: the URL/parameter, the exact payload, the impact, and
the fix. Fixes for VulnBox's flaws:

- **Command injection:** never pass user input to a shell. Use argument-array
  APIs, validate input (allow-list), and `escapeshellarg()` at minimum.
- **LFI:** map an allow-list of IDs to fixed file paths; never pass user input to
  `include`/`open`.
- **Auth:** remove hardcoded/default creds; never leave secrets in source or
  comments; enforce server-side access control.

## Tools (optional, after you understand the manual approach)

- **Burp Suite** (Community) — intercept and modify requests.
- **ffuf / gobuster** — content/endpoint discovery.
- **nikto** — quick server misconfiguration scan.
- **sqlmap** — automated SQLi (for apps that have a database).

Learn to find these by hand first; the tools make you faster, not smarter.
