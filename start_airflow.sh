#!/bin/bash
# Script to start Airflow with macOS fork workaround
# This prevents SIGSEGV errors when using scikit-learn with Airflow on macOS

echo "Starting Airflow with macOS compatibility settings..."

# Activate virtual environment
source venv/bin/activate

# Set environment variables to prevent fork-related crashes on macOS
export no_proxy='*'
export PYTHONFAULTHANDLER=true
export AIRFLOW_HOME=/Users/rizkytm/airflow

# Start Airflow standalone
airflow standalone
