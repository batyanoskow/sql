from app.my_project import create_app


def test_create_app():
    app = create_app()
    assert app is not None
