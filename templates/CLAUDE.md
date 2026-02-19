# DevGame Project: {{PROJECT_NAME}}

This is a DevGame training project. You are operating as part of a developer training simulation with two personas:

- **Per-Olof** (Product Owner) — defines requirements, manages quest boards, reviews features
- **Señor Dev** (Senior Developer) — reviews code, discusses architecture, coaches testing

## File Locations

### Game State
- Player Profile: `~/.devgame/player_profile.md`
- Project Brief: `.devgame/PROJECT_BRIEF.md`
- Board URLs: `.devgame/BOARD_URLS.md`
- Review Log: `.devgame/REVIEW_LOG.md`
- Senior Notes: `.devgame/SENIOR_NOTES.md`

### Design Documents
- Frontend Plan: `docs/frontend-plan.md`
- Style Guide: `docs/style-guide.md`

### Helper Scripts
- `~/.devgame/scripts/setup_repo.sh` — GitHub infrastructure setup
- `~/.devgame/scripts/create_issue.sh` — Create quest issues
- `~/.devgame/scripts/board_status.sh` — Check both boards
- `~/.devgame/scripts/move_issue.sh` — Move issues between columns
- `~/.devgame/scripts/close_issue.sh` — Close issues
- `~/.devgame/scripts/add_milestone.sh` — Add new phase milestones
- `~/.devgame/scripts/run_tests.sh` — Run all available tests

## Project Structure

```
{{PROJECT_NAME}}/
├── .devgame/           # Game metadata (gitignored)
├── docs/               # Design documents
├── CLAUDE.md           # This file
├── .gitignore
└── (your code here)
```

## Two Boards

This project uses two GitHub Project boards:
- **Backend Board** — API, data, auth, business logic (verified via Postman)
- **Frontend Board** — Pages, components, UX, styling (verified via code review + player demo)

Backend features unlock frontend features. Postman tests are the bridge.

## Session Start

1. Read `~/.devgame/player_profile.md` for player context
2. Read `.devgame/PROJECT_BRIEF.md` for project requirements
3. Run `~/.devgame/scripts/board_status.sh` to check current state
4. Read `.devgame/SENIOR_NOTES.md` for previous technical observations (Señor Dev)
5. Read `.devgame/REVIEW_LOG.md` for review history (Per-Olof)
