from typing import Annotated, Literal

from fastapi import APIRouter, Path, Response

from app.api.dependencies import DB, CurrentUser
from app.schemas.task import TaskInput, TaskOut
from app.services import tasks as service


router = APIRouter(prefix="/tasks", tags=["Tasks"])

TaskId = Annotated[int, Path(gt=0)]
TaskStatus = Literal["new", "in_progress", "done"]


@router.get("", response_model=list[TaskOut])
def list_tasks(
    db: DB,
    user: CurrentUser,
    status: TaskStatus | None = None,
):
    return service.list_tasks(db, status, user)


@router.post(
    "",
    response_model=TaskOut,
    status_code=201,
    responses={409: {"description": "Database conflict"}},
)
def create_task(payload: TaskInput, db: DB, user: CurrentUser):
    return service.create_task(db, payload, user)


@router.get(
    "/{task_id}",
    response_model=TaskOut,
    responses={
        403: {"description": "Task access forbidden"},
        404: {"description": "Task not found"},
    },
)
def read_task(task_id: TaskId, db: DB, user: CurrentUser):
    return service.find_task(db, task_id, user)


@router.put(
    "/{task_id}",
    response_model=TaskOut,
    responses={
        403: {"description": "Task access forbidden"},
        404: {"description": "Task not found"},
        409: {"description": "Database conflict"},
    },
)
def replace_task(
    task_id: TaskId,
    payload: TaskInput,
    db: DB,
    user: CurrentUser,
):
    return service.replace_task(db, task_id, payload, user)


@router.delete(
    "/{task_id}",
    status_code=204,
    response_class=Response,
    responses={
        403: {"description": "Task access forbidden"},
        404: {"description": "Task not found"},
        409: {"description": "Database conflict"},
    },
)
def delete_task(task_id: TaskId, db: DB, user: CurrentUser):
    service.delete_task(db, task_id, user)
    return Response(status_code=204)
