# Guided Practice: Environment Variables And .env Files

This is a playground, not a lab. Nothing is graded. Use it to follow the commands on the module pages.

## Starting state

The virtual machine runs Ubuntu 24.04 with `jq` 1.8.2, `yq` 4.54.3 and Python 3.12. You are logged in as the user `student`. Your home folder holds one folder, `probe`, with these files:

- `report-v1.sh`, a script with its station and port written into the code;
- `report.sh`, the same script reading `PROBE_STATION` and `PROBE_PORT` from the environment;
- `.env`, a hidden file that sets the two variables;
- `settings.yaml`, settings with a nested mapping and a list.

The terminal starts in another folder, so move into `probe` first:

```sh
cd ~/probe
```

## Things to try

1. Run `./report-v1.sh` and `./report.sh`, then set the variables with `export` and run `./report.sh` again.
2. Set `PROBE_STATION` for one command only, as in `PROBE_STATION=scout ./report.sh`, and check with `printenv` that the shell did not change.
3. List the folder with `ls -a`, then load `.env` with `set -a`, `. ./.env` and `set +a`.
4. Add a `PROBE_TOKEN` line to `.env` in `nano`, write `.gitignore` and `.env.example`, and print both.
5. Remove the variables with `unset`.

## Clean up

Nothing here touches anything outside the `probe` folder. To start over, end the playground and start it again. The playground is removed when you finish the module.
