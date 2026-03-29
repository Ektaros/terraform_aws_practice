import logging
import os
import random
from contextlib import asynccontextmanager

import httpx
from fastapi import Depends, FastAPI
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.exc import SQLAlchemyError

from database import Base, WRITE_DATABASE_URL, write_engine, get_write_session, get_read_session
from models import Test
from schemas import ItemCreate, ItemResponse

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI):
    try:
        async with write_engine.begin() as conn:
            await conn.run_sync(Base.metadata.create_all)
        logger.info("Database connected and tables ready")
    except (SQLAlchemyError, OSError) as e:
        raise RuntimeError(
            f"Failed to connect to the database. "
            f"DATABASE_URL={WRITE_DATABASE_URL}\n" # easier debug
            f"Details: {e}"
        ) from e
    yield
    await write_engine.dispose()


app = FastAPI(lifespan=lifespan)


async def get_instance_id() -> str:
    meta_uri = os.getenv("ECS_CONTAINER_METADATA_URI_V4")
    if not meta_uri:
        return "local-dev"
    async with httpx.AsyncClient() as client:
        data = (await client.get(f"{meta_uri}/task", timeout=1)).json()
    task_arn = data.get("TaskARN", "")
    return task_arn.split("/")[-1] if task_arn else "unknown"


@app.get("/whoami")
async def whoami() -> dict:
    return {"instance": await get_instance_id()}


@app.get("/health")
async def health() -> dict:
    return {"status": "ok"}


@app.post("/items", response_model=ItemResponse, status_code=201)
async def add_item(
    item: ItemCreate,
    session: AsyncSession = Depends(get_write_session),
) -> Test:
    logger.info("Adding item: data=%r", item.data)
    db_item = Test(data=item.data, random_value=random.random())
    session.add(db_item)
    await session.commit()
    await session.refresh(db_item)
    logger.info("Item added: id=%d random_value=%f", db_item.id, db_item.random_value)
    return db_item


@app.get("/items", response_model=list[ItemResponse])
async def get_items(session: AsyncSession = Depends(get_read_session)) -> list[Test]:
    logger.info("Fetching all items")
    result = await session.execute(select(Test))
    items = list(result.scalars().all())
    logger.info("Returning %d items", len(items))
    return items
