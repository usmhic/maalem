# Learn Maalem in an afternoon

A hands-on tour for newcomers: you run the whole platform on your machine, follow one real
booking from search to payment, then make your first change across the API, the web app
and the tests. No prior Django, Svelte or Flutter needed; curiosity and a terminal are
enough.

| Chapter | You will | Time |
| --- | --- | --- |
| [1. Run it](01-run-it.md) | start the stack with demo data and click around | 15 min |
| [2. Follow a booking](02-follow-a-booking.md) | play a customer and a plumber with `curl`, and read the code behind each step | 45 min |
| [3. Your first change](03-your-first-change.md) | add a small feature through the API, its schema, the web app and a test | 45 min |
| [4. Where next](04-where-next.md) | pick a first contribution and find your way around the docs | 10 min |

**You need** Docker with Compose v2, `curl`, [`jq`](https://jqlang.org/), and for chapter 3
the [development setup](../development.md) (Python with uv, Node with pnpm).

Each chapter ends with a ✅ checkpoint or a 🧩 question; answers are folded under each
question, so try first. Found a mistake or a confusing step? That is a perfect first pull
request.
