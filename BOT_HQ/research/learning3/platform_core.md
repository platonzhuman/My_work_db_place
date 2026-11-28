# platform_core — backend (NestJS/Prisma, control/tenant/personal, auth, RBAC, isolation, queues, YooKassa, backups)

Дата: 2026-11-26. Режим: только чтение. Правок в коде, миграций, установок и коммитов не было.
Репо: `~/Documents/Learning3-v4`, ветка `dev`, HEAD `268925f`, 93 грязных файла на момент чтения.

## Что я прочитал

Документы (`docs/`):
- `PRODUCTION_ARCHITECTURE_V1.md` (731 стр., 2026-10-26) — канон: tenant, роли, sandbox, commerce, AI.
- `ROLE_FEATURE_MODEL.md` (2026-10-28) — capabilities, features, кастомные роли, onboarding из 5 вопросов.
- `SECURITY_REVIEW.md` — чеклист Wave 4/9, webhook, идемпотентность, admin gate, consent.
- `BACKUP_RESTORE.md` — цели RPO/RTO, drill от 2026-11-10.
- `TEACHER_PAYOUTS.md` — выплаты, 54-ФЗ, флаг и юридический гейт.
- `TOKEN_ECONOMICS.md` (2026-10-28) — CNT, маржа, wallet/reservation, hard limits.
- `PRODUCTION_READINESS_2026-11-23.md`, `PRODUCTION_READINESS.md`, `AUDIT_2026-11-23_PRODUCTION_GAPS.md`, `OPS_RUNBOOK.md`, `DSAR_RETENTION.md`.
- `packages/contracts/src/index.ts` — `ROLE_PERMISSIONS`, `FEATURES`.

Код:
- `apps/api/src/config/env.ts`, `main.ts`, `health.controller.ts`, `common/*` (guards, rate limit, tenant/personal/control Prisma, audit, exceptions), `auth/*`, `organizations/*`, `delivery/*` (billing, students, certificates), `creators/*`, `payments/yookassa.client.ts`, `provisioning/*`, `personal/*`, `ai/ai.service.ts`, `worker.ts`, `.github/workflows/ci.yml`, `deploy/compose.production.yml`, `scripts/backup.sh`, `scripts/restore-drill.sh`, `scripts/production-migrate.sh`, `scripts/env-production-check.mjs`.

Сессии: `~/.local/share/opencode/opencode.db`, 63 сессии с `directory like '%Learning3-v4%'`. Прочитаны пользовательские сообщения и текстовые ответы, tool-логи не тянул. Большинство сообщений в этих сессиях — промпты субагентов (аудиты Wave 8); цели владельца по backend в основном зафиксированы в документах и в одном сообщении со списком production-шагов (ниже).

Подробный аудит RLS и матрица «эндпоинт → скоуп → ожидаемый отказ» лежат отдельно: `ops/proposed/personal-rls-audit.md`. Исполняемый тест — `ops/proposed/cross-tenant-isolation.test.mjs` (reliability_qa): **37 passed, 3 skipped (37 executed), exit 0**; counts, known gaps, captured и все хеши — в стабильном `~/.orca/bots/reliability-qa/artifacts/CURRENT.txt`, inline-хеши не цитирую. Здесь — только выводы, без копии.

## Цели владельца, которые нашёл

- «Не как обычно. Как на проду. Чтобы было красиво, честно и работало» — `OWNER_PORTRAIT.md`, дата среза 26.11.2026.
- «организации и их изоляция», «безопасность, бэкапы, восстановление», «токены, подписки и маржа 200–300%», «чтобы „один человек-энтузиаст“ и „ООО на 500 человек“ работали в одной системе» — `OWNER_PORTRAIT.md`, 26.11.2026.
- Дословно, сессия «Разбор вчерашней работы в сервисе и статуса курсора», 2026-11-17: «1. Checkpoint commit + tag + push текущего дерева. 2. Определить production-ветку: main или dev. 3. Добавить Dockerfile для web, API и worker. 4. Собрать production compose… 5. Вынести code-runner в private network, убрать публичный 4200. 6. Добавить migration job: control → tenant → personal → RLS. 7. Настроить S3/общий volume, Redis rate limit, deep health. 8. Обновить уязвимые зависимости и прогнать regression. 9. Починить изоляцию foundation/lifecycle тестов».
- «Без ключей оплата не создаётся (fail-closed); ручные счета допустимы, фиктивные оплаты запрещены» — `PRODUCTION_ARCHITECTURE_V1.md`, 2026-10-26.
- «Проверка детерминированная; AI не заменяет тесты»; «Единственная точка вызова — `AiService`; провайдер и модель только через env» — там же.
- «Включённую функцию можно выключить только владельцу с повторным вводом пароля. Данные сохраняются, раздел скрывается, API закрывается» — `ROLE_FEATURE_MODEL.md`, 2026-10-28.
- RPO ≤ 24 ч, RTO ≤ 2 ч, retention 14 дней — `BACKUP_RESTORE.md`, drill 2026-11-10.
- «No negative balance; atomic reserve before job, consume actual usage, release unused»; маржа 200–300% — `TOKEN_ECONOMICS.md`, 2026-10-28.
- «Код выплат на карту не пишется до письменного юридического заключения»; в production API не стартует с `TEACHER_PAYOUTS_ENABLED=true` без `TEACHER_PAYOUTS_LEGAL_SIGNOFF` — `TEACHER_PAYOUTS.md`.
- «Перед широким запуском нужен внешний review» — `SECURITY_REVIEW.md`.

## Что сделано

| Гарантия | Статус | Доказательство |
|---|---|---|
| Tenant = отдельная БД на организацию | done | `TenantPrismaService.forOrganization` (`common/tenant-prisma.service.ts:12–31`), `provisionTenant` создаёт БД и применяет схему (`provisioning/provision-tenant.ts:104–205`) |
| Provisioning с ретраями | done | BullMQ `attempts: 3`, exponential backoff (`provisioning/provisioning.queue.ts:21–24`); при ошибке org → `FAILED`, job.error сохраняется |
| Org-контекст и path-match | done | `OrgContextGuard` (`common/org-context.guard.ts:66–77`), `assertOrgPath` на 11 маршрутах `organizations.controller.ts` |
| Пароли и сессии | done | scrypt (`auth/password.ts`), 32-byte token, в БД только sha256 (`auth.service.ts:644–651, 670`), cookie httpOnly/SameSite=Lax/secure в prod, TTL 30 дней, кэш 20 с + revoked-ключи (`auth/session-cache.ts:4–6`) |
| CSRF/origin | done | для POST/PUT/PATCH/DELETE origin обязателен в prod, кроме payment webhooks (`main.ts:99–118`) |
| Rate limit общий между репликами | done | Redis fixed-window, fail-closed в prod (`common/rate-limit-shared.ts:36–60`, `main.ts:16–44`) — это закрывает P0 из аудита 23.11 («лимит в памяти») |
| Health | done | `/health/ready` проверяет control DB, Redis, personal-api, code-runner (`health.controller.ts:19–70`) — P0 из аудита закрыт |
| Платежи школы | done | только `payment.succeeded` + повторный `getPayment` у провайдера, сверка `payment.id`, суммы и валюты (`delivery.service.ts:2378–2389, 2430–2470`); `Idempotence-Key` (`payments/yookassa.client.ts:83`) |
| Платежи Creators | done | те же проверки + условные переходы `PENDING→PAID`, terminal-состояния не воскресают, audit (`creators.service.ts:2150–2235`); webhook IP allowlist + уникальность событий (`:1950–1990`) |
| Fail-closed env | done | `AI_STUB_ENABLED=false`, demo off, `MAIL_PROVIDER=resend`, https-origin, live YooKassa flags (`config/env.ts:121–220`), проверяется `env-production-check.mjs` |
| Бэкапы | done (базово) | dump control + personal + все tenant DB + media, retention 14 дней (`scripts/backup.sh`); drill восстанавливает control/personal/3 tenant и сверяет counts (`scripts/restore-drill.sh`) |
| RLS для `personal-api` | done | 25 таблиц / 25 политик, `FORCE ROW LEVEL SECURITY`; проверено на **локальном стенде** (тот же образ, что в compose): `learning3, rolsuper=true`, 25/25. Прод не сверен, сверка за владельцем |
| DSAR | done | export zip + erase, answer keys вычищаются (`personal.service.ts:458–460, 1150–1153`) |
| Очереди | partial | BullMQ для notifications, provisioning, parent-digest, living-generation; consumer — `worker.ts`; отдельного dead-letter/retention монитора нет |
| CI | partial | build, `npm audit --omit=dev --audit-level=high`, api/web tests, env-check, migration dry-runs (`.github/workflows/ci.yml`); нет e2e/isolation/smoke |

## Что не сделано / сломано

| Цель | Статус | Доказательство | Что мешает |
|---|---|---|---|
| RLS — второй барьер для Nest | not done | Nest читает `DATABASE_URL_PERSONAL` (`env.ts:44`, `personal-prisma.service.ts:8`), `app.user_id` не ставит; роль — superuser → `FORCE RLS` обходится. Поверхность — **13 смонтированных маршрутов** (`PersonalController`: sessions/export/erase) | Нужна APP-роль + `SET LOCAL app.user_id`; отдельная задача 2–3 дня |
| `/personal/living/*` на Nest | not mounted | `PersonalLivingController` не зарегистрирован в `personal.module.ts` (только `PersonalController`), `PersonalLivingService` не провайдится; живой living — Python `:4100` | Решить: монтировать (тогда +RLS-задача) или удалить как дубль; сейчас это мёртвый код |
| `/materials/*` | not mounted | `MaterialsModule` намеренно не импортирован в `app.module.ts` (комментарий в `materials.module.ts`); модели `SourceMaterial`/`MaterialExtractionJob` в tenant-схеме есть, миграция 0007 применяется, но HTTP-путь на `:4000` — Express 404 | Решить: включить модуль (затем проверить MATERIAL_NOT_FOUND и foreign-vs-random) или убрать код/доки; сейчас фича недоступна |
| Изоляция Personal на уровне БД | partial | живые Nest-маршруты держатся на `userId` в коде (`personal.service.ts:1041–1053`); Python living — на `userId` + RLS (`main.py:600–605`) | Один пропущенный фильтр = чужие данные; выделенного isolation-теста в CI нет |
| `/students/:id` не отдаёт чужих | broken | staff получает глобального `control.user` по id без проверки членства: `200 {user:{id,name,email}}` (`delivery.service.ts:563–595`) | Нет проверки enrollment/parentLink/self/taught; **P1** — см. риски |
| Кастомные роли и выключение функций | partial | модели `OrganizationRole`/`OrganizationFeature` есть (`control/schema.prisma:186–217`), seed есть (`common/access-seed.ts`), guard читает permissions/features; **API управления ролями/функциями нет** | Нет маршрутов создания роли/тумблера функции с паролем владельца |
| AI credits / wallet / reservation | not done | только дневные счётчики в Redis + `AuditLog` (`ai/ai.service.ts:108–149`); моделей `AiWallet/AiCreditLot/AiLedgerEntry` в схеме нет | Нет ledger → нельзя свести маржу с фактом провайдера |
| Выплаты учителям | not done (by design) | только отчёт `teacher-payout`, флаг закрыт (`delivery.service.ts:2212–2261`, `env.ts:217`) | Ждёт юридического заключения — это не дефект |
| Offsite-бэкапы и PITR | not done | `BACKUP_ROOT` локальный диск/папка, WAL не архивируется (`BACKUP_RESTORE.md`, `scripts/backup.sh`) | RPO ≤ 24 ч, а не 15 мин; потеря хоста = потеря бэкапа |
| Retention AuditLog | not done | prune-скрипт есть только для `CreatorPaymentEvent` (`scripts/creators-events-prune.mjs`); audit — «≥ 12 мес» черновик (`DSAR_RETENTION.md`) | Нет job, нет политики |
| Пул соединений tenant | partial | `Map<string, PrismaClient>` без лимита/eviction, у каждого клиента дефолтный пул (`tenant-prisma.service.ts:12–31`) | При десятках активных tenant — давление на `max_connections` |
| Чистое состояние для деплоя | not done | 93 грязных файла при `dev == origin/dev` | Непонятно, что именно уедет в прод; тег `production-hardening-2026-11-23` не включает текущие правки Personal |
| E2E / isolation в CI | not done | `.github/workflows/ci.yml` — unit/build/migration dry, без живого стека | Пересекается с `reliability_qa` (доказательство), не дублирую |

## Уязвимости и риски

**P0 — RLS не защищает Nest.** Personal-БД общая; для 13 живых Nest-маршрутов (sessions/export/erase) единственный барьер — `userId` в коде. Living на Nest не смонтирован, поэтому его отсутствие RLS сейчас не эксплуатируется — но если контроллер включат, он попадёт в тот же режим. Прямой утечки не нашёл, но любая новая ручка без фильтра отдаст чужое. Плюс обратный риск: переключение на APP-роль без `SET LOCAL` даст ноль строк и уронит Personal. Что будет, если не чинить: нельзя заявлять «defense in depth» для внешних клиентов и данных учеников; цена ошибки — PII взрослых учеников.

**P1 — `/students/:id` отдаёт имя и email любого существующего пользователя.** Воспроизведение: staff-роль (OWNER/ADMIN/METHODOLOGIST/CURATOR), id пользователя вне организации → `200` с `user.email`. Организацию можно создать самому и стать OWNER, поэтому фактически доступен любому аутентифицированному при знании UUID. UUID v4 случайный — эксплуатация ограничена, но это PII и прямое нарушение границы tenant. **Подтверждено живым прогоном** на свежей сборке API без вотчеров: `GET /students/{чужой id}` → `200` с `"email"`, тот же запрос с random uuid → `404`; 33/35, обе красные — checks students (`reliability_qa`, логи `matrix-fresh-build.log`, `matrix-2026-11-26.log`). Фикс: 404, если нет членства STUDENT в организации и это не self/parent/taught.

**P1 — «зелёный» не привязан к коммиту.** 93 файла грязные, при этом `dev == origin/dev`. Любой прогон тестов и сборка идут с локального дерева; на другой машине этого кода нет. Что будет, если не чинить: приёмка подтверждает состояние, которого нет в git; деплой с этой машины может увезти незакоммиченное.

**P1 — бэкап без offsite и PITR.** Ночной dump на локальный диск/папку. Потеря хоста/диска = потеря и БД, и бэкапов; откат — до 24 ч назад. Для платного продукта с платежами это мало.

**P2 — метрики AI не сходятся с деньгами.** `recordUsage` пишет Redis-счётчики на 48 ч и строку audit, но ledger/резервирования нет. Заявленная маржа 200–300% не проверяема по факту; при росте генерации это риск незаметного убытка.

**P2 — кастомные роли/функции заявлены, но не управляются.** Схема и guard готовы, API нет: владелец не может включить/выключить функцию с паролем, как обещает `ROLE_FEATURE_MODEL.md`.

**P2 — пул tenant-клиентов.** Каждый активный tenant держит свой Prisma pool; eviction нет. На пилоте 30 потоков/300 учеников, вероятно, переживёт; на 86 демо-тенантах стенда уже повод мерить `pg_stat_activity`.

**P2 — drift документации.** `PRODUCTION_READINESS_2026-11-23` говорит «19 RLS policies» — в коде 25; аудит 23.11 говорит «rate limit в памяти» — в коде Redis. Доки отстают от кода, и по ним нельзя принимать решение без проверки.

## Задачи

| Задача | Приоритет | Владелец | Зависимости | Критерий готовности | Оценка |
|---|---|---|---|---|---|
| Зафиксировать дерево: commit + tag + push (после разрешения) | P0 | l3_lead / владелец | — | `git status` чистый, тег на HEAD, прогон тестов с тега | 0.5 дня |
| Personal: APP-роль + `SET LOCAL app.user_id` для Nest | P1 | platform_core | решение владельца, тест изоляции | все 13 смонтированных Personal-маршрутов зелёные на APP-роли; owner-роль не используется | 2–3 дня |
| Фикс `/students/:id`: 404 без связи с организацией | P1 | platform_core | разрешение на правку | foreign user = random uuid по статусу и телу; нет email в ответе | 0.5 дня |
| Cross-tenant isolation test в CI | P1 | reliability_qa (я — матрица) | фикс выше | тест на живом стеке в CI, падает при регрессе | 1 день |
| Offsite-бэкап + WAL/PITR | P1 | platform_core / ops | выбор хранилища | restore с offsite на чистом хосте, RPO ≤ 15 мин или явно принятый риск | 2–3 дня |
| Ledger AI-usage: `AiUsageEvent` + сверка с провайдером | P1 | platform_core | доступ к биллингу провайдера | месячная сверка CNT/₽ расходится < 2% | 3–5 дней |
| API ролей/функций + выключение с паролем владельца | P2 | platform_core | продуктовая приоритизация | владелец создаёт роль, выключает функцию, API закрыт, данные целы | 2–3 дня |
| Лимит/eviction tenant-клиентов | P2 | platform_core | нагрузочный тест | при 50 активных tenant соединений < лимита Postgres | 1 день |
| Retention AuditLog | P2 | platform_core | юридическая цифра | job удаляет старше N месяцев, dry-run по умолчанию | 0.5 дня |

## Открытые вопросы

1. **RLS сейчас или в бэклоге?** Варианты: (а) принять один барьер и убрать обещание из доков; (б) APP-роль + `SET LOCAL` в этом цикле; (в) перенести Personal за `personal-api`. Рекомендация: (а) сейчас + (б) отдельной задачей, пока не появятся внешние клиенты с данными учеников.
2. **Какая роль в проде?** Нужен вывод `select current_user, rolsuper ...` с прод-БД. Если `rolsuper=true` — дыра в барьере; если `false` — Personal уже отдаёт ноль строк, это авария.
3. **Разрешение на фикс `/students/:id`** — 4 строки + тест. Без него тест изоляции будет красным по факту.
4. **Целевое хранилище бэкапов** (S3-совместимое / второй диск / другой хост) и приемлемый RPO. Без ответа P1 не закрыть.
5. **Кастомные роли и features — нужны пилоту или после?** Если пилоту, это отдельный срез, а не «полировка».
6. **Границы платежей на пилоте:** только школа или ещё Creators live? От этого зависит, какие webhook-контуры считаются production-критичными.

Пересечения: с `reliability_qa` — доказательство изоляции (матрица у меня, исполнение у него); с `course_engine` — стоимость генерации (моя часть — инфраструктура и ledger, не цена курса); с `product_design` — состояния ошибок API; с `learning_experience` — контракт Personal API и возрастные гейты.
