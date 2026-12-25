from fastapi import APIRouter

router = APIRouter()


@router.get("/")
def root():
    return {"service": "CloudTasks", "version": "0.4.2"}


@router.get("/health")
def health():
    return {"status": "ok"}


@router.get("/about")
def about():
    return {
        "service": "CloudTasks",
        "purpose": "Учебный сервис управления задачами | Containerized CloudTasks 0.4.2",
        "stage": "Первое серверное приложение",
    }


@router.get("/info")
def info():
    return {
        "project": "CloudTasks",
        "author": "mk-99Tamirlan",
        "lesson": 4,
        "description": "Учебное облачное приложение CloudTasks",
    }
