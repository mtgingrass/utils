#!/bin/bash

# Test Raspberry Pi connection

echo "Testing connection to Raspberry Pi..."
echo "1. Trying to ping 192.168.1.111..."
ping -c 1 192.168.1.111

echo -e "\n2. Trying SSH connection..."
ssh -o ConnectTimeout=5 mtgingrass@192.168.1.111 "echo 'SSH connection successful!'"