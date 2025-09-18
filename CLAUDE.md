# Utils Directory - Automation Scripts & Utilities

This directory contains various utility scripts to help automate common tasks. When creating new utilities, follow the patterns established in existing scripts.

## Current Utilities

### pi-transfer.sh
- **Purpose**: Transfer files/folders to Raspberry Pi
- **Usage**: `./pi-transfer.sh <file/folder> [destination]`
- **Config**: Uses mtgingrass@192.168.1.111

### pi-test.sh
- **Purpose**: Test connection to Raspberry Pi
- **Usage**: `./pi-test.sh`
- **Tests**: Ping and SSH connectivity

### new-project.sh
- **Purpose**: Create new projects from templates
- **Usage**: `./new-project.sh -name "project_name" -template template_name`
- **Features**: 
  - Automatic project type detection from template
  - Automatic GitHub repo creation
  - Custom CLAUDE.md generation
  - Initial git commit
- **Available Templates**:
  - `markforchange`: Quarto-based blog site
  - `greenville`: Static HTML website
  - `ios-basic`: iOS SwiftUI app template
- **Examples**:
  - `./new-project.sh -name "my_blog" -template markforchange`
  - `./new-project.sh -name "landing_page" -template greenville` 
  - `./new-project.sh -name "my_ios_app" -template ios-basic`
  - `./new-project.sh -name "company_site" -template greenville -no-github`

## Creating New Utilities

When asked to create a new utility:

1. **Use appropriate shebang**:
   - Bash scripts: `#!/bin/bash`
   - Node.js scripts: `#!/usr/bin/env node`
   - Python scripts: `#!/usr/bin/env python3`

2. **Make scripts executable**: Always run `chmod +x scriptname`

3. **Include these features**:
   - Clear usage instructions
   - Error handling
   - Colored output for better UX
   - Configuration variables at the top
   - Help/usage function

4. **Follow naming conventions**:
   - Use descriptive names with dashes: `tool-name.sh`
   - Group related tools with prefixes: `pi-*.sh`, `git-*.sh`

## Common Utility Ideas

- **git-bulk-update**: Update multiple git repos
- **backup-to-pi**: Automated backups to Raspberry Pi
- **dev-setup**: Set up development environment
- **ssh-multi**: Run commands on multiple servers
- **file-organizer**: Organize downloads/documents
- **log-analyzer**: Parse and analyze log files
- **api-tester**: Quick API endpoint testing
- **db-backup**: Database backup automation

## Environment Info

- Platform: macOS (Darwin)
- Shell: zsh
- Git repo: Yes
- Common tools: node, npm, git, ssh, scp, rsync

## Best Practices

1. Always test scripts before marking complete
2. Add error checking for required dependencies
3. Use functions for repeated code
4. Include examples in help text
5. Handle both relative and absolute paths
6. Check if required commands exist before using them

## Testing Commands

After creating a utility, always verify:
```bash
# Check syntax (bash)
bash -n script.sh

# Make executable
chmod +x script.sh

# Test help
./script.sh --help

# Test with actual use case
./script.sh [arguments]
```