def valider(serializer, request):
    donnees = serializer(data=request.data)
    donnees.is_valid(raise_exception=True)
    return donnees.validated_data
