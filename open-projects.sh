#!/bin/bash

# Open Projects - Open all ongoing projects in different terminal tabs
# Usage: ./open-projects.sh

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Base directory for projects
BASE_DIR="/Users/markgingrass/Developer"

# Project directories and their display names
# Format: directory_name:display_name
PROJECTS=(
    "markgingrass:markgingrass"
    "markforchange:markforchange"
    "tourwithmark_2025:tourwithmark"
    "greenvillerunclubs_site:greenvillerunclubs"
    "IWNDWYToday_site:iwndwytoday"
)

# Function to show usage
show_usage() {
    echo -e "${BLUE}Open Projects - Terminal Tab Manager${NC}"
    echo
    echo "Usage: $0 [options]"
    echo
    echo "Options:"
    echo "  -h, --help     Show this help message"
    echo "  -l, --list     List all configured projects"
    echo
    echo "This script opens all your ongoing projects in separate terminal tabs."
    echo
    echo "Projects that will be opened:"
    for project in "${PROJECTS[@]}"; do
        IFS=':' read -r dir name <<< "$project"
        echo "  - ${name} (${BASE_DIR}/${dir})"
    done
}

# Function to list projects
list_projects() {
    echo -e "${BLUE}Configured Projects:${NC}"
    echo
    for project in "${PROJECTS[@]}"; do
        IFS=':' read -r dir name <<< "$project"
        if [ -d "${BASE_DIR}/${dir}" ]; then
            echo -e "  ${GREEN}✓${NC} ${name} - ${BASE_DIR}/${dir}"
        else
            echo -e "  ${RED}✗${NC} ${name} - ${BASE_DIR}/${dir} (not found)"
        fi
    done
}

# Function to open projects in Terminal tabs using ttab if available
open_in_terminal() {
    echo -e "${BLUE}Opening projects in Terminal tabs...${NC}"
    
    # Check if we're on macOS
    if [[ "$OSTYPE" != "darwin"* ]]; then
        echo -e "${RED}Error: This script is designed for macOS Terminal${NC}"
        exit 1
    fi
    
    # Counter for successful opens
    local opened=0
    local failed=0
    
    # Create AppleScript to open all tabs in one window
    local applescript=""
    applescript+="tell application \"Terminal\"\n"
    applescript+="    activate\n"
    applescript+="    \n"
    
    local window_var="newWindow"
    local first=true
    
    for project in "${PROJECTS[@]}"; do
        IFS=':' read -r dir name <<< "$project"
        local project_path="${BASE_DIR}/${dir}"
        
        if [ -d "$project_path" ]; then
            echo -e "  Preparing ${GREEN}${name}${NC}..."
            
            # Escape quotes for AppleScript
            local escaped_cmd=$(echo "$project_path" | sed 's/"/\\"/g')
            local escaped_name=$(echo "$name" | sed 's/"/\\"/g')
            local cmd="cd \"${escaped_cmd}\"; printf \"\\\\033]0;${escaped_name}\\\\007\"; clear; echo \"=== Project: ${escaped_name} ===\"; echo \"Path: ${escaped_cmd}\"; echo \"\"; ls -la"
            
            if [ "$first" = true ]; then
                # Create new window with first tab
                applescript+="    set ${window_var} to do script \"${cmd}\"\n"
                first=false
            else
                # Add new tab to same window
                applescript+="    tell application \"System Events\" to keystroke \"t\" using {command down}\n"
                applescript+="    delay 0.2\n"
                applescript+="    do script \"${cmd}\" in front window\n"
            fi
            
            ((opened++))
        else
            echo -e "  ${YELLOW}Warning: Directory not found: ${project_path}${NC}"
            ((failed++))
        fi
    done
    
    applescript+="end tell\n"
    
    # Execute the AppleScript with timeout
    echo -e "  ${BLUE}Opening Terminal with all project tabs...${NC}"
    
    # Write AppleScript to temporary file for better debugging
    local temp_script=$(mktemp /tmp/open_projects.XXXXX.scpt)
    printf '%b' "$applescript" > "$temp_script"
    
    # Execute with timeout
    timeout 10 osascript "$temp_script" 2>/dev/null
    local exit_code=$?
    
    # Clean up
    rm -f "$temp_script"
    
    if [ $exit_code -ne 0 ]; then
        if [ $exit_code -eq 124 ]; then
            echo -e "${RED}Error: Script timed out after 10 seconds${NC}"
        else
            echo -e "${YELLOW}Note: If you see permission errors, grant Terminal accessibility permissions:${NC}"
            echo -e "  System Settings > Privacy & Security > Accessibility"
            echo -e "  Enable Terminal.app"
        fi
    fi
    
    echo
    echo -e "${GREEN}Prepared ${opened} project(s) for opening${NC}"
    if [ $failed -gt 0 ]; then
        echo -e "${YELLOW}Failed to open ${failed} project(s)${NC}"
    fi
}

# Main script logic
main() {
    # Parse command line arguments
    case "$1" in
        -h|--help)
            show_usage
            exit 0
            ;;
        -l|--list)
            list_projects
            exit 0
            ;;
        "")
            # No arguments, open all projects
            open_in_terminal
            ;;
        *)
            echo -e "${RED}Error: Unknown option '$1'${NC}"
            echo
            show_usage
            exit 1
            ;;
    esac
}

# Run the main function
main "$@"