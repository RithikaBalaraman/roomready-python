### Verified on this build

Docker <version> on the development PC, 2026-12-23, image built from this folder (tagged `roomready`), run with
`docker run -p <port>:8080 -v <volume>:/data --env-file .env.example roomready`:

- `GET /healthz` → 200 `{"status":"ok"}` from the host; from another container
  (`docker run --rm --entrypoint python … urllib.request.urlopen('http://host.docker.internal:8080/healthz')`) →
  `b'{"status":"ok"}'`, and `GET /properties/harbour-view/rooms` from that container → 200 with 60 rooms.
- The walkthrough below on 214 (ready, <margin> min margin), 301 left cleaning, 415 left dirty; `docker rm -f` and the same
  `docker run` on the same volume, twice: 60 rooms (not 120), every room's state and housekeeper unchanged, 214's five
  events unchanged; the Runtime screen's After restart said "Unchanged — all 60 rooms".
- A copy of the env-file with `INSPECTION_REQUIRED_FOR=Deluxe,Suite`, `docker rm -f`, run again with it: `GET /settings`
  → `{"inspection_required_for":["Deluxe","Suite"],"stall_after_minutes":60}`, and a finished Standard room (<room>) is
  ready at once. No rebuild.
- `docker logs`: one `request …` line per request and one `event …` line per event (<r> and <e> in that run), public ids
  only (`room=<room> stay=<stay> assignment=<assignment>`), no guest reference; uvicorn's own access line is off.
- `docker diff` → only `A /data` (the volume mount point); nothing written under `/app`.
- `docker run --rm --entrypoint pip <image> freeze` equals `requirements.lock` (17 packages, pip/setuptools/wheel
  aside); `find /app -name __pycache__ -o -name '*.db' -o -name sandbox -o -name tests` in the image prints nothing —
  `/app` holds `requirements.lock`, `roomready`, `seed`.
- Image size <size> MB.

## One room, checkout to ready

```bash
curl -s -X POST http://localhost:8080/checkouts -H 'content-type: application/json' -d '{"room":"214","at":"2026-09-28T10:40:00Z","arrival_at":"2026-09-28T13:00:00Z"}'
# {"stay_id":"ST0029","room":"214","checked_out_at":"2026-09-28T10:40:00Z","state":"dirty"}      ← Location: /properties/harbour-view/rooms/214
curl -s -X POST http://localhost:8080/assignments -H 'content-type: application/json' -d '{"room":"214","housekeeper":"HK03"}'
# {"assignment_id":"AS001","room":"214","assigned_to":"Sunita","assigned_at":"…"}
curl -s -X POST http://localhost:8080/assignments/AS001/start      # {"assignment_id":"AS001","started_at":"…"}            the clock starts
curl -s -X POST http://localhost:8080/assignments/AS001/finish     # {"assignment_id":"AS001","finished_at":"…","clean_minutes":36}
curl -s -X POST http://localhost:8080/inspections -H 'content-type: application/json' -d '{"room":"214","inspector":"HK01","result":"pass"}'
# {"inspection_id":"IN001","room":"214","cleaned_by":"Sunita","inspected_by":"Grace","result":"pass","state":"ready","ready_at":"…","arrival_at":"…","margin_minutes":40}
curl -s http://localhost:8080/properties/harbour-view/rooms/214           # ready
curl -s http://localhost:8080/properties/harbour-view/rooms/214/history   # checked_out → assigned → started → finished → inspected
```

<!-- learntube:start -->
---

[![tests](https://github.com/RithikaBalaraman/roomready-python/actions/workflows/tests.yml/badge.svg)](https://github.com/RithikaBalaraman/roomready-python/actions/workflows/tests.yml)

### Progress

- [x] Ticket 1 · The hotel, as something you can look at
- [x] Ticket 2 · A checkout makes a room dirty
- [x] Ticket 3 · Assign it, and start the clock
- [x] Ticket 4 · Three ways to say no
- [x] Ticket 5 · The room reaches ready
- [x] Ticket 6 · A clipboard nobody can re-tick
- [x] Ticket 7 · One file becomes an app
- [x] Ticket 8 · The rule table, and then the rule changes
- [x] Ticket 9 · It runs on the machine in the back office
- [x] Ticket 10 · It survives being switched off

Built by Rithika B on [LearnTube Guided Projects](https://guidedprojects.learntube.ai).
<!-- learntube:end -->
