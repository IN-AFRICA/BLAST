from rest_framework.exceptions import APIException


class ErreurMetier(APIException):
    def __init__(self, code: str, status: int = 409):
        super().__init__(detail=code, code=code)
        self.status_code = status
