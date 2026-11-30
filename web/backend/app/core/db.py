# web/backend/app/core/db.py

from app.database import AsyncSessionLocal, Base, engine


async def get_db():
    async with AsyncSessionLocal() as session:
        yield session

