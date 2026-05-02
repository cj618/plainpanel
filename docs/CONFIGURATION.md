# Configuration

PlainPanel uses a deliberately plain `key = value` config file.

Supported keys:

- `app_name`
- `session_secret`
- `password_file`
- `allow_cron`
- `allow_services`
- `rcctl_path`
- `log_file`

Log entries use this form:

```text
log_file = Messages:/var/log/messages
```

Only configured absolute paths can be viewed. Relative paths and traversal are rejected.
