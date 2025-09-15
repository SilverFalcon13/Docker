from django.http import HttpResponse

def dummy_search_view(request):
    return HttpResponse("Search functionality is temporarily disabled.", status=501)
