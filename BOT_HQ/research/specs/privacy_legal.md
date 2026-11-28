# privacy_legal — 152-ФЗ / GDPR, согласия, minors, данные

**Статус:** проверено специалистом `privacy_legal`, 26.11.2026, второй проход — по `origin/dev`, а не по локальному дереву. Режим чтения: ничего не запускал, не менял, не коммитил.
**База доказательств:** `Learning3-v4`, `origin/dev` = `e0fa452` (26.11). Локальный `dev` = `268925f`, 93 грязных файла и 227 коммитов позади — на нём проверять нельзя. Школа — `work`, `HEAD` = `b158808` (17.11, ветка `fix/migration-058-recovery`), ссылки на коммит, не на рабочее дерево.
**Границы:** оценка рисков и пробелов, не юридическое заключение. Где нужен юрист — помечено.

## Цели владельца

| Цель | Источник |
|---|---|
| 152-ФЗ/GDPR, согласия, minors, хранение и удаление; без юридических гарантий | `GROUPS.md`, `portraits/LEARNING3_PROD.md` |
| Сначала 18+, возрастные режимы позже; minors — только с consent/guardian | 27.10.2026, `DECISIONS.md:34` |
| Возрастные когорты 1970–2025: подход, язык, темп, consent | 18.11.2026, `DECISIONS.md:41` |
| Zero-knowledge проверки: ученик не должен видеть ответы | 22.11.2026, `DECISIONS.md:42` |
| Реальные данные детей нельзя ломать без бэкапа | `PROJECT_STATE.md:27` |
| 24.11.2026: организации убрать, учитель — `/teach`, ученик — `/learn` | `plans/LEARNING3_PLAN.md:41`; код `organizations-removed.controller.ts:1-12` |

## Что подтверждено на `origin/dev`

| Факт | Доказательство |
|---|---|
| Публичные тексты — рабочие редакции ИП, версия документов `2026-11-25`: `/privacy`, `/consent`, `/offer`, `/refunds` | `apps/web/lib/legal.ts:24-28`; `docs/LEGAL.md:11-22`; `origin/dev:apps/web/app/consent/page.tsx:58-60` |
| Согласие на ПДн отдельно от оферты и маркетинга; галочки на регистрации, оплате счёта, подписке, checkout Creators | `apps/web/components/legal/legal-accept-checkboxes.tsx:10-60`; `apps/web/components/auth/auth-form.tsx:400`; `apps/web/components/delivery/billing-client.tsx:194`; `apps/web/components/personal/personal-subscription.tsx:90` |
| Возрастные режимы на сервере: `ADULT / MINOR_14_17 / MINOR_UNDER_14 / UNKNOWN`, расчёт по младшей возможной границе (2009 → 16 лет) | `apps/api/src/auth/auth.service.ts:90-172` |
| 18+ поверхности закрыты: `ADULT_ONLY` в Personal API и living, `assertAdultUser` на `LEARN/TEACH` | `services/personal-api/app/main.py:81-82`; `apps/api/src/personal/personal-living.service.ts:471-472`; `apps/api/src/auth/auth.service.ts:553` |
| Самостоятельная регистрация <14 закрыта до создания пользователя | `apps/api/src/auth/auth.service.ts:239-247` |
| Родительский consent API: `ConsentRecord` (тип, `policyVersion`, `revokedAt`), только `PARENT`, нужен активный `ParentLink`; версия `parent-v2-2026-11`; отзыв `MESSAGING` закрывает чаты | `apps/api/src/delivery/delivery.service.ts:2999-3058`; `packages/db/prisma/tenant/schema.prisma:346-359`; `apps/api/src/delivery/consent-policy.ts:6` |
| DSAR API: экспорт zip, self-serve erase, обезличивание, audit `account.erased`; Creators и sole-owner блокируются | `apps/api/src/personal/personal.service.ts:290-600` |
| DSAR UI для Personal: `/personal/profile` → export/erase (`DELETE`) | `origin/dev:apps/web/app/personal/profile/page.tsx:11-12,276` |
| Personal RLS: 25 таблиц/25 политик, `ENABLE`+`FORCE`, `app.user_id`; в prod без `DATABASE_URL_PERSONAL_APP` не стартует | `services/personal-api/scripts/setup_rls.py:20-110`; `services/personal-api/app/main.py:26,38-48,97` |
| Аналитика Personal очищается от ответов, промптов, email, телефонов, ключей | `services/personal-api/app/analytics_events.py:1-60`; `services/personal-api/app/analytics_store.py:35-50` |
| Новый кабинет учителя по ученикам скоупится корректно: чужой ученик = 404 | `apps/api/src/creators/students.service.ts:44-52` |
| Легаси-чат организации шифруется AES-256-GCM, ключ обязателен в prod | `apps/api/src/chats/chat-crypto.ts:1-30`; `apps/api/src/chats/messenger.service.ts:156`; `apps/api/src/config/env.ts:24-27,198` |
| Школа: реестр согласий с версией, одноразовая ссылка родителю (7 дней, хеш), экран подписи, экспорт «Мои данные» с audit | `work@b158808:server/consents.mjs:4-110`; `work@b158808:server/index.mjs:1365-1416` |

## Что было неверно (исправлено)

| Было | Факт на `origin/dev` | Доказательство |
|---|---|---|
| «band `2000_2009` включает 17-летних (PG-01)» | Неверно: год 2009 → 16 лет → `MINOR_14_17`; legacy-band тоже minor. PG-01 в `PERSONAL_QA` от 28.10 устарел. | `apps/api/src/auth/auth.service.ts:90-107,130-172`; `docs/PERSONAL_QA.md:629` |
| «Возрастные режимы в коде отсутствуют» | Режимы и серверные блоки есть; нет guardian-flow, чтобы minors *разрешить*, и age-aware урока. | `apps/api/src/auth/auth.service.ts:35-36,239-247`; `services/personal-api/app/main.py:81` |
| «Родительский журнал `/app/consents`» | Страница удалена при переезде на `/learn`/`/teach`; `ConsentsClient` остался без импорта. API `/consents` жив. | `HEAD:apps/web/app/app/consents/page.tsx:5`; `git ls-tree origin/dev apps/web/app` — страницы нет; `apps/web/components/delivery/consents-client.tsx:24` |
| «DSAR через `/app/profile`» | `/app/profile` удалён; DSAR только в `/personal/profile` (18+). У ученика `/learn` своего экспорта/удаления нет. | `origin/dev:apps/web/app/personal/profile/page.tsx:276`; `apps/web/app/learn/(cabinet)` — без profile |
| «Согласия школы не описаны реестром» | Реестр есть и закоммичен: таблица `consents`, версия `2026-09-01`, ссылки, отзыв. | `work@b158808:server/consents.mjs:4-110` |
| «Обязательные галочки при регистрации и checkout» | Только клиент: `legalAccept` не уходит в `/auth/signup`; сервер не пишет версию/время. То же для счёта, подписки и Creators. | `apps/web/components/auth/auth-form.tsx:143-158`; `apps/api/src/auth/auth.controller.ts:19-27`; `apps/web/components/delivery/billing-client.tsx:127-130`; `apps/web/components/personal/personal-subscription.tsx:25-28`; `docs/LEGAL.md:47` |
| «Personal-api: … audit log» | Аудита доступа нет; единственная запись — `account.erased` из Nest. | `apps/api/src/personal/personal.service.ts:586` |
| «Бэкапы 14 дней лежат рядом с БД» | 14 дней — только настройка; расписания нет (0 таймеров, `crontab` пуст), снимок 23.11 на 77 ч при RPO 24 ч. | `docs/BACKUP_RESTORE.md:61-67`; `systemctl list-timers` |
| «Нет обработки голосовых» | Есть Yandex SpeechKit TTS: текст урока уходит в Yandex Cloud; в политике не описан. | `services/personal-api/app/speechkit.py:1-16,30-38` |
| «PII вне tenant отдают staff-роли» | Верно, но точнее: `OWNER/ADMIN/METHODOLOGIST/CURATOR`; `TEACHER` ограничен своими группами. Роут жив на легаси-контуре. | `apps/api/src/delivery/delivery.service.ts:33,563-610` |

## Что не сделано / сломано

- Нет серверного журнала принятия публичных документов: ни регистрация, ни оплата счёта, ни подписка.
- Организации отдают 410 на создание/инвайты/админку, но `DeliveryModule` по-прежнему монтирует `students`, `consents`, `parent`, `billing`; `OrgContextGuard` пускает существующих членов. Продукт закрыт, API и данные — нет.
- Вместе с `/app/consents` удалён единственный экран родителя. Гейты `CONSENT_REQUIRED` остались, а выдать согласие негде; `PARENT` в `cabinetHref` падает в `/learn` без детского контекста.
- Новый ученический контур `/learn` + `chats-v2` не проверяет возраст при входе в поток и не спрашивает согласие родителя; чат доступен любому авторизованному участнику когорты.
- `chat-v2` пишет `ChatMessage.body` открытым текстом, хотя `CHAT_ENCRYPTION_KEY` обязателен и легаси-мессенджер шифрует.
- Erase не удаляет `ChatMessage`/`ChatMember` (chats-v2), `CreatorCohortMember`, сдачи и посещаемость; export их тоже не выгружает. Пользователь видит «аккаунт удалён», а его текст и работы остаются.
- `PersonalChatMessage` (Personal, 18+) — открытый текст; по отчёту 5 из 185 сообщений с `@`/телефоном.
- Плана данных при удалении организаций нет: tenant-БД, согласия, `ParentLink`, академические записи и сертификаты остаются без решения «удалить / отдать школе / перенести».
- Нет DPA/RoPA/DPIA, реестра субпроцессоров и runbook уведомления РКН об утечке; OPS_RUNBOOK закрывает только платёжные инциденты.
- Трансграничная передача раскрыта, но уведомления РКН и перечня стран нет; SpeechKit/Resend/Google/AI не сведены в реестр.
- Нет job'ов retention (AuditLog, Personal-сессии, логи); бэкапы без расписания и ротации.
- Отзыв согласия в L3 = только удаление аккаунта; `/consent` обещает «профиль в кабинете», кнопки нет.
- `ConsentRecord` без unique на активную пару (parent, child, type) — гонка даёт дубли.
- Документы расходятся с кодом: `AGE_MODES.md` (режимы «не сделаны»), `CONSENT.md:14` (`/app/consents`), `DSAR_RETENTION.md:9-11` (`/app/profile`), `design-audit.mjs:9` (удалённые `/app/*`).
- У школы в политике срок ответа «до 30 дней»; для доступа по 152-ФЗ ожидается 10 рабочих дней — вынести юристу.

## Риски

**P0**

1. **Minors в новом продукте без гейта.** `/learn` и `chats-v2` не смотрят `ageMode` и не требуют родительского согласия; 15-летний может зарегистрироваться, вступить в поток по `courseId`/коду и писать в чат. Политика утверждает, что чат для несовершеннолетних «режется». Доказательства: `apps/api/src/creators/creators.controller.ts:76-86,750-753`; `apps/api/src/chat-v2/chat-v2.controller.ts:52-56`; `apps/api/src/chat-v2/chat-v2.service.ts:483-495`; `apps/web/app/privacy/page.tsx:92-93`.
2. **Согласие на ПДн недоказуемо.** Галочки только в браузере; сервер не сохраняет ни версию, ни время, ни субъекта (152-ФЗ ст.9, GDPR Art.7(1)).
3. **Родительское согласие недоступно.** Гейты `CONSENT_REQUIRED` живы, `/app/consents` удалён, `ConsentsClient` без импорта, `PARENT` попадает в `/learn` без детского контекста. Для организации это тупик: чат закрыт, открыть нечем.
4. **PII вне tenant на легаси-API.** `GET /students/:id` отдаёт имя и email любого пользователя по UUID ролям `OWNER/ADMIN/METHODOLOGIST/CURATOR`. Контур закрыт для новых организаций, но роут и tenant-данные живы. `apps/api/src/delivery/delivery.service.ts:563-610`; `apps/api/src/delivery/delivery.controller.ts:287-298`.
5. **Школа: реальные дети без работающего гейта.** Реестр есть, доступ не блокируется; учитель может поставить «согласие получено» за родителя. `work@b158808:server/index.mjs:1320-1324`; `work@b158808:server/admin/students.mjs:860-890`; `work@b158808:server/admin/index.mjs:1175,1193`.

**P1**

- `chat-v2` — plaintext в control DB; `CHAT_ENCRYPTION_KEY` обязателен, но новым чатом не используется.
- DSAR неполный: erase/export не покрывают `chats-v2`, членство в когорте, сдачи, посещаемость; у `/learn` нет своего DSAR-экрана.
- Удаление организаций без плана данных: tenant-БД, `ConsentRecord`, `ParentLink`, сертификаты.
- RLS обходится Nest-ом (owner-роль, без `app.user_id`); аудита доступа к Personal нет.
- Нет DPA/RoPA/DPIA/субпроцессоров и уведомления РКН; SpeechKit не в политике.
- Нет отзыва согласия отдельно от удаления аккаунта.
- Retention-jobs и расписание бэкапов отсутствуют; удалённые данные живут в дампах.
- Два оператора: L3 — ИП Жуман (`docs/LEGAL.md:5-7`), школа — ООО «Программисты Будущего» (`work@b158808:server/legal.mjs:6-13`); DPA между контурами нет.
- Публичные документы обещают механизмы, которых нет (`apps/web/app/consent/page.tsx:36,45`).
- Школьный текст «30 дней» vs 10 рабочих дней по 152-ФЗ.
- `ConsentRecord` без unique; маркетинговое согласие нигде не фиксируется.

**P2**

- Нет content rating/review детских курсов; не проверено, что возраст не утекает в DTO/логи/аналитику.
- Нет cookie-баннера в L3 (сейчас трекеров нет — зафиксировать, чтобы не появились молча).
- `design-audit.mjs` гоняет удалённые маршруты — ложноположительный QA.

## Задачи

| Задача | Приоритет | Владелец | Критерий готовности |
|---|---|---|---|
| Возраст и согласие в `/learn` + `chats-v2`: блок чата/потока для `MINOR_*` и `UNKNOWN` до подтверждения | P0 | privacy_legal + platform_core | тест: 15-летний и `UNKNOWN` получают 403 `CONSENT_REQUIRED`; политика совпадает |
| Серверный acceptance ledger `/offer`, `/consent`, `/privacy` на регистрации и всех оплатах | P0 | privacy_legal + platform_core | запись до выдачи доступа; отчёт «кто какую версию принял» |
| Решить судьбу родительского контура: вернуть экран согласий в `/learn` или снести гейты и API | P0 | privacy_legal + владелец | нет гейта без UI; `PARENT` имеет кабинет или роль удалена |
| `/students/:id`: 403/404 без membership/enrollment/parent-link | P0 | platform_core | тест на 4 staff-роли чужой организации |
| Школа: гейт согласия на входе + запрет «согласия за родителя» без документа | P0 | privacy_legal + school_backend | без активного consent нет доступа; в реестре видно основание |
| DSAR: включить chats-v2, когорты, сдачи, посещаемость в export/erase; DSAR-экран в `/learn` | P1 | privacy_legal + platform_core | erase удаляет или обезличивает; export полный; тест |
| План данных при удалении организаций: что удаляем, что отдаём школе, что переносим | P1 | privacy_legal + владелец | решение с датой; пункт в DECISIONS |
| DPA, RoPA, DPIA, реестр субпроцессоров, runbook утечки (24 ч РКН / 72 ч GDPR) | P1 | privacy_legal + владелец | документы на review юриста |
| Шифрование chat-v2 или явное решение владельца о риске | P1 | platform_core | `ChatCrypto` используется или риск принят письменно |
| Truth-pass документов: `AGE_MODES`, `CONSENT`, `DSAR_RETENTION`, `design-audit` | P1 | privacy_legal + content_editor | каждая строка с ссылкой на код или «не сделано» |

## Открытые вопросы

1. Кто оператор L3 и школы? Нужен ли DPA между ИП и ООО, если школа работает на L3?
2. Родительский контур: возвращаем экран согласий или закрываем minors в `/learn` полностью?
3. Minors: 14–17 допускаем только с guardian-flow или блокируем до 18+?
4. Удаление организаций: что делаем с tenant-БД и согласиями реальных детей?
5. Отзыв согласия: отдельная кнопка или только удаление аккаунта?
6. Трансграничная передача: отказываемся от Resend/Google/AI для школ или идём в уведомление РКН?
7. Кто внешний юрист и когда review `/offer`, `/refunds`, `/consent`, DPA?

## Токены

Изучение (этот проход, по `origin/dev`): input ≈ 180–230k, output ≈ 20–28k.
Реализация P0 (гейт `/learn` + ledger + consent UI + `/students/:id` + школа): 500–700k.
P1 (DSAR-полнота, DPA/RoPA/DPIA — вне токенов; retention/аудит/шифрование): 250–350k.

## Подпись специалиста

Проверил: `privacy_legal`, 26.11.2026, режим «только чтение и план».
Факты с источниками:
1. Возрастные режимы есть, `UNKNOWN` обходит consent — `auth.service.ts:90–172`, `delivery.service.ts:71–89`.
2. Публичные галочки проверяются только клиентом — `auth-form.tsx:145–161`, `auth.controller.ts:19–27`.
3. Школьный реестр согласий есть, но не гейт — `work/server/consents.mjs:4–110`, `work/server/index.mjs:1330–1355`.
4. `/students/:id` отдаёт PII ролям OWNER/ADMIN/METHODOLOGIST/CURATOR — `delivery.service.ts:563–610`.
5. Нет DPA/RoPA/DPIA; SpeechKit не описан в политике — `docs/LEGAL.md`, `services/personal-api/app/speechkit.py`.

Подпись: **privacy_legal**, 26.11.2026.
