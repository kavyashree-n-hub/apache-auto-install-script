# Apache Auto-Install and Health Check Script

A Bash script that automates installing, starting, and verifying Apache2 on an Ubuntu Linux system — with logging and failure handling built in.

## Why I Built This

Manually installing and checking a service works fine once, but real infrastructure tasks need to be repeatable, reliable, and able to fail safely. This script automates the full setup so it can be run unattended — and if any step fails, it stops immediately instead of continuing on broken assumptions.

## What It Does

1. Updates the system's package list
2. Installs Apache2
3. Starts the Apache2 service
4. Verifies Apache is actually running (not just installed)
5. Logs every step with timestamps to a log file
6. Stops immediately on any failure, using `set -e` and explicit exit-code checks

## The Script

```bash
#!/bin/bash
set -e

LOGFILE=apache_setup.log

echo "===== Apache Setup started at $(date) =====" >> $LOGFILE
echo "Updating package list..."
sudo apt update >> $LOGFILE 2>&1
echo "Package list updated successfully" >> $LOGFILE

echo "Installing Apache..."
sudo apt install -y apache2 >> $LOGFILE 2>&1
echo "Apache installed successfully" >> $LOGFILE

sudo systemctl start apache2

if systemctl status apache2 | grep "active (running)" > /dev/null
then
    echo "Apache is running successfully" >> $LOGFILE
else
    echo "Apache failed to start" >> $LOGFILE
    exit 1
fi

echo "===== Apache Setup finished at $(date) =====" >> $LOGFILE
echo "Done. Check $LOGFILE for details."
```

## How to Run

```bash
chmod +x setup_apache.sh
./setup_apache.sh
cat apache_setup.log
```

## Testing Failure Handling

I tested this script two ways:
- **Success path**: ran it as-is — it updated, installed, started, and verified Apache correctly.
- **Failure path**: deliberately broke the install step (pointed it at a non-existent package name) to confirm `set -e` stops the script immediately instead of continuing on to start a service that was never installed.

This confirmed the script fails safely rather than reporting false success.

## Verifying Apache Served Content

Since this was run on a headless VM (terminal-only, no desktop/browser), I used `curl` to confirm Apache was actually serving a webpage, not just reporting as "running":

```bash
curl http://localhost
```

## Screenshots

### Script Run
![Script run](images/apache_setup_log.png)

### Log Output (Success)
![Log output success](images/cat_apache_setup_log.png)

### Testing with set -e (Failure Handling)
![set -e failure test](images/cat_apache_setup_log_set_-e.png)

### Verifying Apache Served Content (curl)
![Curl output](images/curl-output.png)

## What I Learned

- Bash fundamentals: variables, conditionals, loops, functions
- Using exit codes (`$?`) and `set -e` to handle failures safely
- Text processing with `grep` to verify service status
- Redirecting output (`>>`, `2>&1`) to build clean logs instead of cluttering the terminal
