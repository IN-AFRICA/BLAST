from rest_framework.permissions import BasePermission


class DroitRequis(BasePermission):
    """Refuse toute vue qui ne déclare pas `droit`."""

    def has_permission(self, request, view):
        droit = getattr(view, "droit", None)
        peut = getattr(request.user, "peut", None)
        return droit is not None and peut is not None and peut(droit)
