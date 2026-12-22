"""Payment pages outside the JSON API: checkout, gateway callbacks and returns."""

from django.urls import path

from . import views

app_name = "payments"

urlpatterns = [
    path("callback/<slug:gateway>/", views.gateway_callback, name="callback"),
    path("return/<str:reference>/<slug:outcome>/", views.payment_return, name="return"),
    path("sandbox/<str:token>/", views.sandbox_submit, name="sandbox-submit"),
    path("<str:token>/", views.checkout, name="checkout"),
]
