# careround-user-service

Staff profiles (doctors, nurses, admins). HTTP 8082, gRPC 9091, DB `careround_user_db`.

- **Kafka in:** `user.registered` (creates the Doctor/Nurse/Admin profile with the same id as the auth account),
  `user.registration_cancelled`.
- **REST:**
  - `GET /api/v1/users/{publicId}` → `{publicId, firstName, lastName, photoUrl, role, userId}`.
  - `GET /api/v1/users/directory?ids=<id,...>` → `[{id, publicId, displayName, role, grade, userId}]`. `ids` are **internal user ids**
    (the JWT `sub`, and every staff reference in other services: `createdBy`, `assignedNurseId`, `authorId`, ...). At most 100;
    unknown ids are omitted; malformed → 400. Sorted by last name, first name.
  - `GET /api/v1/users/directory?role=DOCTOR|NURSE&q=<name prefix>&page=0&size=20` → `{items, page, size, total}` (size max 100;
    sorted last name, first name, id). For pickers.
  - Both: any authenticated user; no email or phone. Account status is not here (it lives in auth-service).
- **gRPC server (9091):** `LicenseVerificationService.LicenseNumberExists` (auth-service checks duplicate licence
  numbers), `NurseSeniorityService.GetMostSeniorNurse` (ward-service charge succession).
- Grades are the `DoctorGrade` / `NurseGrade` enums.

## Errors

Every error uses the body `{"status", "error", "message", "timestamp"}`.

- A path no endpoint maps (e.g. a collection root with a trailing slash, or a wrong sub-path) → **404**
  `No endpoint <METHOD> <path>`. A wrong HTTP method on a mapped path → 405, unsupported content type → 415,
  malformed JSON → 400.
- Anything unexpected → 500 with a generic message; the exception is logged at ERROR with its stack trace.

## Environment variables

Copy `.env.example` to `.env` (gitignored) and fill in real values. `main()` loads `.env` into system properties;
plain environment variables work too.

| Variable | Purpose |
|---|---|
| `DB_USERNAME` | Postgres user (infra of careround-api-gateway: careround-postgres) |
| `DB_PASSWORD` | Postgres password |
| `JWT_PUBLIC_KEY` | RSA public key used to verify access tokens; same value in every service. PEM on one line, `|` for newlines |
| `KAFKA_BOOTSTRAP_SERVERS` | Kafka (infra of careround-api-gateway: careround-kafka) |
| `USER_GRPC_BIND_ADDRESS` | address the gRPC server (9091) listens on; default `127.0.0.1`, this machine only. The calls carry no login: never publish the port |

## Run

Needs the infrastructure of careround-api-gateway (`infra/bootstrap.sh`: Postgres, Kafka, Redis) and a `.env`.

```bash
./mvnw clean package -DskipTests && java -XX:+ExitOnOutOfMemoryError -jar target/careround-user-service-0.0.1-SNAPSHOT.jar
```

The whole system in containers: `careround-api-gateway/infra/up.sh`. After an `OutOfMemoryError` the service exits; its container is then started again.

**Database schema.** Flyway owns it (`src/main/resources/db/migration`); Hibernate only checks that it fits and the service does not start if it does not.
Change it with a new `V<n>__<what>.sql`, never by editing one that has run. A database from before Flyway is taken over as version 1 at the first start. Missing columns are no longer added by themselves: first run the last
version without Flyway once (`git log` before phase 12), with the manual SQL this README names, then this one.
If the service runs as a user who may not alter tables, set `DB_MIGRATION_USERNAME` and `DB_MIGRATION_PASSWORD` to the owner. Before the first start on an
empty database the owner has to run `ALTER DEFAULT PRIVILEGES GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO <service user>`.


Clients reach the REST API through the gateway on `http://localhost:8080`; the service port also works directly.
