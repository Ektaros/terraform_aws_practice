import os

from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine
from sqlalchemy.orm import DeclarativeBase


def _build_url(host: str) -> str:
    port = os.getenv("DB_PORT", "5432")
    name = os.getenv("DB_NAME", "appdb")
    user = os.getenv("DB_USERNAME", "appuser")
    password = os.getenv("DB_PASSWORD", "app12345")
    return f"postgresql+asyncpg://{user}:{password}@{host}:{port}/{name}"


WRITE_HOST = os.getenv("DB_WRITE_HOST", "localhost")
READ_HOST = os.getenv("DB_READ_HOST", WRITE_HOST)

WRITE_DATABASE_URL = _build_url(WRITE_HOST)
READ_DATABASE_URL = _build_url(READ_HOST)

write_engine = create_async_engine(WRITE_DATABASE_URL, echo=True)
read_engine = create_async_engine(READ_DATABASE_URL, echo=True)

write_session_maker = async_sessionmaker(write_engine, expire_on_commit=False)
read_session_maker = async_sessionmaker(read_engine, expire_on_commit=False)


class Base(DeclarativeBase):
    pass


async def get_write_session() -> AsyncSession:
    async with write_session_maker() as session:
        yield session


async def get_read_session() -> AsyncSession:
    async with read_session_maker() as session:
        yield session
