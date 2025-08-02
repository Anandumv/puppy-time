@router.get("/api/tasks", response_model=List[TaskOut])
def get_tasks(user: User = Depends(get_current_user)):
    return task_service.get_tasks_for_user(user.id)