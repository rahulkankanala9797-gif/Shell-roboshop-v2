#!/bin/bash

app_name=payment
source ./common.sh

check_root

app_setup
Python_setup_setup
systemd_setup

restart
total_time
