#!/opt/homebrew/bin/bash

# Usage: ./new_cpp_project.sh <ProjectName> <C++Version> [prod]
if [ -z "$1" ]; then
	echo "Usage: $0 <ProjectName> [prod]"
	echo "Example: $0 MyProject"
	exit 1
fi

PROJECT_NAME=$1
CPP_VERSION=23
BUILD_TYPE="Debug"
if [ "$2" = "prod" ]; then
	BUILD_TYPE="Release"
fi
VCPKG_PATH="$HOME/Applications/vcpkg"

# Create project directory structure
mkdir -p "$PROJECT_NAME/src"
cd "$PROJECT_NAME" || exit

sourceDir="/workspace"
presetName="docker-cpp"

# Create vcpkg.json manifest
cat <<EOL >vcpkg.json
{
  "name": "$PROJECT_NAME",
  "version-string": "0.1.0",
  "dependencies": [
    "fmt"
  ]
}
EOL

# Create CMakeLists.txt
cat <<EOL >CMakeLists.txt
cmake_minimum_required(VERSION 4.0)

project($PROJECT_NAME VERSION 1.0)

#Require C++23
set(CXX_STANDARD_REQUIRED ON) #Make C++23 a hard requirement
set(CMAKE_CXX_STANDARD 23) # Default C++ standard for targets
set(CMAKE_CXX_SCAN_FOR_MODULES ON)


find_package(fmt CONFIG REQUIRED)


add_library(${PROJECT_NAME}_lib STATIC)
target_sources(${PROJECT_NAME}_lib PUBLIC
    FILE_SET modules TYPE CXX_MODULES FILES
    src/utilities.ixx
)
target_compile_features(${PROJECT_NAME}_lib PUBLIC cxx_std_23)
target_link_libraries(${PROJECT_NAME}_lib PUBLIC fmt::fmt)

add_executable(${PROJECT_NAME}
    src/main.cpp
)

target_link_libraries(${PROJECT_NAME} PRIVATE ${PROJECT_NAME}_lib fmt::fmt)
EOL

cat <<EOL >CMakePresets.json
{
  "version": 3,
  "cmakeMinimumRequired": {
    "major": 4,
    "minor": 0
  },
  "configurePresets": [
    {
      "name": "cpp-dev",
      "displayName": "Docker toolchain + vcpkg",
      "generator": "Ninja",
      "description": "Use CLion Docker toolchain and vcpkg toolchain file",
      "binaryDir": "build",
      "cacheVariables": {
        "CMAKE_C_COMPILER": "clang-21",
        "CMAKE_CXX_COMPILER": "clang++-21",
        "CMAKE_BUILD_TYPE": "Debug",
        "CMAKE_TOOLCHAIN_FILE": "/opt/vcpkg/scripts/buildsystems/vcpkg.cmake"
      }
    }
  ],
   "buildPresets": [
    {
      "name": "default",
      "configurePreset": "cpp-dev",
      "description": "Build with default options"
    }
  ] 
}
EOL

# Create a module interface file (utilities.ixx)
cat <<EOL >src/utilities.ixx
module;
#include <fmt/format.h>
export module utilities;

export int add(int a, int b) { return a + b; }

export void greet() { fmt::println("Hello from the utilities module!"); }
EOL

# Create a main.cpp file using fmt and modules
cat <<EOL >src/main.cpp
#include <fmt/format.h>
import utilities;
int main() {
  fmt::println("Hello, hello with C++23 and modules!");
  fmt::println("3 + 4 = {}", add(3, 4));
  return 0;
}
EOL

cat <<EOL >.clangd
CompileFlags:
  Add: [-std=c++23, -fmodules, -I./include]
EOL

cat <<EOL >bootstrap.sh
#!/bin/bash
#boostrap projects

cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON --preset cpp-dev

EOL

cat <<EOL >.clang-format
BasedOnStyle: LLVM
IndentWidth: 4
TabWidth: 4
UseTab: Never
ColumnLimit: 100
AllowShortIfStatementsOnASingleLine: false
BreakBeforeBraces: Allman
SortIncludes: true
SpaceAfterCStyleCast: true
AlignConsecutiveAssignments: true
AlignConsecutiveDeclarations: true
AlignOperands: true
EOL

chmod +x bootstrap.sh

cat <<EOL >.env
PROJECT_NAME=$PROJECT_NAME
CPP_VERSION=$CPP_VERSION
BUILD_TYPE=$BUILD_TYPE
VCPKG_PATH=$VCPKG_PATH
EOL

# Initialize git repository
git init
cat <<EOL >.gitignore
# Ignore build directory
CMakeFiles/
build/
.cache
.git
build_errors.log
.env
EOL

git add .
git commit -m "Initial commit for $PROJECT_NAME"

echo "Project $PROJECT_NAME created successfully with C++$CPP_VERSION (modules enabled) in $BUILD_TYPE mode!"
echo "Don't forget to run: vcpkg install in your project directory to install dependencies."
