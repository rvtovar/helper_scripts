#!/opt/homebrew/bin/bash

set -e

# ---- Colors ----
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

compose_file="$HOME/scripts/cpp_cons/docker-compose.yml"
project_dir="$(pwd)"

# Check if docker compose is installed
if ! command -v docker &>/dev/null; then
  echo "docker could not be found"
  exit 1
fi

if ! docker compose version &>/dev/null; then
  echo "docker compose could not be found"
  exit 1
fi

# ---- Clean up SSH tunnel on exit ----
cleanup() {
  echo -e "${RED}Bringing down Docker Compose...${NC}"
  docker compose -f $compose_file down

  echo -e "${GREEN}Cleanup complete.${NC}"
}
trap cleanup EXIT

# Run docker compose using the external compose file, mounting the current directory
PROJECT_DIR="$project_dir" docker compose -f "$compose_file" up -d dev

echo "Container started. You can now exec into it with:"
docker exec -it gcc-clang-dev bash
