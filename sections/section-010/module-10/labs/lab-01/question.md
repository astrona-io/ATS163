# Move Hard-Coded Settings Into Environment Variables

The folder `~/probe-163-010-01-01` holds `report.sh`, a script with its station, port and access token written into the code. The team wants to run the same script on every machine and keep the token out of version control.

1. Change `report.sh` so it reads the station, the port and the token from the environment variables `PROBE_STATION`, `PROBE_PORT` and `PROBE_TOKEN`. It must print the same two lines as before, and no setting value may remain in the script.
2. Create `.env` in the same folder that sets the three variables to the values the script had.
3. Create `.env.example` in the same folder that lists the same three names with empty values.
4. Create `.gitignore` in the same folder so that Git skips `.env` but not `.env.example`.

You are done when `astrona submit --watch` shows every check passing. `.env` must load with `set -a`, `. ./.env` and `set +a` in `sh`.
