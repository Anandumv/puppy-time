Create SQLAlchemy model `Task`:

- id: UUID
- title: str
- project_id: UUID (FK)
- created_at: datetime
- status: Enum (todo, in_progress, done)

Also include Pydantic schema.