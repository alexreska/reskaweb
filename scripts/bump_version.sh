#!/bin/bash

# Version Bump Script for JetLagCrew Mobile App
# Usage: ./scripts/bump_version.sh [major|minor|patch|build]
# Examples:
#   ./scripts/bump_version.sh patch   # 1.5.5+19 -> 1.5.6+20
#   ./scripts/bump_version.sh minor   # 1.5.5+19 -> 1.6.0+20
#   ./scripts/bump_version.sh major   # 1.5.5+19 -> 2.0.0+20
#   ./scripts/bump_version.sh build   # 1.5.5+19 -> 1.5.5+20

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

TYPE=${1:-patch}  # Default to patch if not specified

# Validate input
if [[ ! "$TYPE" =~ ^(major|minor|patch|build)$ ]]; then
  echo -e "${RED}Error: Invalid version type. Use: major, minor, patch, or build${NC}"
  exit 1
fi

echo -e "${YELLOW}Bumping $TYPE version...${NC}"

# Get current version from pubspec.yaml
CURRENT_VERSION=$(grep '^version:' pubspec.yaml | awk '{print $2}')
echo -e "Current version: ${GREEN}$CURRENT_VERSION${NC}"

# Split version and build number
VERSION_NUMBER=$(echo $CURRENT_VERSION | cut -d'+' -f1)
BUILD_NUMBER=$(echo $CURRENT_VERSION | cut -d'+' -f2)

# Split version into components
IFS='.' read -ra VERSION_PARTS <<< "$VERSION_NUMBER"
MAJOR="${VERSION_PARTS[0]}"
MINOR="${VERSION_PARTS[1]}"
PATCH="${VERSION_PARTS[2]}"

# Bump appropriate component
case $TYPE in
  major)
    MAJOR=$((MAJOR + 1))
    MINOR=0
    PATCH=0
    BUILD_NUMBER=$((BUILD_NUMBER + 1))
    ;;
  minor)
    MINOR=$((MINOR + 1))
    PATCH=0
    BUILD_NUMBER=$((BUILD_NUMBER + 1))
    ;;
  patch)
    PATCH=$((PATCH + 1))
    BUILD_NUMBER=$((BUILD_NUMBER + 1))
    ;;
  build)
    BUILD_NUMBER=$((BUILD_NUMBER + 1))
    ;;
esac

NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}+${BUILD_NUMBER}"
echo -e "New version: ${GREEN}$NEW_VERSION${NC}"

# Update pubspec.yaml
sed -i.bak "s/^version: .*/version: $NEW_VERSION/" pubspec.yaml
rm pubspec.yaml.bak  # Remove backup file

echo -e "${GREEN}✓ Updated pubspec.yaml${NC}"

# Git operations
read -p "Commit and tag this version? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  git add pubspec.yaml
  git commit -m "chore: bump version to $NEW_VERSION"
  git tag "v$NEW_VERSION"
  echo -e "${GREEN}✓ Created commit and tag v$NEW_VERSION${NC}"
  echo -e "${YELLOW}Don't forget to push: git push origin main --tags${NC}"
fi

echo -e "${GREEN}Done!${NC}"
