# Nginx Hardening

Nginx on Ubuntu Server `192.168.82.129` was tested from Kali Linux `192.168.82.130`.

## Configuration

Nginx is active and `nginx -t` passed. The configuration sets `server_tokens off` and includes three HTTP security headers:

- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: SAMEORIGIN`
- `Referrer-Policy: Strict-origin-when-cross-origin`

See [`../evidence/nginx-configuration.txt`](../evidence/nginx-configuration.txt) for the configuration output.

![Nginx configuration](../evidence/Screenshots/nginx-configuration.png)

## HTTP Test

The endpoint returned `HTTP/1.1 200 OK` with these headers:

```http
Server: nginx
X-Content-Type-Options: nosniff
X-Frame-Options: SAMEORIGIN
Referrer-Policy: Strict-origin-when-cross-origin
```

Full output: [`../evidence/http-headers.txt`](../evidence/http-headers.txt).

![HTTP response headers](../evidence/Screenshots/http-headers.png)

## Result

`server_tokens off` hides the full Nginx version from the `Server` header. All three tested security headers were present in the response.

Earlier project notes record the previous header value as `nginx/1.28.3 (Ubuntu)`.

[Versi Bahasa Indonesia](nginx-hardening.id.md)
