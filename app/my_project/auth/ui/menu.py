from app.my_project.auth.service.movie_service import MovieService


def show_movies():
    for dto in MovieService.get_all_movies():
        print(dto.to_dict())
