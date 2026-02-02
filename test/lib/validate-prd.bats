#!/usr/bin/env bats
# Tests for lib/validate-prd.sh

load ../test_helper

setup() {
    # Backup the real prd.json
    if [ -f "prd.json" ]; then
        cp prd.json prd.json.test-backup
    fi
}

teardown() {
    # Restore the real prd.json
    if [ -f "prd.json.test-backup" ]; then
        mv prd.json.test-backup prd.json
    fi
}

# ============================================================================
# Valid PRD Tests
# ============================================================================

@test "validate-prd: accepts minimal valid prd.json" {
    cat > prd.json <<'EOF'
{
  "project": "Test Project",
  "version": "1.0.0",
  "qualityChecks": ["echo test"],
  "userStories": []
}
EOF

    run bash lib/validate-prd.sh
    [ "$status" -eq 0 ]
}

@test "validate-prd: accepts prd.json with complete user stories" {
    cat > prd.json <<'EOF'
{
  "project": "Test Project",
  "version": "1.0.0",
  "qualityChecks": ["echo test"],
  "userStories": [
    {
      "id": "US-001",
      "title": "Test Story",
      "description": "Test description",
      "priority": "high",
      "complexity": "medium",
      "category": "feature",
      "acceptanceCriteria": ["Criterion 1"],
      "dependencies": [],
      "passes": false
    }
  ]
}
EOF

    run bash lib/validate-prd.sh
    [ "$status" -eq 0 ]
}

# ============================================================================
# Invalid PRD Tests
# ============================================================================

@test "validate-prd: rejects malformed JSON" {
    cat > prd.json <<'EOF'
{
  "project": "Test Project"
  "version": "1.0.0"
}
EOF

    run bash lib/validate-prd.sh
    [ "$status" -ne 0 ]
}

@test "validate-prd: rejects missing project field" {
    cat > prd.json <<'EOF'
{
  "version": "1.0.0",
  "qualityChecks": [],
  "userStories": []
}
EOF

    run bash lib/validate-prd.sh
    [ "$status" -ne 0 ]
}

@test "validate-prd: rejects missing version field" {
    cat > prd.json <<'EOF'
{
  "project": "Test",
  "qualityChecks": [],
  "userStories": []
}
EOF

    run bash lib/validate-prd.sh
    [ "$status" -ne 0 ]
}

@test "validate-prd: rejects duplicate story IDs" {
    cat > prd.json <<'EOF'
{
  "project": "Test Project",
  "version": "1.0.0",
  "qualityChecks": [],
  "userStories": [
    {
      "id": "US-001",
      "title": "Story 1",
      "passes": false
    },
    {
      "id": "US-001",
      "title": "Story 2",
      "passes": false
    }
  ]
}
EOF

    run bash lib/validate-prd.sh
    [ "$status" -ne 0 ]
    [[ "$output" =~ "duplicate" ]] || [[ "$output" =~ "Duplicate" ]]
}

# ============================================================================
# Story ID Format Tests
# ============================================================================

@test "validate-prd: accepts standard story ID US-001" {
    cat > prd.json <<'EOF'
{
  "project": "Test",
  "version": "1.0.0",
  "qualityChecks": [],
  "userStories": [
    {
      "id": "US-001",
      "title": "Test",
      "description": "Test description",
      "priority": "high",
      "complexity": "simple",
      "category": "feature",
      "acceptanceCriteria": ["Test"],
      "dependencies": [],
      "passes": false
    }
  ]
}
EOF

    run bash lib/validate-prd.sh
    [ "$status" -eq 0 ]
}

@test "validate-prd: accepts extended story ID US-029a" {
    cat > prd.json <<'EOF'
{
  "project": "Test",
  "version": "1.0.0",
  "qualityChecks": [],
  "userStories": [
    {
      "id": "US-029a",
      "title": "Test",
      "description": "Test description",
      "priority": "high",
      "complexity": "simple",
      "category": "feature",
      "acceptanceCriteria": ["Test"],
      "dependencies": [],
      "passes": false
    }
  ]
}
EOF

    run bash lib/validate-prd.sh
    [ "$status" -eq 0 ]
}

@test "validate-prd: rejects invalid story ID format" {
    cat > prd.json <<'EOF'
{
  "project": "Test",
  "version": "1.0.0",
  "qualityChecks": [],
  "userStories": [
    {"id": "INVALID-001", "title": "Test", "passes": false}
  ]
}
EOF

    run bash lib/validate-prd.sh
    [ "$status" -ne 0 ]
}
