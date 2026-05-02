# Security Policy

PlainPanel exposes sensitive operational information about a Unix host. Treat it as an administrative surface even though the prototype is read-only.

## Threat model

PlainPanel assumes:

- the web server is correctly configured for CGI execution;
- authentication is enabled;
- the app is reachable only on a trusted network, over HTTPS, or through an authenticated reverse proxy/VPN;
- log files are explicitly allowlisted in the config;
- the CGI process runs as a restricted user with only the minimum file permissions required.

PlainPanel does **not** assume that being small makes it safe to expose publicly.

## Current protections

- no state-changing administrative actions are implemented beyond login/logout; logout uses POST and a CSRF token;
- no user input is passed through shell interpolation;
- external commands are executed with Perl list-form `open`;
- log viewer access is restricted to configured absolute paths;
- path traversal is rejected;
- HTML output is escaped;
- password file stores salted SHA-256 hashes, not plaintext;
- sessions are signed and expire after 12 hours;
- cache-control disables browser caching of generated pages.

## Important limitations

The prototype password scheme is intentionally simple and dependency-light. For serious use, prefer HTTP Basic Auth handled by the web server, a stronger password hashing scheme such as bcrypt/Argon2 via a vetted module, or an SSO/reverse-proxy arrangement.

The session cookie sets `HttpOnly` and `SameSite=Strict`. The example keeps the Secure attribute disabled to support local HTTP testing. Enable HTTPS and set Secure in production.

## Deployment guidance

- do not expose PlainPanel to the public internet;
- use HTTPS;
- put it behind VPN, SSH tunnel, or trusted reverse proxy authentication;
- run as a restricted web user;
- avoid giving the CGI user read access to logs that contain secrets unless necessary;
- keep config and password files outside the document root;
- rotate `session_secret` before deployment;
- review all configured log paths.

## Reporting issues

For a public repository, use private security reporting if GitHub security advisories are enabled. Otherwise contact the maintainer privately before publishing exploit details.
