# OctopusCS_Assignment

## Architecture

```mermaid
flowchart LR
    user["Browser / curl"] -->|"HTTP :3000"| app
    subgraph net["Docker Compose network"]
        app["app<br/>Node.js + Express"]
        mongo[("mongo<br/>MongoDB 7<br/>internal only")]
    end
    app -->|"mongodb://mongo:27017"| mongo
    mongo --- vol[("volume: mongo-data")]
    seed["seed_data/seed_data.js"] -.->|"runs on first start"| mongo
```

- `app` and `mongo` each run in their own container on a shared Compose network. The app reaches the DB by service name.
- Only the app is exposed to the host (port 3000). Mongo is internal only.
- Mongo is seeded automatically on first start. A healthcheck makes the app wait until the data exists.



## Run

Requires Docker with the Compose plugin (on Linux, `provision.sh` installs Docker if missing) and a free port 3000.

```bash
git clone https://github.com/YovelBit/OctopusCS_Assignment.git
cd OctopusCS_Assignment
./provision.sh
```

Then open http://localhost:3000, which should show "We have 5 apples". To tear down: `docker compose down -v`.

## AI usage

I used Claude (Anthropic) for explanations, troubleshooting, script review, and README writing. I built and tested the stack myself.