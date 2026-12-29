# 2. Follow a booking

[Tutorial index](README.md) · Previous: [1. Run it](01-run-it.md) · Next: [3. Your first change](03-your-first-change.md)

Amina's kitchen tap has been dripping since last night. Youssef is a plumber in Tangier.
Play both of them with `curl`: Amina finds Youssef, books him and pays; Youssef gets the
request and accepts it. At every step, look at what the API answers and which code made
that answer.

Make sure you defined `API` and `login()` from [chapter 1](01-run-it.md#start-the-city).
Your references, times and slots will differ from the ones shown here.

## 1. Amina looks for a plumber

```sh
curl -s "$API/providers?category=plomberie&sort=rating" | jq '.items[] | {slug, display_name, rating_avg, starting_price}'
```

```json
{ "slug": "youssef-plomberie", "display_name": "Youssef Plomberie", "rating_avg": 5.0, "starting_price": 25000 }
```

**Under the hood.** Searching needs no account. The route is in
[providers/api.py](../../apps/api/maalem/providers/api.py) and the query in
`search_providers()`: only approved professionals with an active account are listed, then
filtered by city, category, district, price and rating.

🧩 **Youssef's starting price is `25000`. Is a plumber in Tangier really that expensive?**

<details><summary>Answer</summary>

No: it is 250 dirhams. Every amount in Maalem is an integer number of centimes, never a
float, because `0.1 + 0.2` is not `0.3` in floating point and nobody wants to lose a
centime on a payout. See [core/money.py](../../apps/api/maalem/core/money.py).

</details>

## 2. She picks a service and a time

```sh
curl -s $API/providers/youssef-plomberie | jq '{districts: [.districts[].slug], services: [.services[] | {id, title, price_amount, pricing_unit}]}'
```

Youssef fixes leaks (service `1`, a fixed price), installs water heaters, unblocks drains,
and renovates bathrooms "on quote". Now Youssef's free slots for a leak repair:

```sh
SERVICE=1
SLOT=$(curl -s "$API/providers/youssef-plomberie/availability?kind=service&service_id=$SERVICE&days=14" | jq -r '[.[].slots[]][0]')
echo $SLOT
```

**Under the hood.** [providers/availability.py](../../apps/api/maalem/providers/availability.py)
starts from Youssef's weekly hours, removes the existing bookings and time off, and never offers a
slot less than two hours from now (`BOOKING_MIN_LEAD_MINUTES`) or more than 60 days ahead.
Times are stored in UTC and shown in `Africa/Casablanca`.

## 3. How much will it cost?

```sh
AMINA=$(login amina@demo.maalem.ma)
DRAFT=$(jq -n --arg slot "$SLOT" --argjson service $SERVICE '{
  provider: "youssef-plomberie", kind: "service", service_id: $service, quantity: 1,
  scheduled_start: $slot, district: "california",
  address_line: "12 rue de la Liberté", description: "Le robinet de la cuisine fuit."}')
curl -s $API/bookings/estimate -H "Authorization: Bearer $AMINA" -H 'Content-Type: application/json' -d "$DRAFT" | jq .fees
```

```json
{ "base_amount": 25000, "customer_fee": 1250, "total_amount": 26250, "currency": "MAD", "free_cancellation_hours": 24 }
```

**Under the hood.** A *fee policy* decides the customer's fee (here 5%) and Youssef's
commission. Policies are chosen by city, category and kind of booking, and staff edit them
in the back office (**Fees**), not in code. Read `select_policy()` and `compute_fees()` in
[payments/fees.py](../../apps/api/maalem/payments/fees.py).

🧩 **Staff raise the customer fee to 8% tomorrow. What happens to bookings already paid?**

<details><summary>Answer</summary>

Nothing. Each payment keeps a snapshot of the policy it was made under
(`fee_policy_snapshot`), so refunds and earnings of old bookings are computed with the old
numbers.

</details>

## 4. She books

```sh
REF=$(curl -s $API/bookings -H "Authorization: Bearer $AMINA" -H 'Content-Type: application/json' -d "$DRAFT" | jq -r .reference)
echo $REF   # something like MLM-DQGCBE
```

The booking is `pending`: Youssef has 24 hours to answer (`BOOKING_RESPONSE_HOURS`).

Now be Omar, Amina's neighbour, who wants the very same slot:

```sh
OMAR=$(login omar@demo.maalem.ma)
curl -s $API/bookings -H "Authorization: Bearer $OMAR" -H 'Content-Type: application/json' -d "$DRAFT"
```

```json
{ "code": "slot_unavailable", "detail": "This time slot is no longer available.", "errors": [] }
```

**Under the hood.** `create_booking()` in
[bookings/services.py](../../apps/api/maalem/bookings/services.py) locks Youssef's profile row
before checking the slot, so two requests at the same instant cannot both win. Every error
has a stable `code` that the web and mobile apps translate into the user's language.

## 5. Youssef's phone buzzes

Open the mailbox at <http://localhost:8025>: there is a "Nouvelle demande" email for
Youssef.

**Under the hood.** The API did not send that email itself. It saved a `Notification` and
queued a task in PostgreSQL; the **worker** container picked the task up and sent the email
(and would send a push notification to Youssef's phone). Read `notify()` in
[notifications/services.py](../../apps/api/maalem/notifications/services.py) and the French,
Arabic, English and Spanish texts in [notifications/templates.py](../../apps/api/maalem/notifications/templates.py).

🧩 **Why not send the email straight from the request?**

<details><summary>Answer</summary>

A slow or broken mail server would make Amina wait, or fail the booking. The queue keeps
requests fast and retries the slow part elsewhere. It lives in PostgreSQL rather than in
RabbitMQ or Redis so there is nothing extra to run or back up; see
[scaling.md](../scaling.md#supporting-services-considered).

</details>

## 6. Youssef accepts

```sh
YOUSSEF=$(login youssef.plombier@demo.maalem.ma)
curl -s "$API/pro/bookings?status=pending" -H "Authorization: Bearer $YOUSSEF" | jq '.items[] | {reference, title}'
curl -s -X POST $API/pro/bookings/$REF/accept -H "Authorization: Bearer $YOUSSEF" -H 'Content-Type: application/json' -d '{}' | jq .status
```

`"awaiting_payment"`, and Amina has an email saying so.

## 7. Amina pays

```sh
curl -s -X POST $API/bookings/$REF/pay -H "Authorization: Bearer $AMINA" -H 'Content-Type: application/json' -d '{}' | jq -r .checkout_url
```

Open that link in your browser. In development the *sandbox* gateway shows two buttons;
choose **Simuler un paiement réussi**. In production, the same link leads to CMI, the card
gateway of Moroccan banks.

```sh
curl -s $API/bookings/$REF -H "Authorization: Bearer $AMINA" | jq .status
```

`"confirmed"`. Two more emails arrived, one for each of them.

🧩 **After paying, the browser comes back to the booking page with `?payment=success` in
the address. Is that what confirms the booking?**

<details><summary>Answer</summary>

No, and it must not be: anyone can type that address. Only the gateway's signed callback
confirms a payment (`mark_payment_succeeded()` in
[payments/services.py](../../apps/api/maalem/payments/services.py)). The return page only
shows the result.

</details>

## 8. Read the story the booking tells

```sh
curl -s $API/bookings/$REF -H "Authorization: Bearer $AMINA" | jq '.events[] | "\(.from_status) -> \(.to_status) \(.note)"'
curl -s $API/pro/bookings/$REF -H "Authorization: Bearer $YOUSSEF" | jq '{actions, provider_earning}'
```

```text
" -> pending "
"pending -> awaiting_payment "
"awaiting_payment -> confirmed payment PAYTBFEZK4HHJWGEC3H4"
```

```json
{ "actions": ["cancel", "start", "complete", "dispute"], "provider_earning": { "commission": 2500, "net": 22500, "status": "held" } }
```

**Under the hood.** Every status change goes through one function, `transition()`, which
refuses moves the state machine does not allow and records a `BookingEvent`. The diagram is
in [architecture.md](../architecture.md#booking-and-payment-flow).

Youssef's 225 dirhams are **held**: they become available once the job is marked done and
Amina confirms it, or when the dispute window has passed. The **scheduler** container
checks for that every five minutes (`run_maintenance`).

## 9. Now see it as people do

- Sign in on <http://localhost:8080> as `amina@demo.maalem.ma` and open **Réservations**:
  your booking is there, with the same history. Pick العربية in the language menu and watch
  the whole page turn right to left.
- Sign in in another browser as `youssef.plombier@demo.maalem.ma` and open the professional
  dashboard.
- Run the mobile app against your stack: in `apps/mobile`, copy `.env.example` to `.env`,
  set `API_URL=http://10.0.2.2:8080` (the stack, seen from the Android emulator) and run
  `flutter run --dart-define-from-file=.env`. Same API, same booking. See
  [apps/mobile/README.md](../../apps/mobile/README.md).

The web app never shows your token to the browser: its SvelteKit server keeps it in an
`httpOnly` cookie and calls the API for you. Compare
[apps/web/src/routes/(site)/bookings/[ref]/+page.server.ts](../../apps/web/src/routes/(site)/bookings/%5Bref%5D/+page.server.ts)
with the `curl` commands above: it is the same conversation.

---

## Challenges

Try these on your own. Each one teaches a part of the system.

1. **A change of mind.** Book another slot as Amina and have Youssef decline it
   (`POST /pro/bookings/{reference}/decline` with `{"reason": "..."}`). Which notification
   does Amina get, and why is there no email for it? (Hint: `EMAIL_KINDS`.)
2. **Too early?** Book a slot a few days ahead, have Youssef accept it and Amina pay, then try
   `POST /pro/bookings/{reference}/start`. Read the error, then find the rule in
   `start_booking()`.
3. **Ask for a quote.** Book Youssef's bathroom renovation (priced on quote) and follow
   [the quotes flow](../architecture.md#booking-and-payment-flow). What must Youssef send before
   Amina can pay?
4. **Speak Arabic.** Repeat step 1 with `-H 'Accept-Language: ar'`. What changes in the
   answer, and what doesn't?
5. **Your first contribution.** Pick an endpoint you used today, read its test in
   [apps/api/tests](../../apps/api/tests), and add a case it does not cover yet. Run it with
   `make api-test`, then open a pull request as [CONTRIBUTING.md](../../CONTRIBUTING.md) explains.

Next: [3. Your first change](03-your-first-change.md).
