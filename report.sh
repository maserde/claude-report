#!/bin/bash

# Check if Python is installed
if ! command -v python3 &> /dev/null && ! command -v python &> /dev/null; then
    echo "Python is not currently installed"
    exit 1
fi

# Install uv if not already available
if ! command -v uv &> /dev/null; then
    echo "Installing uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    # Add uv to PATH for current session
    export PATH="$HOME/.local/bin:$PATH"
fi

# Install claude-monitor using uv
echo "Installing claude-monitor..."
uv tool install claude-monitor

# Run claude-monitor --daily and save output to report.txt
echo "Generating report..."
# Set wide terminal to avoid truncation and run command in background
(COLUMNS=200 claude-monitor --view daily > report.txt 2>&1) &
PID=$!

# Wait a few seconds for output to be generated
sleep 3

# Kill the background process
kill $PID 2>/dev/null

# Check if report.txt has meaningful content
if [[ -s report.txt ]] && grep -q "Daily Usage Summary\|Total Tokens\|Date" report.txt; then
    echo "Report generated successfully in report.txt"
else
    echo "Failed to generate report - check report.txt for details"
    exit 1
fi
