

from pydantic import BaseModel
from typing import Optional

class TaskModel(BaseModel):
    id: int
    title: str
    category: Optional[str] = "Personal"
    priority: Optional[str] = "medium"
    completed: bool = Fal
  se
