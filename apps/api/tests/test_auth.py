import re

from conftest import Api, error_code, ok

from maalem.accounts import password_reset
from maalem.accounts.models import User
from maalem.core.i18n import SUPPORTED_LANGUAGES


def register(api: Api, email: str = "new@example.ma") -> dict:
    return ok(
        api.post(
            "/auth/register",
            {
                "full_name": "Nouvel Utilisateur",
                "email": email,
                "password": "Tr3s-solide!",
                "phone": "0611223344",
            },
        ),
        201,
    )


def test_register_login_and_me() -> None:
    api = Api()
    data = register(api, "Mixed.Case@Example.ma")
    assert data["user"]["email"] == "mixed.case@example.ma"
    assert data["user"]["phone"] == "+212611223344"
    assert data["user"]["roles"] == ["customer"]
    assert data["user"]["city"] == "casablanca"  # DEFAULT_CITY

    login = ok(api.post("/auth/login", {"email": "MIXED.case@example.ma", "password": "Tr3s-solide!"}))
    me = ok(api.get("/me", HTTP_AUTHORIZATION=f"Bearer {login['access_token']}"))
    assert me["full_name"] == "Nouvel Utilisateur"


def test_register_in_a_city() -> None:
    new = {"full_name": "Rania Idrissi", "password": "Tr3s-solide!"}
    api = Api()
    chosen = ok(api.post("/auth/register", new | {"email": "a@example.ma", "city": "rabat"}), 201)
    assert chosen["user"]["city"] == "rabat"
    unknown = ok(api.post("/auth/register", new | {"email": "b@example.ma", "city": "atlantis"}), 201)
    assert unknown["user"]["city"] == "casablanca"


def test_register_rejects_duplicates_and_weak_passwords() -> None:
    api = Api()
    register(api)
    assert (
        error_code(
            api.post(
                "/auth/register", {"full_name": "X Y", "email": "new@example.ma", "password": "Tr3s-solide!"}
            ),
            409,
        )
        == "email_taken"
    )
    assert (
        error_code(
            api.post("/auth/register", {"full_name": "X Y", "email": "b@example.ma", "password": "12345678"}),
            400,
        )
        == "weak_password"
    )
    response = api.post(
        "/auth/register", {"full_name": "X Y", "email": "not-an-email", "password": "Tr3s-solide!"}
    )
    assert error_code(response, 422) == "validation_error"
    assert response.json()["errors"][0]["field"] == "email"


def test_bad_credentials_and_missing_token() -> None:
    api = Api()
    register(api)
    assert error_code(api.post("/auth/login", {"email": "new@example.ma", "password": "nope"}), 401) == (
        "invalid_credentials"
    )
    assert error_code(api.get("/me"), 401) == "not_authenticated"
    assert error_code(api.get("/me", HTTP_AUTHORIZATION="Bearer garbage"), 401) == "not_authenticated"


def test_refresh_rotation_and_reuse_detection() -> None:
    api = Api()
    first = register(api)["refresh_token"]
    second = ok(api.post("/auth/refresh", {"refresh_token": first}))["refresh_token"]
    # Replaying the rotated token revokes the whole family, including the new token.
    assert error_code(api.post("/auth/refresh", {"refresh_token": first}), 401) == "invalid_refresh_token"
    assert error_code(api.post("/auth/refresh", {"refresh_token": second}), 401) == "invalid_refresh_token"


def test_password_change_revokes_access_tokens(customer) -> None:
    api = Api()
    token = ok(api.post("/auth/login", {"email": customer.email, "password": "Str0ng-pass!"}))["access_token"]
    auth = {"HTTP_AUTHORIZATION": f"Bearer {token}"}
    ok(
        api.post(
            "/me/password", {"current_password": "Str0ng-pass!", "new_password": "N0uveau-pass!"}, **auth
        )
    )
    assert api.get("/me", **auth).status_code == 401


def test_update_profile_and_language(customer) -> None:
    api = Api(customer)
    me = ok(api.patch("/me", {"preferred_language": "ar", "phone": "0711223344"}))
    assert me["preferred_language"] == "ar"
    assert me["phone"] == "+212711223344"
    assert error_code(api.patch("/me", {"city": "paris"}), 400) == "unknown_city"


def test_delete_account_anonymises(customer) -> None:
    api = Api(customer)
    ok(api.delete("/me"))
    customer.refresh_from_db()
    assert not customer.is_active
    assert customer.email.endswith("@deleted.maalem.invalid")
    assert customer.phone == ""


def test_reference_data_is_localised() -> None:
    fr = ok(Api(language="fr").get("/categories"))
    ar = ok(Api(language="ar").get("/categories"))
    assert fr[0]["name"] == "Plomberie" and ar[0]["name"] == "الترصيص"
    en = ok(Api(language="en").get("/categories"))
    es = ok(Api(language="es-ES,es;q=0.9").get("/categories"))
    assert en[0]["name"] == "Plumbing" and es[0]["name"] == "Fontanería"
    cities = {c["slug"]: c for c in ok(Api(language="en").get("/cities"))}
    assert cities["tanger"]["name"] == "Tangier" and cities["marrakech"]["name"] == "Marrakesh"
    assert ok(Api(language="de").get("/categories"))[0]["name"] == "Plomberie"  # French fallback
    districts = ok(Api().get("/cities/tanger/districts"))
    assert any(d["slug"] == "malabata" for d in districts)
    ar_cities = ok(Api(language="ar").get("/cities"))
    assert [c["slug"] for c in ar_cities][:3] == ["casablanca", "rabat", "marrakech"]
    assert ar_cities[0]["name"] == "الدار البيضاء" and ar_cities[0]["country"] == "MA"
    assert len(ok(Api().get("/cities/fes/districts"))) == 6
    config = ok(Api().get("/config"))
    assert config["currency"] == "MAD" and config["payment_gateways"][0]["code"] == "sandbox"
    assert config["default_city"] == "casablanca"


def test_preferred_language_accepts_english_and_spanish(customer) -> None:
    api = Api(customer)
    assert ok(api.patch("/me", {"preferred_language": "es"}))["preferred_language"] == "es"
    assert ok(api.patch("/me", {"preferred_language": "en"}))["preferred_language"] == "en"
    assert error_code(api.patch("/me", {"preferred_language": "de"}), 422) == "validation_error"


def _reset_token(mail) -> str:
    match = re.search(r"/reset-password\?token=(\S+)", mail.body)
    assert match, mail.body
    return match[1]


def test_forgotten_password(mailoutbox) -> None:
    api = Api()
    session = register(api)
    ok(api.post("/auth/password/forgot", {"email": " New@Example.ma "}))
    [mail] = mailoutbox
    assert mail.to == ["new@example.ma"] and mail.subject == "Maalem · Réinitialiser votre mot de passe"
    token = _reset_token(mail)

    weak = {"token": token, "new_password": "12345678"}
    assert error_code(api.post("/auth/password/reset", weak), 400) == "weak_password"
    good = {"token": token, "new_password": "Un-autre-m0t!"}
    ok(api.post("/auth/password/reset", good))
    # The link works once, and every device is signed out.
    assert error_code(api.post("/auth/password/reset", good), 400) == "invalid_reset_token"
    assert error_code(api.get("/me", HTTP_AUTHORIZATION=f"Bearer {session['access_token']}"), 401)
    assert error_code(api.post("/auth/refresh", {"refresh_token": session["refresh_token"]}), 401)
    login = {"email": "new@example.ma", "password": "Tr3s-solide!"}
    assert error_code(api.post("/auth/login", login), 401) == "invalid_credentials"
    ok(api.post("/auth/login", {**login, "password": "Un-autre-m0t!"}))


def test_forgotten_password_does_not_reveal_accounts(mailoutbox) -> None:
    api = Api()
    register(api)
    User.objects.filter(email="new@example.ma").update(is_active=False)
    for email in ("nobody@example.ma", "new@example.ma"):
        assert ok(api.post("/auth/password/forgot", {"email": email})) == {"ok": True}
    assert mailoutbox == []


def test_reset_link_limits(mailoutbox, settings) -> None:
    api = Api()
    register(api)
    for _ in range(7):
        ok(api.post("/auth/password/forgot", {"email": "new@example.ma"}))
    assert len(mailoutbox) == 5

    settings.PASSWORD_RESET_TIMEOUT = -1
    expired = {"token": _reset_token(mailoutbox[0]), "new_password": "Un-autre-m0t!"}
    assert error_code(api.post("/auth/password/reset", expired), 400) == "invalid_reset_token"
    settings.PASSWORD_RESET_TIMEOUT = 3600
    for token in ("", ".", "x", "é.é", "MQ.x", f"{'9' * 40}.x", "OTk5OTk5OTk5OTk5OTk5OTk5OTk5OTk5.x"):
        bad = {"token": token, "new_password": "Un-autre-m0t!"}
        assert error_code(api.post("/auth/password/reset", bad), 400) == "invalid_reset_token", token
    # Signing in shows the password was remembered: older links stop working.
    ok(api.post("/auth/login", {"email": "new@example.ma", "password": "Tr3s-solide!"}))
    stale = {"token": _reset_token(mailoutbox[1]), "new_password": "Un-autre-m0t!"}
    assert error_code(api.post("/auth/password/reset", stale), 400) == "invalid_reset_token"


def test_reset_email_in_every_language() -> None:
    assert set(password_reset.TEXTS) == set(SUPPORTED_LANGUAGES)
    for subject, body in password_reset.TEXTS.values():
        assert subject and "{link}" in body and "{name}" in body


def test_each_action_has_its_own_limit() -> None:
    api = Api()
    register(api)
    login = {"email": "new@example.ma", "password": "nope"}
    for _ in range(10):
        assert error_code(api.post("/auth/login", login), 401) == "invalid_credentials"
    assert error_code(api.post("/auth/login", login), 429) == "too_many_requests"
    register(api, "other@example.ma")  # Too many sign-ins do not stop someone from signing up.
