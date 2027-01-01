# Running the platform

For the team that runs Maalem day to day. The back office is at `/staff` on the web app, in French,
Arabic, English and Spanish, and works in a phone's browser too. The mobile app has none of it.

## Who can do what

| Kind of account | Opens on | Can |
| --- | --- | --- |
| Customer | the site (`/`) | find, book, pay, rate, open a dispute |
| Professional | `/pro` | answer requests, set services, hours and days off, follow earnings, ask for payouts |
| Staff | `/staff` | the everyday work: people, profiles, bookings, disputes, payments, reviews |
| Administrator | `/staff` | all of that, and also cities, trades and fees, and who is staff |

## The first administrator

On the server:

```sh
docker compose run --rm api python manage.py createsuperuser
```

Sign in with it on the web app. Your colleagues sign up like anyone else; then make them staff under
**Accounts**. They have to log in again. For a second administrator, run the command once more: it
creates a new account.

## The pages

| Page | What it is for |
| --- | --- |
| Overview | What is waiting, and the last 30 days: bookings, volume paid, revenue, new accounts |
| Professionals | Check new profiles; approve, reject, suspend; mark an identity as verified |
| Accounts | Find someone by name, email or phone; suspend or restore them; choose who is staff |
| Bookings | Find a booking by reference, title, customer or professional; see its amounts; cancel it |
| Disputes | Read both sides, ask questions, decide |
| Payments | Transfers to make to professionals, and refunds to make to customers |
| Reviews | Hide insulting or off-topic reviews, and show them again |
| Cities, Trades, Fees | What the platform offers, and what it earns (administrators) |
| Activity log | What the team did, latest first. Nobody can edit it |

Start with **Waiting for you** on the overview: profiles to review, open disputes, transfers and refunds
to make. Each line opens the right page.

## What each decision does

| Decision | What happens |
| --- | --- |
| Approve a profile | It shows in the search and can get requests. The professional is told |
| Reject a profile | The professional reads what to correct, and can send the profile again |
| Mark as verified | Customers see "Verified". Do it only after checking who the person is |
| Suspend a profile | It leaves the search. The account stays open, and so do its current bookings |
| Suspend an account | Logged out everywhere at once, and can't log in. The person is told by email |
| Cancel a booking | The customer gets everything back, and both sides are told |
| Decide on a dispute | It counts at once and **can't be changed**: pay the professional, refund a part, or refund everything |
| Confirm a transfer | **Make the bank transfer first.** The page records it, with its reference, and tells the professional |
| Refuse a transfer | The money is available to the professional again, who can ask once more |
| Confirm a refund | **Make the refund first**, at CMI or by bank transfer. The page records it, with its reference |
| Hide a review | It leaves the profile and no longer counts in the rating |
| Close a city or a trade | Nobody can choose it any more. Current bookings go on |

## Money, in the right order

1. The customer pays once the professional has accepted. Maalem holds the money.
2. The job is done, and the time to report a problem passes. The earnings become available.
3. The professional asks for a payout. It appears under **Payments**.
4. You make the bank transfer, then confirm it with its reference.

A dispute stops this at step 2 until you decide. [Architecture](architecture.md) has the whole flow.

## Fees

A rule sets the service fee that the customer pays, the commission that the professional leaves, free
cancellation, and the time to report a problem. It can apply everywhere, or only to one city, one trade
or one kind of booking. **The most precise rule wins**; between two that are just as precise, the highest
priority. A change counts for the next payments only: payments already made keep their terms. Without
any rule, the platform takes nothing.

## Opening a city

1. **Cities → Add a city**, with its name in the four languages. It starts closed.
2. Add its neighbourhoods. At least one is needed.
3. Open it. Customers and professionals can choose it at once, so have a few professionals ready.

## Good habits

- One account for each person: the log is only useful that way.
- Remove someone from the staff the day they leave.
- Write every note as if the person were in front of you: they read it as it is.
- The Django admin (`DJANGO_ADMIN_URL`) edits the data directly. Keep it for repairs, and use the back
  office for everyday work: it tells the people concerned and writes the activity log.

The API behind these pages starts with `/staff/`: see [the API](api.md).
