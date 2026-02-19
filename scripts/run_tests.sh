#!/usr/bin/env bash

# run_tests.sh [project-path]
# Discovers and runs available tests. Reports results.
# Does NOT fail on test failures — just reports.

PROJECT_PATH="${1:-.}"
cd "$PROJECT_PATH"

echo "=== Test Runner ==="
echo ""

FOUND=0

# --- Newman / Postman ---
COLLECTION=$(find . -maxdepth 3 -name "*.postman_collection.json" -o -name "collection.json" 2>/dev/null | head -1)
if [[ -n "$COLLECTION" ]]; then
    FOUND=1
    echo "📬 Postman Collection: $COLLECTION"
    if command -v newman &>/dev/null; then
        ENV_FILE=$(find . -maxdepth 3 -name "*.postman_environment.json" -o -name "environment.json" 2>/dev/null | head -1)
        NEWMAN_ARGS=(run "$COLLECTION")
        [[ -n "$ENV_FILE" ]] && NEWMAN_ARGS+=(-e "$ENV_FILE")

        newman "${NEWMAN_ARGS[@]}" --reporters cli 2>&1 | tail -20
        echo ""
    else
        echo "  ⚠ newman not installed. Install: npm install -g newman"
        echo ""
    fi
fi

# --- dotnet test ---
CSPROJ=$(find . -maxdepth 4 -name "*.csproj" 2>/dev/null | head -1)
if [[ -n "$CSPROJ" ]]; then
    # Check if there's a test project
    TEST_PROJ=$(find . -maxdepth 4 -name "*Test*.csproj" -o -name "*test*.csproj" 2>/dev/null | head -1)
    if [[ -n "$TEST_PROJ" ]]; then
        FOUND=1
        echo "🧪 .NET Tests: $TEST_PROJ"
        if command -v dotnet &>/dev/null; then
            dotnet test "$(dirname "$TEST_PROJ")" --verbosity minimal 2>&1 | tail -15
            echo ""
        else
            echo "  ⚠ dotnet not found"
            echo ""
        fi
    fi
fi

# --- npm test ---
if [[ -f "package.json" ]] || [[ -f "frontend/package.json" ]]; then
    PKG_DIR="."
    [[ -f "frontend/package.json" ]] && PKG_DIR="frontend"

    HAS_TEST=$(python3 -c "
import json
d=json.load(open('$PKG_DIR/package.json'))
scripts=d.get('scripts',{})
t=scripts.get('test','')
print('yes' if t and 'no test' not in t.lower() else 'no')
" 2>/dev/null || echo "no")

    if [[ "$HAS_TEST" == "yes" ]]; then
        FOUND=1
        echo "⚛️  Frontend Tests: $PKG_DIR"
        if command -v npm &>/dev/null; then
            (cd "$PKG_DIR" && npm test -- --watchAll=false 2>&1 | tail -15) || true
            echo ""
        else
            echo "  ⚠ npm not found"
            echo ""
        fi
    fi
fi

# --- Summary ---
if [[ $FOUND -eq 0 ]]; then
    echo "No tests found."
    echo ""
    echo "Expected locations:"
    echo "  Postman: *.postman_collection.json"
    echo "  .NET:    *Test*.csproj"
    echo "  React:   package.json with test script"
fi
