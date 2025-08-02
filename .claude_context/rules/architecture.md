# Architecture Rules

**Flutter:**
- Use CLEAN architecture
- Each feature has: `data/`, `domain/`, `presentation/`
- Widgets must be reusable and stateless unless needed
- Logic goes in controllers or view models

**Python:**
- API routes → Services → Repositories
- DB access only via repository layer
- All endpoints must have request/response Pydantic models
- Tests for all features