# OctopusCS_Assignment
A small Node.js app backed by MongoDB, running as two containers: the database, pre-loaded with the exercise's sample data, and the web app, which queries it and shows the number of apples on a simple page at `localhost:3000`.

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

I used Claude (Anthropic) throughout, it drafted much of the code (the Node app, Dockerfile, compose file, provisioning script, CI workflow and this README) with my instructions, and helped me debug when I got stuck. I ran and tested everything myself, on my machine and in a clean clone, applied and verified the fixes when things broke, and went through each component so I can explain how it works.

## Bonus part

added CI with git tools, on push/pull requests, it runs the provision.sh script on a untubo distro enviorment, make sure the script runs and succeedes, and tear down the container afterwards.