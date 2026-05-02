# Installing PlainPanel

PlainPanel is a CGI application. Install it like an old-school CGI program: copy the script, modules, static files, and config into predictable places, keep permissions tight, and let the web server do as little magic as possible.

## Suggested OpenBSD layout

```sh
doas mkdir -p /var/www/cgi-bin/plainpanel /var/www/htdocs/plainpanel/static /etc/plainpanel
doas cp -R cgi-bin lib /var/www/cgi-bin/plainpanel/
doas cp -R static/* /var/www/htdocs/plainpanel/static/
doas cp examples/plainpanel.conf /etc/plainpanel/plainpanel.conf
doas cp examples/plainpanel.passwd /etc/plainpanel/plainpanel.passwd
doas chown -R root:wheel /var/www/cgi-bin/plainpanel /var/www/htdocs/plainpanel/static /etc/plainpanel
doas chmod 755 /var/www/cgi-bin/plainpanel/cgi-bin/plainpanel.cgi
doas chmod 640 /etc/plainpanel/plainpanel.conf /etc/plainpanel/plainpanel.passwd
```

Set the CGI environment variable:

```sh
PLAINPANEL_CONFIG=/etc/plainpanel/plainpanel.conf
```

How you set that depends on the web server.

## Apache example

See `examples/apache-plainpanel.conf`.

## OpenBSD httpd example

See `examples/openbsd-httpd.conf`.

OpenBSD `httpd` commonly runs in a chroot. That is good security, but it means paths like `/var/log/messages` may not exist inside the chroot unless deliberately exposed. The cleanest first deployment is usually Apache with CGI enabled, or an `httpd` setup where PlainPanel only reads files available inside the chroot.

## Creating a password file

```sh
perl -Ilib -MPlainPanel::Auth -e 'print PlainPanel::Auth->make_password_line("admin", "replace-this-password")' > /etc/plainpanel/plainpanel.passwd
```

Then update `password_file` in the config.

## Running tests

```sh
prove -l tests
```

## Smoke test

From a shell:

```sh
PLAINPANEL_CONFIG=examples/plainpanel.conf perl -Ilib cgi-bin/plainpanel.cgi
```

For real browser testing, run under a CGI-capable web server.
