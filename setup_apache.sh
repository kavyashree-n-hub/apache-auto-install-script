#!/bin/bash

set -e

LOGFILE=apache_setup_v1.log

echo "========Apache setup started at $(date)=======" >> $LOGFILE
echo "------Updating Package list--------"
sudo apt update >> $LOGFILE 2>&1

echo "---Package list updated successfully---" >> $LOGFILE
echo "=====Installing apache======="
sudo apt install -y apache2 >> $LOGFILE 2>&1
echo "Apache Installed  successfully" >> $LOGFILE

sudo systemctl start apache2


# This check stays as an if-block on purpose (see note below)
if systemctl status apache2 | grep  "active (running)" > /dev/null
then
        echo "Apache is running successfully."

else
        echo "Apache failed to start" >> $LOGFILE
        exit 1
fi

echo "=====Apache setup finished at $(date)========" >> $LOGFILE
echo "Done. Check $LOGFILE for details."

