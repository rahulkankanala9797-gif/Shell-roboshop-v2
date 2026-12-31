#!/bin/bash

app_name=shipping
source ./common.sh

check_root

app_setup
nodejs_setup
java_setup
systemd_setup

restart
total_time