from datetime import datetime

from pydantic import BaseModel


class ItemCreate(BaseModel):
    data: str


class ItemResponse(BaseModel):
    id: int
    data: str
    random_value: float
    created_at: datetime

    model_config = {"from_attributes": True}
