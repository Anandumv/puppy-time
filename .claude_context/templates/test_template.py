def test_get_tasks(client, user_token):
    response = client.get("/api/tasks", headers={"Authorization": f"Bearer {user_token}"})
    assert response.status_code == 200
    assert isinstance(response.json(), list)