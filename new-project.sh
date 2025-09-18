#!/bin/bash

# new-project.sh - Create new projects from templates
# Usage: ./new-project.sh -name "project_name" -type web-page|xcode
# Example: ./new-project.sh -name "shiny_app" -type web-page

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PARENT_DIR="/Users/markgingrass/Developer"
TEMPLATE_WEBPAGE_1="$PARENT_DIR/markforchange"
TEMPLATE_WEBPAGE_2="$PARENT_DIR/greenvillerunclubs_site"
GITHUB_USERNAME="markgingrass"

# Default values
PROJECT_NAME=""
TEMPLATE_CHOICE=""
PROJECT_TYPE=""
CREATE_GITHUB_REPO="yes"

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_header() {
    echo -e "${BLUE}=== $1 ===${NC}"
}

# Function to show usage
show_usage() {
    echo "Usage: $0 -name \"project_name\" -template template_name [options]"
    echo ""
    echo "Options:"
    echo "  -name           Project name (required)"
    echo "  -template       Template to use (required)"
    echo "  -no-github      Skip GitHub repo creation"
    echo "  -h, --help      Show this help message"
    echo ""
    echo "Available Templates:"
    echo "  markforchange   Quarto-based blog site"
    echo "  greenville      Static HTML website"
    echo "  ios-basic       iOS SwiftUI app template"
    echo ""
    echo "Examples:"
    echo "  $0 -name \"my_blog\" -template markforchange"
    echo "  $0 -name \"landing_page\" -template greenville"
    echo "  $0 -name \"company_site\" -template greenville -no-github"
    echo "  $0 -name \"my_ios_app\" -template ios-basic"
}

# Function to check if required commands exist
check_dependencies() {
    local missing_deps=()
    
    if ! command -v git &> /dev/null; then
        missing_deps+=("git")
    fi
    
    if ! command -v gh &> /dev/null && [[ "$CREATE_GITHUB_REPO" == "yes" ]]; then
        print_warning "GitHub CLI (gh) not found. GitHub repo creation will be skipped."
        CREATE_GITHUB_REPO="no"
    fi
    
    if [ ${#missing_deps[@]} -ne 0 ]; then
        print_error "Missing required dependencies: ${missing_deps[*]}"
        exit 1
    fi
}

# Function to determine project type from template
determine_project_type() {
    case "$TEMPLATE_CHOICE" in
        "markforchange"|"greenville")
            PROJECT_TYPE="web-page"
            ;;
        "ios-basic")
            PROJECT_TYPE="xcode"
            ;;
        *)
            print_error "Unknown template: $TEMPLATE_CHOICE"
            echo ""
            echo "Available templates:"
            echo "  markforchange   Quarto-based blog site"
            echo "  greenville      Static HTML website"
            echo "  ios-basic       iOS SwiftUI app template"
            exit 1
            ;;
    esac
    
    print_status "Template '$TEMPLATE_CHOICE' -> Project type: $PROJECT_TYPE"
}

# Function to validate project name
validate_project_name() {
    if [[ -z "$PROJECT_NAME" ]]; then
        print_error "Project name is required"
        show_usage
        exit 1
    fi
    
    # Check if project directory already exists
    if [[ -d "$PARENT_DIR/$PROJECT_NAME" ]]; then
        print_error "Project directory '$PARENT_DIR/$PROJECT_NAME' already exists"
        exit 1
    fi
    
    # Validate project name format (basic validation)
    if [[ ! "$PROJECT_NAME" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        print_error "Project name can only contain letters, numbers, underscores, and hyphens"
        exit 1
    fi
}

# Function to validate template choice
validate_template() {
    if [[ -z "$TEMPLATE_CHOICE" ]]; then
        print_error "Template is required"
        show_usage
        exit 1
    fi
    
    # Template validation is handled in determine_project_type function
}

# Function to create web-page project
create_webpage_project() {
    print_header "Creating Web-Page Project: $PROJECT_NAME"
    
    local template_dir=""
    case "$TEMPLATE_CHOICE" in
        "markforchange")
            template_dir="$TEMPLATE_WEBPAGE_1"
            ;;
        "greenville")
            template_dir="$TEMPLATE_WEBPAGE_2"
            ;;
    esac
    
    print_status "Using template: $template_dir"
    
    # Check if template exists
    if [[ ! -d "$template_dir" ]]; then
        print_error "Template directory not found: $template_dir"
        exit 1
    fi
    
    # Create project directory
    local project_path="$PARENT_DIR/$PROJECT_NAME"
    print_status "Creating project directory: $project_path"
    
    # Copy template to new project (excluding .git directory and CLAUDE.md)
    rsync -av --exclude='.git' --exclude='CLAUDE.md' "$template_dir/" "$project_path/"
    
    cd "$project_path"
    
    # Initialize new git repo
    git init
    
    # Create CLAUDE.md for web-page projects
    create_webpage_claude_md
    
    # Update project-specific files
    update_webpage_files
    
    print_status "Web-page project created successfully"
}

# Function to create CLAUDE.md for web-page projects
create_webpage_claude_md() {
    print_status "Creating CLAUDE.md for web-page project"
    
    cat > CLAUDE.md << EOF
# $PROJECT_NAME - Web Project

This is a $TEMPLATE_CHOICE-based web project created with new-project.sh on $(date +"%Y-%m-%d").

## Project Overview

**Project Name**: $PROJECT_NAME
**Project Type**: Web-page
**Template Used**: $TEMPLATE_CHOICE
**Created**: $(date +"%Y-%m-%d %H:%M:%S")

## Project Structure

$(if [[ "$TEMPLATE_CHOICE" == "markforchange" ]]; then
cat << 'MARKFORCHANGE_SECTION'
### Quarto-based Site (markforchange template)
- **Technology**: Quarto publishing system
- **Content Format**: .qmd files (Quarto Markdown)
- **Blog Posts**: Located in \`posts/\` directory
- **Build Command**: \`quarto render\`
- **Preview Command**: \`quarto preview\`
- **Deployment**: Netlify (configured via netlify.toml)

### Key Files:
- \`_quarto.yml\`: Site configuration
- \`index.qmd\`: Homepage
- \`posts/\`: Blog posts directory
- \`styles.css\`: Custom styling
- \`netlify.toml\`: Deployment configuration
MARKFORCHANGE_SECTION
else
cat << 'GREENVILLE_SECTION'
### Static HTML Site (greenville template)
- **Technology**: Pure HTML/CSS/JavaScript
- **Main Content**: \`index.html\`
- **Styling**: \`styles.css\`
- **Interactivity**: \`script.js\`
- **Blog Posts**: Individual HTML files

### Key Files:
- \`index.html\`: Main homepage
- \`styles.css\`: Site styling
- \`script.js\`: JavaScript functionality
- Blog files: \`blog-*.html\`
GREENVILLE_SECTION
fi)

## Development Workflow

1. **Local Development**:
$(if [[ "$TEMPLATE_CHOICE" == "markforchange" ]]; then
echo "   - Run \`quarto preview\` for live preview"
echo "   - Edit .qmd files for content"
echo "   - Run \`quarto render\` to build site"
else
echo "   - Edit HTML/CSS/JS files directly"
echo "   - Use live server extension for preview"
echo "   - Test in multiple browsers"
fi)

2. **Content Guidelines**:
   - Keep writing style clean and direct
   - Optimize images for web (use .webp when possible)
   - Test responsive design on mobile devices
   - Include proper meta tags for SEO

3. **Code Standards**:
   - Use semantic HTML
   - Follow existing CSS conventions
   - Comment complex JavaScript
   - Validate HTML/CSS before deployment

## Deployment

- **Platform**: Netlify
- **Build**: Automatic on git push
- **Domain**: Configure in Netlify dashboard
- **SSL**: Automatic via Netlify

## Getting Started

$(if [[ "$TEMPLATE_CHOICE" == "markforchange" ]]; then
cat << 'QUARTO_START'
### Quarto Development
- **Preview site**: \`quarto preview\`
- **Build site**: \`quarto render\`
- **Install dependencies**: \`npm install\` (if needed)

QUARTO_START
else
cat << 'HTML_START'
### Static HTML Development
- **Preview site**: Use Live Server extension in VS Code or similar
- **No build step required**: Edit files directly
- **Test locally**: Open \`index.html\` in browser

HTML_START
fi)

## Common Tasks

### Adding Content:
$(if [[ "$TEMPLATE_CHOICE" == "markforchange" ]]; then
cat << 'QUARTO_TASKS'
- **New blog post**: Create \`.qmd\` file in \`posts/YYYY-MM-DD-title/\` directory
- **Update homepage**: Edit \`index.qmd\`
- **Add pages**: Create new \`.qmd\` files and update \`_quarto.yml\` navigation
QUARTO_TASKS
else
cat << 'HTML_TASKS'
- **New blog post**: Create new HTML file following \`blog-*.html\` pattern
- **Update homepage**: Edit \`index.html\`
- **Add pages**: Create new HTML files and update navigation
HTML_TASKS
fi)

### Styling:
- **Update colors/fonts**: Modify \`styles.css\`
- **Layout changes**: Update CSS Grid/Flexbox in stylesheets
- **Responsive design**: Test and adjust media queries

### Functionality:
$(if [[ "$TEMPLATE_CHOICE" == "greenville" ]]; then
echo "- **Add interactivity**: Update \`script.js\`"
echo "- **Forms**: Implement form handling"
fi)
- **SEO optimization**: Update meta tags, alt text, structured data

## Testing Checklist

Before deploying:
- [ ] All links work correctly
- [ ] Images load and have alt text
- [ ] Mobile responsive design
- [ ] Page load speeds acceptable
- [ ] HTML/CSS validation passes
- [ ] Cross-browser compatibility
$(if [[ "$TEMPLATE_CHOICE" == "markforchange" ]]; then
echo "- [ ] Quarto build completes without errors"
fi)

## Maintenance

- **Dependencies**: $(if [[ "$TEMPLATE_CHOICE" == "markforchange" ]]; then echo "Keep Quarto updated"; else echo "No build dependencies"; fi)
- **Content**: Regular content updates and link checking
- **Performance**: Monitor site speed and optimize as needed
- **Security**: Keep any dependencies updated

---

*This CLAUDE.md file was generated automatically by new-project.sh*
EOF
}

# Function to update web-page project files
update_webpage_files() {
    print_status "Updating project-specific files"
    
    # Update any template-specific references based on project name
    if [[ "$TEMPLATE_CHOICE" == "greenville" ]]; then
        # Update HTML title and content if it's the greenville template
        if [[ -f "index.html" ]]; then
            # This would need more sophisticated replacement logic
            print_status "Template copied - manual updates may be needed for project-specific content"
        fi
    elif [[ "$TEMPLATE_CHOICE" == "markforchange" ]]; then
        # Update Quarto project settings
        if [[ -f "_quarto.yml" ]]; then
            print_status "Template copied - update _quarto.yml with your project settings"
        fi
    fi
}

# Function to create Xcode project
create_xcode_project() {
    print_header "Creating Xcode Project: $PROJECT_NAME"
    
    # Create project directory
    local project_path="$PARENT_DIR/$PROJECT_NAME"
    print_status "Creating project directory: $project_path"
    mkdir -p "$project_path"
    
    cd "$project_path"
    
    # Initialize git repo
    git init
    
    # Create basic iOS project structure
    create_ios_project_structure
    
    # Create CLAUDE.md for Xcode projects
    create_xcode_claude_md
    
    print_status "Xcode project created successfully"
}

# Function to create iOS project structure
create_ios_project_structure() {
    print_status "Creating iOS project structure"
    
    # Create basic directory structure
    mkdir -p "Sources"
    mkdir -p "Resources"
    mkdir -p "Tests"
    mkdir -p "Documentation"
    
    # Create placeholder files
    cat > "Sources/README.md" << 'EOF'
# Sources

This directory contains the main source code for your iOS application.

## Structure

- `App/` - Main app files (AppDelegate, SceneDelegate, etc.)
- `Views/` - SwiftUI views and UIKit view controllers
- `Models/` - Data models and business logic
- `Services/` - Network services, data services, etc.
- `Utilities/` - Helper functions and extensions
- `Resources/` - Assets, localization files, etc.

## Getting Started

1. Open Xcode
2. Create a new iOS project in this directory
3. Follow the instructions in `Documentation/instructions.md`
EOF

    cat > "Resources/README.md" << 'EOF'
# Resources

This directory contains app resources such as:

- Images and icons
- Localization files (.strings)
- Configuration files (.plist)
- Color sets and image sets (.xcassets)

## Adding Resources

1. Drag and drop assets into your Xcode project
2. Organize assets in appropriate groups
3. Use meaningful names for better maintainability
EOF

    cat > "Tests/README.md" << 'EOF'
# Tests

This directory contains unit tests and UI tests for your iOS application.

## Structure

- `UnitTests/` - Unit tests for business logic
- `UITests/` - UI automation tests
- `TestUtilities/` - Shared test utilities and helpers

## Running Tests

1. Open your project in Xcode
2. Use Cmd+U to run all tests
3. Use Test Navigator to run specific tests
EOF

    cat > "Documentation/instructions.md" << EOF
# $PROJECT_NAME - iOS Development Instructions

## Project Setup

1. **Create Xcode Project**:
   - Open Xcode
   - Choose "Create a new Xcode project"
   - Select "iOS" → "App"
   - Use the following settings:
     - Product Name: $PROJECT_NAME
     - Interface: SwiftUI (recommended) or Storyboard
     - Language: Swift
     - Use Core Data: (choose based on your needs)
     - Include Tests: Yes

2. **Project Organization**:
   - Move your source files to the \`Sources/\` directory
   - Place assets in \`Resources/\`
   - Keep tests in \`Tests/\`

3. **Development Workflow**:
   - Use Git for version control (already initialized)
   - Follow iOS development best practices
   - Test on device and simulator regularly

## Architecture Recommendations

### SwiftUI (Recommended)
- Use MVVM architecture pattern
- Leverage \`@StateObject\`, \`@ObservedObject\`, and \`@EnvironmentObject\`
- Create reusable components
- Use \`@Published\` properties in ViewModels

### UIKit (Alternative)
- Use MVC or MVVM architecture
- Implement proper delegation patterns
- Use Storyboards or programmatic UI as preferred

## Common Tasks

### Adding New Features
1. Create new SwiftUI views in \`Sources/Views/\`
2. Add corresponding models in \`Sources/Models/\`
3. Create services for data handling in \`Sources/Services/\`
4. Write unit tests in \`Tests/UnitTests/\`

### Managing Dependencies
- Use Swift Package Manager (recommended)
- Add packages via Xcode → File → Add Packages
- Popular packages: Alamofire, Kingfisher, Combine

### App Store Preparation
1. Configure app icons and launch screens
2. Set up proper bundle identifiers
3. Configure signing certificates
4. Test on multiple devices
5. Submit for App Store review

## Resources

- [Apple Developer Documentation](https://developer.apple.com/documentation/)
- [SwiftUI Tutorials](https://developer.apple.com/tutorials/swiftui)
- [iOS App Development Guidelines](https://developer.apple.com/design/human-interface-guidelines/)

## Getting Help

- Check Apple Developer Forums
- Review iOS development best practices
- Use Xcode's built-in documentation (Option+Click on APIs)
EOF

    # Create .gitignore for iOS projects
    cat > ".gitignore" << 'EOF'
# Xcode
#
# gitignore contributors: remember to update Global/Xcode.gitignore, Objective-C.gitignore & Swift.gitignore

## User settings
xcuserdata/

## compatibility with Xcode 8 and earlier (ignoring not required starting Xcode 9)
*.xcscmblueprint
*.xccheckout

## compatibility with Xcode 3 and earlier (ignoring not required starting Xcode 4)
build/
DerivedData/
*.moved-aside
*.pbxuser
!default.pbxuser
*.mode1v3
!default.mode1v3
*.mode2v3
!default.mode2v3
*.perspectivev3
!default.perspectivev3

## Obj-C/Swift specific
*.hmap

## App packaging
*.ipa
*.dSYM.zip
*.dSYM

## Playgrounds
timeline.xctimeline
playground.xcworkspace

# Swift Package Manager
#
# Add this line if you want to avoid checking in source code from Swift Package Manager dependencies.
# Packages/
# Package.pins
# Package.resolved
# *.xcodeproj
#
# Xcode automatically generates this directory with a .xcworkspacedata file and xcuserdata
# hence it is not needed unless you have added a package configuration file to your project
# .swiftpm

.build/

# CocoaPods
#
# We recommend against adding the Pods directory to your .gitignore. However
# you should judge for yourself, the pros and cons are mentioned at:
# https://guides.cocoapods.org/using/using-cocoapods.html#should-i-check-the-pods-directory-into-source-control
#
# Pods/
#
# Add this line if you want to avoid checking in source code from the CocoaPods dependencies.
# Pods/
# Podfile.lock

# Carthage
#
# Add this line if you want to avoid checking in source code from Carthage dependencies.
# Carthage/Checkouts

Carthage/Build/

# Accio dependency management
Dependencies/
.accio/

# fastlane
#
# It is recommended to not store the screenshots in the git repo.
# Instead, use fastlane to re-generate the screenshots whenever they are needed.
# For more information about the recommended setup visit:
# https://docs.fastlane.tools/best-practices/source-control/

fastlane/report.xml
fastlane/Preview.html
fastlane/screenshots/**/*.png
fastlane/test_output

# Code Injection
#
# After new code Injection tools there's a generated folder /iOSInjectionProject
# https://github.com/johnno1962/injectionforxcode

iOSInjectionProject/

# General
.DS_Store
.AppleDouble
.LSOverride

# Icon must end with two \r
Icon


# Thumbnails
._*

# Files that might appear in the root of a volume
.DocumentRevisions-V100
.fseventsd
.Spotlight-V100
.TemporaryItems
.Trashes
.VolumeIcon.icns
.com.apple.timemachine.donotpresent

# Directories potentially created on remote AFP share
.AppleDB
.AppleDesktop
Network Trash Folder
Temporary Items
.apdisk
EOF
}

# Function to create CLAUDE.md for Xcode projects
create_xcode_claude_md() {
    print_status "Creating CLAUDE.md for Xcode project"
    
    cat > CLAUDE.md << EOF
# $PROJECT_NAME - iOS Project

This is an iOS project created with new-project.sh on $(date +"%Y-%m-%d").

## Project Overview

**Project Name**: $PROJECT_NAME
**Project Type**: iOS Application
**Template Used**: $TEMPLATE_CHOICE
**Created**: $(date +"%Y-%m-%d %H:%M:%S")

## Getting Started

🚀 **IMPORTANT**: To get started with this project, read the \`Documentation/instructions.md\` file for detailed setup instructions.

## Project Structure

### iOS Application Structure
- **Technology**: iOS (Swift/SwiftUI)
- **Development Environment**: Xcode
- **Target Platform**: iOS devices and simulator

### Directory Structure:
- \`Sources/\`: Main source code directory
  - \`App/\`: App delegate and main app files
  - \`Views/\`: SwiftUI views or UIKit view controllers
  - \`Models/\`: Data models and business logic
  - \`Services/\`: Network and data services
  - \`Utilities/\`: Helper functions and extensions
- \`Resources/\`: App resources (images, assets, localizations)
- \`Tests/\`: Unit tests and UI tests
- \`Documentation/\`: Project documentation and instructions

## Development Workflow

1. **Initial Setup**:
   - Read \`Documentation/instructions.md\` for detailed setup steps
   - Open Xcode and create new project in this directory
   - Configure project settings and bundle identifier

2. **Development Process**:
   - Use Xcode for development and debugging
   - Follow iOS development best practices
   - Test on both simulator and physical devices
   - Use Git for version control (already initialized)

3. **Architecture Guidelines**:
   - **SwiftUI (Recommended)**: Use MVVM pattern with @StateObject and @ObservedObject
   - **UIKit (Alternative)**: Use MVC or MVVM with proper delegation
   - Keep business logic separate from UI code
   - Use dependency injection for testability

## Common Development Tasks

### Adding New Features:
1. Create SwiftUI views in \`Sources/Views/\`
2. Add data models in \`Sources/Models/\`
3. Implement services in \`Sources/Services/\`
4. Write corresponding tests in \`Tests/\`

### Managing Dependencies:
- Use Swift Package Manager (preferred)
- Add packages via Xcode → File → Add Packages
- Common packages: Alamofire, Kingfisher, Combine

### Testing:
- Write unit tests for business logic
- Create UI tests for user interactions
- Run tests with Cmd+U in Xcode
- Maintain good test coverage

### App Store Preparation:
1. Configure app icons and launch screens
2. Set up proper bundle identifier and signing
3. Test on multiple device sizes
4. Prepare app screenshots and metadata
5. Submit for App Store review

## Development Guidelines

### Code Standards:
- Follow Swift naming conventions
- Use meaningful variable and function names
- Add documentation comments for public APIs
- Keep functions focused and small
- Use extensions to organize code

### Performance:
- Profile with Instruments regularly
- Optimize image assets and loading
- Use lazy loading for large datasets
- Monitor memory usage and avoid leaks

### Security:
- Never hardcode sensitive data
- Use Keychain for secure storage
- Validate user inputs properly
- Follow iOS security best practices

## Resources

- **Apple Documentation**: [developer.apple.com/documentation](https://developer.apple.com/documentation/)
- **SwiftUI Tutorials**: [developer.apple.com/tutorials/swiftui](https://developer.apple.com/tutorials/swiftui)
- **HIG Guidelines**: [developer.apple.com/design/human-interface-guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- **Swift.org**: [swift.org](https://swift.org/)

## Next Steps

1. **READ**: \`Documentation/instructions.md\` for detailed setup instructions
2. **Setup**: Create Xcode project following the instructions
3. **Develop**: Start building your iOS application
4. **Test**: Write and run tests regularly
5. **Deploy**: Prepare for App Store submission when ready

---

*This CLAUDE.md file was generated automatically by new-project.sh*
*For detailed setup instructions, please read \`Documentation/instructions.md\`*
EOF
}

# Function to create GitHub repository
create_github_repo() {
    if [[ "$CREATE_GITHUB_REPO" != "yes" ]]; then
        return 0
    fi
    
    print_header "Creating GitHub Repository"
    
    if ! command -v gh &> /dev/null; then
        print_warning "GitHub CLI not available, skipping repo creation"
        return 0
    fi
    
    print_status "Creating GitHub repository: $PROJECT_NAME"
    
    # Create GitHub repo
    if gh repo create "$PROJECT_NAME" --public --description "Generated with new-project.sh" --source=. --remote=origin --push; then
        print_status "GitHub repository created and pushed successfully"
    else
        print_warning "Failed to create GitHub repository"
    fi
}

# Function to make initial commit
make_initial_commit() {
    print_header "Making Initial Commit"
    
    # Add all files
    git add .
    
    # Create initial commit
    git commit -m "Initial commit: $PROJECT_TYPE project created with new-project.sh

🤖 Generated with new-project.sh

Co-Authored-By: Claude <noreply@anthropic.com>"
    
    print_status "Initial commit created"
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -name)
            PROJECT_NAME="$2"
            shift 2
            ;;
        -template)
            TEMPLATE_CHOICE="$2"
            shift 2
            ;;
        -no-github)
            CREATE_GITHUB_REPO="no"
            shift
            ;;
        -h|--help)
            show_usage
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            exit 1
            ;;
    esac
done

# Main execution
print_header "New Project Setup"

# Validate inputs
if [[ -z "$PROJECT_NAME" ]] || [[ -z "$TEMPLATE_CHOICE" ]]; then
    print_error "Both -name and -template are required"
    show_usage
    exit 1
fi

validate_project_name
validate_template
determine_project_type
check_dependencies

# Create project based on type
case "$PROJECT_TYPE" in
    "web-page")
        create_webpage_project
        ;;
    "xcode")
        create_xcode_project
        ;;
    *)
        print_error "Invalid project type: $PROJECT_TYPE"
        print_error "Supported types: web-page, xcode"
        exit 1
        ;;
esac

# Make initial commit
make_initial_commit

# Create GitHub repo if requested
create_github_repo

print_header "Project Setup Complete"
print_status "Project created at: $PARENT_DIR/$PROJECT_NAME"
print_status "Project type: $PROJECT_TYPE"
if [[ "$PROJECT_TYPE" == "web-page" ]]; then
    print_status "Template used: $TEMPLATE_CHOICE"
fi

echo ""
print_status "Next steps:"
echo "  cd $PARENT_DIR/$PROJECT_NAME"
if [[ "$PROJECT_TYPE" == "web-page" ]]; then
    if [[ "$TEMPLATE_CHOICE" == "markforchange" ]]; then
        echo "  quarto preview  # Preview the site with live reload"
        echo "  # Edit .qmd files to customize content"
    else
        echo "  # Open index.html in browser or use Live Server extension"
        echo "  # Edit HTML/CSS/JS files directly to customize your site"
    fi
elif [[ "$PROJECT_TYPE" == "xcode" ]]; then
    echo "  # READ Documentation/instructions.md for detailed setup steps"
    echo "  # Open Xcode and create new iOS project in this directory"
    echo "  # Follow the instructions to configure your iOS app"
fi
echo "  # Start developing your project!"