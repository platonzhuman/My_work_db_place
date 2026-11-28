# reliability_qa — security, QA, SRE

Дата: 2026-11-26. Режим: только чтение и план, код/БД/деплой не менялись.
Точка привязки: `HEAD 268925f`, ветка `dev`, грязное дерево 58 tracked + 34 untracked
(плюс мой untracked `ops/proposed/`). Вопрос, который закрывал: **что можно доказать
за один день и что из этого блокирует прод.** Архитектуру изоляции не пересказываю —
это зона `platform_core`; здесь только доказательство и проверяемость.

## Что я прочитал

Документы (`~/Documents/Learning3-v4/docs/`):

- `PRODUCTION_READINESS_2026-11-23.md` (2026-11-23) — что закрыто в hardening.
- `AUDIT_2026-11-23_PRODUCTION_GAPS.md` (2026-11-23) — аудит дыр до hardening.
- `SECURITY_REVIEW.md` — чеклист, Wave 4 закрыта 2026-11-15.
- `PERSONAL_QA.md` (2026-10-28) — QA-план Personal старого цикла.
- `OPS_RUNBOOK.md` — health, rate limit, бэкапы, алерты, DSAR.
- `BACKUP_RESTORE.md` — цели RPO/RTO, drill, чего нет.
- `CODE_SERVER.md` — мастерская, границы.
- `DOMAIN_SANDBOXES.md` (2026-10-29) — контракт песочниц, что реализовано.
- `README`/`AGENTS.md` репозитория — рабочий договор (тесты, «готово» только с прогоном).

Код и конфиги:

- `.github/workflows/ci.yml` целиком — 7 job'ов, что реально гоняется.
- `services/code-runner/app/main.py` — флаги docker, лимиты, `extra_caps`, языки.
- `services/code-runner/docker-compose.yml`, `services/personal-api/docker-compose.yml`.
- `deploy/compose.production.yml` — сети, порты, `docker.sock`, Caddy.
- `apps/web/components/personal/sandbox-preview.ts`, `sandbox-card.tsx` — iframe, CSP.
- `services/personal-api/app/terminal_sandbox.py` (1523 строки) и
  `services/personal-api/tests/test_terminal_sandbox.py` (34 теста).
- `scripts/backup.sh`, `scripts/restore-drill.sh`, `scripts/ops-health-check.mjs`.
- Артефакты прошлых прогонов: `backups/20261123T065724Z/`, `backups/l3d_*`.

История сессий OpenCode (`~/.local/share/opencode/opencode.db`, только `type='user'`):

- В каталоге `%Learning3-v4%` — 63 сессии, 253 пользовательских сообщения.
- Прочитаны заголовки всех и тексты 8 сессий по зоне: «Audit terminal sandbox security»,
  «Build real terminal filesystem sandbox», «Fix sandbox engine end to end»,
  «Audit multi-language sandbox runner», «Audit VS Code-like sandbox UI»,
  «Audit Wave 8 security/data», «Wave 8 security audit», «Final security verification».
- Наблюдение: почти все user-сообщения в этих сессиях — брифы субагентов, не цели
  владельца. Поэтому цели ниже взяты из документов, а не реконструированы по памяти.

## Цели владельца, которые нашёл

- «Тесты обязательны. Каждый шаг закрывается проверкой: `npm run typecheck`, тест или
  скрипт на новое правило API, smoke затронутого экрана. Не сообщать «готово» без прогона.»
  — `AGENTS.md`, раздел «Правила», п. 3 (в дереве с 2026-11-06).
- «5–7 живых интервью и 10 живых учеников / pilot 100–200»;
  «Dedicated runner host для жёсткой изоляции `docker.sock`» — `PRODUCTION_READINESS_2026-11-23.md`,
  раздел «Внешние условия, которые нельзя подделать кодом», 2026-11-23.
- «RPO ≤ 24 ч», «RTO ≤ 2 ч», «Retention 14 дней» — `BACKUP_RESTORE.md`, таблица «Цели».
- «Перед широким запуском нужен внешний review»; «Critical/high без принятого риска →
  стоп широкого запуска» — `SECURITY_REVIEW.md`, 2026-11-15.
- «Не считать зелёный unit-тест доказательством нагрузки» — `SECURITY_REVIEW.md`, раздел Load tests.
- «пока владелец не сказал «делаем» — только читать, изучать, писать план» —
  `~/Documents/bot-hq/RESEARCH_PROTOCOL.md`, 26.11.2026.

## Что сделано

Доказательства за сегодня (артефакты в `~/.orca/bots/reliability-qa/artifacts/`):

- **Матрица изоляции собрана и прогнана на свежей сборке.** `npm run build -w @learning3/api`
  (tsc, чисто), `node apps/api/dist/main.js` без вотчеров, плюс `personal-api` и `code-runner`
  отдельно. Один файл `ops/proposed/cross-tenant-isolation.test.mjs` (untracked, не в ветке).
  Правило: чужой id и случайный uuid должны дать одинаковый статус и тело, отдельно по роли.
  Итог: **33/35 PASS, exit 1** — лог `matrix-fresh-build.log`.
  - Покрыто: Personal Python и Nest (sessions detail/export/drafts), public-каталог,
    `/courses/:id`, `/organizations/:id` и `/organizations/:id/members`,
    `/chats/conversations/:id`, `/creators/courses/:id`, `/groups/:id`,
    `/learning/courses/:id` от STUDENT, `/students/:id`.
  - Две красные — подтверждённый P2 `GET /students/:id`: чужой id → 200 с `email`,
    случайный → 404 (находка `platform_core`, §5 аудита).
  - Детерминизм: повторный прогон дал побайтово тот же лог (`sha256 19b9e9da…`).
  - `ALLOW_KNOWN_GAPS=1` → 33/33 + 2 known gaps, exit 0 — режим для CI до фикса.
- **Песочница code-runner проверена вживую: 5/5.** Сеть наружу (`1.1.1.1:80`) — отказ;
  `/` read-only; `uid 65534`; `/tmp` noexec. Лог `sandbox-2026-11-26.log`.
  Первая версия теста ложно падала на `/tmp`: `python /tmp/x.py` работает и на noexec,
  исправлено на прямой exec файла — то есть проверка честная, а не «зелёная по ошибке».
- **Статически подтверждено по коду:** флаги раннера (`--network none`, `--ipc none`,
  `--read-only`, `tmpfs`, `--cap-drop ALL`, `--pids-limit`, `--memory/--cpus`,
  `--user 65534`, `no-new-privileges` по умолчанию) — `services/code-runner/app/main.py:365–406`;
  `terminal_sandbox` не запускает shell, ходит только по temp-dir, проверяет выход за root
  (`:709`), распаковка tar с `filter="data"` (`:1437`), 34 теста на traversal/лимиты.
- **Найден мёртвый, но опасный для отчётности код:** `PersonalLivingController` не
  зарегистрирован в `personal.module.ts`; `/personal/living/*` на Nest — несмонтированный
  Express-404. Живой living только в `personal-api`. Передано `platform_core` — иначе
  покрытие в аудите будет фантомным.
- **CI проверен по факту:** `typecheck` (build + `npm audit --omit=dev --audit-level=high` +
  web/api unit + env-check + prisma validate), `personal-migrate-dry`, `tenant-migrate-dry`,
  `creators-migration`, `docker-build` (api/worker/web/migrate), `mobile-typecheck`,
  `creators-e2e` с Postgres/Redis. Это сильнее, чем описано в аудите 23.11.
- **Бэкапы и drill существуют и проверялись:** `backups/20261123T065724Z` — control+personal+
  86 тенантов+media (`MANIFEST.txt`), drill описан 2026-11-10, восстановление в `l3d_*`.

## Что не сделано / сломано

- **Изоляция не в CI.** Матрица лежит в `ops/proposed/` и не гоняется ни в одном job'е.
  Регресс в изоляции сейчас поймает только человек.
- **Write-пути не проверены.** Все 35 проверок — чтение. `DELETE/PATCH/PUT` по чужому id
  не тестировались (нужны безопасные фикстуры).
- **P1 `/students/:id` открыт** (лид поднял приоритет 2026-11-26). Фикс из аудита `platform_core` (§5) не применён;
  поэтому тест по умолчанию красный.
- **Бэкапы не автоматизированы на этой машине.** `systemctl list-timers 'learning3*'` — 0,
  в `crontab` записей нет. Последний снимок `2026-11-23T06:57Z`, на момент отчёта это ≈77 ч
  при цели RPO ≤ 24 ч. `ops-health-check` с дефолтом 36 ч уже отдал бы failure — но и он
  не стоит в таймере. Off-host копии и PITR нет (это и в доке признано).
- **CI не гоняет:** `test:foundation`, `test:lifecycle`, `smoke:personal`, live-AI evals,
  нагрузочные прогоны. Причина части из них — нестабильность на общем demo state
  (аудит 23.11), но это значит, что зелёный CI **не** равен «срез живой».
- **Матрица покрывает 6 из 8 строк.** `/materials/:id/extraction` и `/live/events/:id` —
  SKIP: `SourceMaterial`/`LiveSession` пусты во всех 12 локальных тенантах, фикстуры нет.
- **Доки расходятся с кодом** (подробно в рисках): OPS_RUNBOOK, AUDIT, SECURITY_REVIEW,
  PERSONAL_QA, DOMAIN_SANDBOXES. Для приёмки это хуже, чем отсутствие доки: по ним можно
  принять неверное решение.

## Уязвимости и риски

| # | Риск | Сев. | Доказательство |
|---|---|---|---|
| R1 | `/students/:id` отдаёт имя и email пользователя вне организации (нужен UUID) | P1 (решение лида 2026-11-26) | живой прогон: 200 vs 404, в теле `email`; фикс не применён |
| R2 | Бэкап-контур фактически ручной: RPO 24 ч не выполняется, алерта о пропуске нет | P1 (SRE) | 0 таймеров, 0 cron, снимок 77 ч, off-host нет |
| R3 | `code-runner` держит `docker.sock` (root-эквивалент) и не имеет аутентификации; защита — только приватная сеть | P1 | `deploy/compose.production.yml:238`, в `main.py` нет auth; dedicated host — внешнее условие |
| R4 | `CODE_RUNNER_EXTRA_CAPS` может вернуть контейнеру capabilities; в prod это тихая деградация изоляции | P1 (конфиг) | `main.py:351–354`; нет assert, что в prod переменная пуста |
| R5 | React-preview тянет скрипты с `unpkg.com` (offline/пилот и supply-chain) | P1 (offline) / P2 (security) | `sandbox-preview.ts:11,85`; iframe `sandbox="allow-scripts"` (`sandbox-card.tsx:550`) — родитель недоступен, но внешняя зависимость остаётся |
| R6 | Доки описывают несуществующее или отменённое состояние → ложная уверенность при приёмке | P2 | `OPS_RUNBOOK.md:110` «in-memory» vs Redis-shared `main.ts:48`; `AUDIT:35–41` «нет Dockerfile» vs `docker-build` job; `SECURITY_REVIEW:13` audit «[ ]» vs gate в CI; `AUDIT:105` «SQL read-only проверен» vs в раннере нет SQL; `PERSONAL_QA` от 2026-10-28 про старый цикл |
| R7 | SQL-песочница: заявлена в аудите, в execution-plane отсутствует; UI может выдать textarea за исполнение | P2 | `DOMAIN_SANDBOXES.md` «SQL ещё не в runner» vs `AUDIT:105`; `main.py` языки — python/js/c/cpp/csharp/lua |
| R8 | Rate limit: в доке «in-memory, перенос в волну 9», в коде уже Redis с локальным fallback; на нескольких инстансах вне prod поведение может отличаться от ожиданий | P2 | `rate-limit-shared.ts`, `main.ts:48` |

Сходится с другими: R1 — `platform_core` (§5), R5 — `product_design` (preview), R7 —
`course_engine` (subject-match и «что реально исполняется»).

## Задачи

Порядок — по цене и по тому, что блокирует прод.

1. **P1 `/students/:id` → 404 без PII** (фикс `platform_core`, §5). Приёмка: матрица
   зелёная без `ALLOW_KNOWN_GAPS`; чужой id = случайный uuid по статусу и телу.
2. **Матрица в CI** отдельным job'ом `isolation` (postgres service, миграции, RLS,
   api+personal+runner). Приёмка: PR краснеет при регрессе; лог приложен к job'у.
   Нужно право писать в `.github/` — сейчас есть только `ops/proposed/`.
3. **Write-пути:** `DELETE /personal/sessions/:id`, `PUT /personal/living/projects/:id/workspace`
   по чужому id. Фикстуры — два demo-пользователя, чтобы при баге страдал только тестовый
   объект. Приёмка: отказ + данные владельца целы (проверка вторым чтением).
4. **Бэкап-контур:** включить systemd-таймеры, `BACKUP_ROOT` на второй диск, off-host копия,
   алерт «снимка нет > 36 ч». Приёмка: `ops:health` зелёный, свежий drill-лог, RPO ≤ 24 ч.
5. **CI-покрытие среза:** `test:foundation`, `test:lifecycle`, `smoke:personal` — либо
   зелёные, либо явно помечены `quarantine` с владельцем и датой. Приёмка: список в CI
   совпадает с тем, что реально проверяет срез.
6. **Раннер:** assert в prod, что `CODE_RUNNER_EXTRA_CAPS` пуст; сервисный токен API→runner;
   dedicated host до широкого запуска. Приёмка: конфиг-тест + запись в runbook.
7. **Preview без интернета:** локальный React runtime вместо unpkg. Приёмка: preview
   работает с отключённой сетью.
8. **Правда в доках:** OPS_RUNBOOK (rate limit), AUDIT (статусы P0), SECURITY_REVIEW
   (audit/IDOR/sandbox), PERSONAL_QA (пометить superseded), DOMAIN_SANDBOXES (SQL).
   Приёмка: каждая строка либо с ссылкой на код/тест, либо «не сделано».

## Открытые вопросы

1. **Прод-роль Postgres:** `POSTGRES_USER` — ограниченная роль или superuser? От ответа
   зависит, баг это или архитектурная дыра (вопрос `platform_core`/владельца, доступа к проду нет).
2. **Два барьера или один** для организаций и данных учеников? Для Personal лид уже решил:
   один барьер + честная запись в доках. Для детей это решение нельзя переносить молча.
3. **Dedicated runner host:** когда и на чём? Без него `docker.sock` остаётся root-эквивалентом
   на общем хосте, и это внешнее условие, а не задача кода.
4. **Куда бэкапить:** второй диск, S3 или и то и другое? Нужен ответ, чтобы закрыть RPO
   и off-host, а не просто «включить таймер».
5. **Прод-ветка:** `main` — заглушка, `dev` объявлена production, аудит 23.11 фиксировал
   неопределённость. Для CI-гейтов нужно одно имя.
6. **Приоритет unpkg:** тянем до пилота или после? Влияет на офлайн-демо и на пилотные
   устройства с плохой сетью.
