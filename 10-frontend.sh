#!/bin/bash


app_name=frontend
source ./common.sh

check_root

app_setup
nginx_setup
systemd_setup

restart
total_time
