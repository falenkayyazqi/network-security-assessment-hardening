# Nginx Security Hardening Assessment

Language: English | [Versi Bahasa Indonesia](nginx-hardening.id.md)

## Scope

Nginx on Ubuntu Server `192.168.82.129`, assessed from Kali Linux `192.168.82.130` in the VMware lab.

## Historical finding

The original project notes record that the HTTP `Server` header previously disclosed `nginx/1.28.3 (Ubuntu)`. The current audit verifies the post-hardening state. The original raw HTTP response is not included in the current audit archive, so the before-state is reported as historical project documentation rather than newly revalidated evidence.

## Current configuration validation

The audit evidence [`../evidence/nginx-configuration.txt`](../evidence/nginx-configuration.txt) records that Nginx is active and `nginx -t` passed. The effective configuration includes `server_tokens off` and the following headers:

- `X-Content-Type-Options: nosniff`
- `X-Frame-Options: SAMEORIGIN`
- `Referrer-Policy: Strict-origin-when-cross-origin`

Nginx configuration and syntax validation:

![Nginx configuration](../evidence/Screenshots/nginx-configuration.png)

## HTTP verification

The current response in [`../evidence/http-headers.txt`](../evidence/http-headers.txt) returned `HTTP/1.1 200 OK`, `Server: nginx`, and the three security headers listed above. The header spelling/capitalization is preserved as observed. HTTP response header verification:

![HTTP response headers](../evidence/Screenshots/http-headers.png)

## Assessment

The current evidence supports that Nginx remains available, configuration syntax validation passes, version disclosure is reduced in the HTTP `Server` header, and the listed security headers are present. These headers are defense-in-depth controls and do not alone establish that the entire web application is secure.
