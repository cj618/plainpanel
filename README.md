# PlainPanel

PlainPanel is a deliberately small, old-school, self-hosted Perl CGI web control panel for Unix-like systems. It is aimed at BSD/sysadmin/homelab people who want a transparent browser view into a machine without installing a large modern control panel stack.

Primary target: OpenBSD, Perl, CGI, and Apache or OpenBSD `httpd` style CGI deployment.

## What it does

Prototype modules included:

- dashboard: hostname, OS/kernel, uptime/load, disk usage, memory where available, user context, server time
- log viewer: configured safe files only, read-only, tail-style display, simple filtering, path validation
- service viewer: read-only OpenBSD `rcctl ls on` integration where available
- cron viewer: read-only current-user `crontab -l`
- flat-file configuration
- simple hashed-password login and signed session cookie

## What it is not

PlainPanel is not Webmin, cPanel, Cockpit, Kubernetes, a cloud dashboard, or a magic root shell in a browser. The prototype is intentionally read-only for operational surfaces. Dangerous service management actions are not implemented.

## First run for development

```sh
cd plainpanel
perl -Ilib cgi-bin/plainpanel.cgi
prove -l tests
```

The example login is:

- user: `admin`
- password: `change-me-now`

Change it before doing anything real.

## Repository layout

```text
cgi-bin/     CGI entry points
lib/         PlainPanel Perl modules
templates/   reserved for future template files
static/      CSS and static assets
examples/    sample configs and web server snippets
docs/        extra documentation
tests/       Perl tests
```

## Security posture

PlainPanel is secure-by-default in the sense that it is small, explicit, read-only where possible, and does not interpolate untrusted input into shell commands. It is still a CGI web app that exposes system information, so do not put it on the public internet without HTTPS, real authentication, careful web server configuration, and network restrictions.

Read `SECURITY.md` before deployment.

## Roadmap

- cleaner template system
- optional HTTP Basic Auth mode
- pledge/unveil notes for helper wrappers on OpenBSD
- explicit read-only system inventory pages
- optional service action experiment protected by POST, CSRF, allowlists, and privilege separation
- packaging notes for OpenBSD ports-style installation

## Licence

BSD 2-Clause. Copyright (c) 2026 C R Jervis.
