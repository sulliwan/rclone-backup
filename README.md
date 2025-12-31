# What is this?

Systemd service for automatic encrypted rclone backups. Using `systemd-creds` to store API keys and encryption secrets (if available).

This is not yet plug and play anywhere, it's more of an example how to set it up.

Currently supports just Backblaze B2 as storage, since that's what I'm using.

## How to use?

Run `make install` to install the script, systemd service and timer. You will be prompted for secrets. (Installed as user service)

Any other configuration you need, just modify the service file directly.
