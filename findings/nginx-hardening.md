# F-03: Nginx version visible and security headers missing

Severity: Low. Status: fixed.

The full version tells outsiders which software runs. Missing headers leave some browser-side protections off. The impact is limited and gives no direct access to the system.

## Before (4 Dec)

Set up on purpose for the test: `server_tokens on` and the three `add_header` lines commented out. The result was `Server: nginx/1.28.3` without `X-Content-Type-Options`, `X-Frame-Options` and `Referrer-Policy`.

![Headers before the fix](../evidence/Screenshots/05-nginx-baseline-headers.png)

## Fix

`server_tokens off`, plus three headers: `X-Content-Type-Options: nosniff`, `X-Frame-Options: SAMEORIGIN` and `Referrer-Policy: Strict-origin-when-cross-origin`.

## Retest (5 Dec)

The response stayed `200 OK` with `Server: nginx` and all three headers. `server_tokens off` only hides the version, the `Server` header is still sent. The retest ran on Nginx `1.28.3-2ubuntu1.14`, the baseline on `.11` ([section 4 of the report](../reports/assessment-report.md#4-changes-between-baseline-and-retest)).

![Headers after the fix](../evidence/Screenshots/06-nginx-retest-headers.png)

Evidence: [`http-headers`](../evidence/baseline/nginx/http-headers.txt) and [`nginx-config`](../evidence/baseline/nginx/nginx-config.txt) (before), [`http-headers`](../evidence/retest/nginx/http-headers.txt), [`nginx-config`](../evidence/retest/nginx/nginx-config.txt), [`final-state`](../evidence/retest/final-state.txt) and [`http-headers-diff`](../evidence/comparison/http-headers-diff.txt) (after).

[Bahasa Indonesia](nginx-hardening.id.md)
