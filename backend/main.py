
from fastapi import FastAPI
from pydantic import BaseModel
from typing import List

app = FastAPI(
    title="Benk App API",
    version="1.0.0"
)

class Task(BaseModel):
    id: int
    title: str
    category: str = "Personal"
    priority: str = "medium"
    completed: bool = False

tasks: List[Task] = []

@app.get("/")
def home():
    return {
        "message": "Welcome to Benk App API"
    }

@app.get("/tasks")
def get_tasks():
    return tasks

@app.post("/tasks")
def add_task(task: Task):
    tasks.append(task)
    return task

@app.delete("/tasks/{task_id}")
def delete_task(task_id: int):
    global tasks
    tasks = [t for t in tasks if t.id != task_id]
    return {"message": "Task deleted"}

