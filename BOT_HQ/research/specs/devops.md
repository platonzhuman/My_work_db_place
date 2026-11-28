# devops — Docker, CI/CD, прод, бэкапы, мониторинг

**Статус:** проверено специалистом `devops`, 26.11.2026, режим «только чтение».
**Срез:** 26.11.2026 20:36 (+08) = 12:36 UTC. Git — после `git fetch`.
**Метод:** доки; код L3 — **по `origin/dev`** через `git show` (локальное дерево не трогал); git-состояние `Learning3-v4`, `work`, `presentation`; `ls/du`, `systemctl list-timers`, `crontab -l`, `df`, `docker ps`; read-only `psql` к локальному `learning3-postgres`; публичный `GET https://itbeta.ru/healthz`. Ничего не менял, не деплоил, не запускал бэкап/restore.

**Важно:** локальный `dev` L3 отстаёт от `origin/dev` на **227 коммитов** (`git rev-list --left-right --count`), дифф дерева — 369 файлов, `+15 759/−24 421`. Поэтому все ссылки на код ниже — с `origin/dev`, если не указано иное. Школьный worktree меняется на ходу: в 20:05 было 84 грязных файла на `feature/atlas-deck-quality-local`, в 20:25 — переключение на `fix/migration-058-recovery` и 89 файлов (`git reflog`).

## Цели владельца

| Цель | Дата / источник |
|---|---|
| Docker, CI/CD, прод, бэкапы, мониторинг, восстановление; без доступа к секретам | `GROUPS.md` |
| Цикл «только чтение и план»: без кода, деплоя, миграций, коммитов | 26.11.2026, группа СПЕЦЫ |
| Прод — отдельная проверяемая среда; локалка и прод сверяются | 25.11.2026, `DECISIONS.md` |
| Прод/платежи/удаление — только с подтверждением | 26.11.2026, `DECISIONS.md` |
| «Как на проду»: health, логи, лимиты, restore, честные ошибки | `portraits/LEARNING3_PROD.md` |
| Без доказательства — не «готово» | 26.11.2026, `DECISIONS.md` |

## Что подтвердил (с доказательством)

| Факт | Доказательство (`origin/dev`, если не сказано иное) |
|---|---|
| Production-упаковка L3 есть: compose, Caddy, Dockerfile api/web/personal/code-runner, worker-build, one-shot `migrate`, `docker/migrate.Dockerfile` | `deploy/compose.production.yml:63–77,122–129`, `deploy/README.md` |
| `/health/ready` проверяет 4 зависимости: control DB, Redis, personal-api, code-runner | `apps/api/src/health.controller.ts:16–61` |
| Rate limit общий через Redis, в prod fail-closed при недоступном Redis | `apps/api/src/common/rate-limit-shared.ts:36–57`, `apps/api/src/main.ts:9,45–55` |
| Логи: JSON-строка на запрос, `requestId`, без body/cookie/секретов | `apps/api/src/common/request-log.middleware.ts`, `docs/OPS_RUNBOOK.md:132–134` |
| Ops-probe: health, свежесть бэкапа (36 ч), mail, глубины очередей `provisioning/notifications/parent-digest` | `scripts/ops-health-check.mjs:11,39,125–128` |
| code-runner: `read_only`, `cap_drop: ALL`, tmpfs `noexec`, 1g/256 pid, сеть `runner` (`internal`), порт не публикуется | `deploy/compose.production.yml:222–257,295–302` |
| `docker.sock` — только в code-runner, `:ro`; сам README называет это root-equivalent | `compose.production.yml:236–238`, `deploy/README.md:33` |
| `CODE_RUNNER_EXTRA_CAPS` существует и может вернуть capabilities | `services/code-runner/app/main.py:353` |
| CI L3: typecheck+build+audit, migrate-dry (control/tenant/personal), docker-build, mobile-typecheck, creators-e2e и **ui-verify** | `.github/workflows/ci.yml` (jobs 9, 42, 75, 107, 137, 156, 167, 238) |
| `ui-verify` гоняет живой стек и 9 smoke-наборов | `ci.yml:296–311`, `package.json:106` (`verify:ui`) |
| Оба тега — предки `origin/dev` (`pre-production-2026-11-23` → `a374cde`, `production-hardening-2026-11-23` → `797f166`) | `git ls-remote --tags`, `merge-base --is-ancestor` |
| L3-бэкап 23.11 покрывает control + personal + 86 tenant + media; 88 дампов, 94 МБ; 5 каталогов в `backups/` | `backups/20261123T065724Z/MANIFEST.txt`, `ls sql | wc -l` |
| Restore-drill задокументирован: 10.11.2026, локальный Docker Postgres, RTO в 2 ч на пилотном объёме | `docs/BACKUP_RESTORE.md:73–93` |
| Секреты не в git: tracked только `*.env.example`; `.env`, `deploy/.env.production`, `backups/` в `.gitignore` | `git ls-tree -r origin/dev | grep .env`, `.gitignore:7,9,27` |
| Personal-контур рассчитан на ограниченную роль: `learning3_personal_app` (`rolsuper=f`, `rolbypassrls=f`), 25 RLS-политик, `app.user_id` на запрос; compose требует `DATABASE_URL_PERSONAL_APP` | локальный `psql`; `services/personal-api/app/main.py:26,97`; `compose.production.yml:160` |
| Школа: автобэкап тенантов живой — 26.11 20:25, 20 снимков на тенант (retention работает), 168 снимков в `tenants/` | `work/backups/tenants/*/server-*.db`, `server/tenants.mjs:72–99` |
| Школа: прод отвечает — `/healthz` 200 `{"ok":true}`, uptime ≈ 20,6 ч; `/` 200 за 0,6 с | `GET https://itbeta.ru/healthz` 26.11 12:36 UTC |
| В git школы есть прод-базовая ветка `prod/baseline-20261105` («exact itbeta.ru code snapshot 2026-11-05») | `git ls-remote --heads origin`, `git log -1 origin/prod/baseline-20261105` |

## Что неверно (в т.ч. в моём прошлом отчёте)

1. **«CI не покрывает smoke/UI» — мой прошлый вывод неверен.** На `origin/dev` есть job `ui-verify`, который поднимает API+web+personal и гоняет `verify:ui` = 9 smoke (personal, catalog, mobile, motion, chat, constructor, constructor-mobile, learn-certificates, learn-course). Локальное дерево этого job'а не содержит — я смотрел старый `ci.yml`.
2. **«Прод школы недоступен» — неверно.** В первый прогон был сетевой таймаут; повторно `/healthz` → 200, `/` → 200. Прод жив, но uptime 20,6 ч — перезапускался вчера.
3. **«`dev == origin/dev`» — неверно.** Локальный `dev` (`268925f`, 24.11) позади `origin/dev` (`e0fa452`, 26.11, merge `feat/p2-integration`) на **227** коммитов; грязь 93 = 57 M + 35 ?? + 1 D.
4. **«У L3 есть прод, и он расходится с git» — неточная рамка.** Прода L3 нет: `deploy/.env.production` отсутствует, из L3 в `docker ps` только dev `learning3-postgres`/`learning3-redis`, ни одного контейнера из `compose.production.yml`.
5. **«Школа: 83 грязных файла, ветка не запушена» — устарело за 20 минут.** Сейчас 89 файлов на `fix/migration-058-recovery` (тот же `b158808`, переключение в 20:25 по `reflog`), upstream нет. Состояние меняется на ходу — точку отката фиксировать нечем.
6. **«В git школы нет прод-baseline» — неверно.** `origin/prod/baseline-20261105` есть, но отстаёт: 61 файл в `server/`, `+15 017/−515` до локального HEAD (17.11), а правки 18–25.11 не лежат ни на одной ветке (свежайшая удалённая — `origin/nikita/homeworks`, 18.11).
7. **«`presentation` — просто грязный репозиторий» — сильнее.** У него **нет remote** и **ноль коммитов** на `master`: 5 066 изменений, 1 129 `presentation.html`, 7,4 ГБ. Это единственная копия контента школы.
8. **«116 бэкапов, 3.4 ГБ» — верно, но это локальные бэкапы.** В корне 60 `.db` (по 20: `registry`, `tenant-test_*`, `pre-migration-*`); **глобального `server-*.db` нет ни одного**; свежие — `registry` и tenant-снимки 20:25. Последний найденный снимок **прод**-данных — `backups/prod-20261110-170535` (server.db + tenants, 24 МБ, 10.11) — 16 дней.
9. **«Автобэкап при старте и стопе» — только стоп.** При старте `checkpoint()` (`work/server/index.mjs:88`), `backup()` — в `shutdown()` (`:1834–1844`); пишется БД **активного** тенанта (`work/server/db.mjs:362–400`), а не обязательно глобальная. README (`:105–110`) обещает `server-*.db` «при каждом старте и остановке» — такого файла нет.
10. **«Дампы 14 дней» / «дрилл 10.11» — верно, но дрилл был по снимку 10.11.** Снимок 23.11 не проверялся; артефакта/лога нет, только текст в доке.
11. **«Rate limit in-memory» (из runbook) — документ устарел.** Код — Redis + fail-closed (`rate-limit-shared.ts:44–57`); `OPS_RUNBOOK.md:110` всё ещё пишет «in-memory, перенос на Redis — волна 9». Так же `:21` обещает ready = DB+Redis, а код проверяет 4 зависимости.

## Чего не хватает

- **L3: расписание бэкапов не включено.** `systemctl list-timers 'learning3*'` → 0; `crontab -l` → пусто; юниты только в `ops/`. Снимку 77,6 ч при RPO 24 ч; в `compose.production.yml` сервиса бэкапа нет.
- **L3: один диск.** `/dev/nvme0n1p2` — и Postgres-volume, и `backups/`; `/mnt/usb` не смонтирован. Offsite/PITR нет (`BACKUP_RESTORE.md:99–102`).
- **L3: дампы без шифрования и чек-сумм.** В `scripts/backup.sh` нет gpg/age/sha256; 86 tenant-дампов содержат ПДн.
- **Нет commit-маркера нигде.** В образах L3 нет `GIT_SHA`/`image.revision`, у школы нет `/version` — даже при доступе нельзя доказать, какой коммит работает на проде.
- **Школа: нет CI/CD.** В `work` нет `.github`; 34 теста не гоняются на коммит; деплой — rsync по `scripts/build-atlas-release.mjs:125–126`, без canary.
- **Школа: restore-drill не найден** ни в `work/reports`, ни в `backups`; восстановление описано только словами README.
- **Школа: бэкап не покрывает глобальную БД** (`server-*.db` отсутствует, хотя README его обещает); копируется только `.db`, WAL/SHM не входят — в `tenants/platoxa/` лежат осиротевшие `server-2026-10-23_184330.db-shm/-wal` без `.db`.
- **CI L3 не покрывает:** isolation-матрицу (в `ops/` её больше нет, в CI нет job'а), `audit:design`, live AI eval, живой платёжный путь, нагрузку. `ui-verify` и `creators-e2e` идут с `DEMO_LOGIN_ENABLED=true` и `CREATORS_YOO_KASSA_SIMULATE=true`, а web поднимается через `npm run start`, не standalone.
- **Стоимость AI не измеряется:** на `origin/dev` `costUsd` нет вообще (`git grep` пуст), только `ai.usage` в `AuditLog` и токены в Redis на 48 ч (`apps/api/src/ai/ai.service.ts:130–150`).
- **Наблюдаемость:** дашбордов/истории нет, алерт = exit-code `ops:health` (крона нет), dead-letter частично (`failed > 25`), ошибки AI — только ручным SQL.
- **Секреты и доступы:** нет ротации, access-review, шифрования бэкапов, runbook на инцидент с ПДн (грепы по `OPS_RUNBOOK`/`SECURITY_REVIEW` пусты).
- **Прод-роль Postgres неизвестна.** Локально `learning3` — superuser (`rolsuper=t`) и обходит RLS; в проде не проверено.

## P0

| # | Риск | Доказательство | Если не чинить |
|---|---|---|---|
| P0-1 | **Приёмка не привязана к коммиту:** local `dev` −227 от remote, 93 грязных, тег на старом `a374cde` | `git rev-list --left-right --count`, `git status`, `git merge-base` | любой «зелёный» прогон подтверждает неизвестный код; релиз собирать не из чего |
| P0-2 | **Бэкапы L3 без расписания и offsite:** 0 таймеров, 77,6 ч, один диск, нет шифрования | `systemctl list-timers`, `crontab -l`, `df`, `backups/` | потеря хоста = потеря БД и бэкапов; RPO нарушен; утечка ПДн из дампов |
| P0-3 | **code-runner = root на общем хосте:** `docker.sock` без auth, `EXTRA_CAPS` не запрещён | `compose.production.yml:236–238`, `main.py:353`, `deploy/README.md:33` | escape из песочницы → доступ к хосту и данным |
| P0-4 | **У школы нет проверяемого состояния прода:** baseline 05.11 отстаёт на 61 файл `server/` (+15k строк), правки 18–25.11 не в git, worktree скачет по веткам (84→89 файлов), `presentation` — 0 коммитов, 5 066 изменений, 1 129 дек, remote нет | `git log origin/prod/baseline-20261105`, `git diff --stat`, `git reflog`, `git remote` в `presentation` | нет точки отката; один rsync или сбой диска = потеря контента и правок недель |
| P0-5 | **Прод школы без доказанного бэкапа и restore:** последний снимок прод-данных 10.11, дрилла нет, глобальная БД не бэкапится | `backups/prod-20261110-170535`, отсутствие отчёта о дрилле, `ls backups/server-*.db` | потеря оценок и работ детей; «бэкап есть» — только на словах |

## P1

| # | Риск | Доказательство |
|---|---|---|
| P1-1 | CI зелёный ≠ прод: smoke идут на demo/simulate и `next start`, нет isolation, `audit:design`, live AI/платежей, нагрузки | `ci.yml:238–320`, `package.json:106`, env-блок `ci.yml:273–276` |
| P1-2 | Бэкапы: нет шифрования/чек-сумм/offsite; школа копирует только `.db` (WAL/SHM вне снимка, есть орфаны) | `scripts/backup.sh`, `work/server/db.mjs:362–400`, `backups/tenants/platoxa/*.db-shm` |
| P1-3 | Секреты: нет ротации и access-review; владелец прод-ключей не зафиксирован | грепы по `OPS_RUNBOOK`/`SECURITY_REVIEW` пусты |
| P1-4 | Наблюдаемость: нет дашбордов, истории, пейджера, метрики стоимости AI | `scripts/ops-health-check.mjs`, `OPS_RUNBOOK.md:189–215`, `ai.service.ts:130–150` |
| P1-5 | Runbook расходится с кодом (health, rate limit) — оператор примет неверное решение | `OPS_RUNBOOK.md:21,110` vs `health.controller.ts`, `rate-limit-shared.ts` |
| P1-6 | Нельзя доказать, какой коммит на проде: нет SHA в образах L3, нет `/version` у школы | грепы по `Dockerfile`/`server/index.mjs` пусты |
| P1-7 | Production-стек L3 ни разу не поднимался целиком: нет `deploy/.env.production`, CI не на standalone | `ls deploy/.env.production`, `ci.yml` (web через `npm run start`) |
| P1-8 | Прод-роль Postgres не выведена; при superuser RLS personal обходится | локальный `psql`: `learning3|t`; прод не проверен |

## Задачи

| Задача | Приоритет | Владелец | Критерий готовности |
|---|---|---|---|
| Синхронизировать `dev` с `origin/dev`, commit + tag на HEAD, решить судьбу 93 файлов | P0 | devops + владелец | `git status` чистый/объяснён; тег на коммите приёмки |
| Включить расписание бэкапов L3 (таймер), `BACKUP_ROOT` на второй диск, алерт > 36 ч | P0 | devops | `list-timers` показывает юнит; снимок < 24 ч; алерт на пропуск |
| Restore-drill на копии прод-БД L3 + отчёт | P0 | devops | копия открывается; лог, дата, хост, RTO |
| School: baseline текущего прода (`prod/baseline-20261126`), initial commit `presentation`, push `work` | P0 | devops + school_backend | diff объяснён; в remote ветка/тег; откат возможен |
| School: restore-drill прод-БД, зафиксировать путь и расписание прод-бэкапа | P0 | devops + school_backend | копия открывается; расписание записано |
| code-runner: отдельный хост, сервисный токен API→runner, `EXTRA_CAPS` пуст в prod | P0 | devops + cpp_3d | runner без `docker.sock` на app-хосте; конфиг-тест |
| Commit-маркер: `GIT_SHA` в образы L3 и `/version` у школы | P1 | devops | прод отдаёт SHA = тегу |
| CI-гейт: isolation, `audit:design`, live AI/payment прогон, standalone | P1 | devops + reliability_qa | красный CI блокирует мерж |
| Шифрование бэкапов + sha256 в MANIFEST; проверка WAL-консистентности | P1 | devops | дампы зашифрованы; хеши есть; drill проходит на шифрованном снимке |
| Ротация секретов и access-review прод-ключей | P1 | devops + владелец | журнал ротации; список держателей |
| Метрика стоимости AI (ledger) и панели 5xx/очередей/latency | P1 | devops + data_analyst | 4 панели + пейджер; месячная сверка |
| Truth-pass runbook: health, rate limit, бэкап-расписание | P2 | devops | каждая строка совпадает с кодом |

## Открытые вопросы

1. Есть ли у меня доступ к прод-хосту школы и прод-кластеру L3, кто даёт окно на restore-drill?
2. Какой RPO/RTO считаем целевым: школа и L3 отдельно?
3. Где offsite (S3/второй диск) и кто оплачивает?
4. Кто владелец прод-секретов и как их ротировать?
5. Где реально лежат и чем снимаются прод-бэкапы школы (сервер, расписание, кто проверял restore)?
6. Обязателен ли зелёный CI для мержа в `dev` (branch protection) или это договорённость?
7. Кто сейчас переключает ветки и правит `work` (в 20:25 — `fix/migration-058-recovery`)? Нужна договорённость, иначе baseline нельзя зафиксировать.

## Токены

Изучение: input ≈ 140–190k, output ≈ 16–24k (второй проход — проверка по `origin/dev`).
Реализация: sync/baseline + restore — 250–400k; бэкап-расписание/шифрование — 120–200k; CI-гейт — 200–350k; sandbox host — 150–250k; observability — 150–250k; commit-маркер — 30–50k.

## Подпись специалиста

Проверил: `devops`, 26.11.2026, режим «только чтение и план».
Факты с источниками:
1. Локальный `dev` L3 на 227 коммитов позади `origin/dev` — `git rev-list --left-right --count`.
2. У L3 нет запущенного прода: нет `deploy/.env.production`, в `docker ps` только dev Postgres/Redis.
3. Бэкапы L3: 0 таймеров, снимок ≈77 ч — `systemctl list-timers`, `crontab -l`, `backups/`.
4. Школа: последний прод-снимок 10.11, restore-drill не найден, `/healthz` с этой машины — 000.
5. `code-runner` с `docker.sock` — root-equivalent — `deploy/compose.production.yml:236–238`, `deploy/README.md`.

Подпись: **devops**, 26.11.2026.
