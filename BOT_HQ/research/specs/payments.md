# payments — деньги, YooKassa, счета, возвраты, маржа

**Статус:** проверено специалистом `payments`, 26.11.2026. Режим — только чтение, код не менялся.
**Проверено по коду:** `~/Documents/Learning3-v4`, **`origin/dev` tip `e0fa452` (26.11)**. Локальный `dev` — `268925f`, отстаёт от remote на **227 коммитов**, 93 грязных файла; `services/personal-api/app/course_spec.py` и миграция `0015_course_spec.sql` — **untracked**, `.env.example` — **локальная незакоммиченная правка**. Это проверка ветки, а не рабочего дерева; приёмка к коммиту не привязана (совпадает с P0 devops).
**Источники:** `DECISIONS.md`, `portraits/LEARNING3_PROD.md`, `plans/LEARNING3_PLAN.md`, `docs/{LEGAL,OPS_RUNBOOK,PRODUCTION_READINESS,PILOT_CORE_STATUS,TEACHER_PAYOUTS,TOKEN_ECONOMICS}.md`, код `origin/dev: apps/api/src/{payments,creators,delivery,config,ai}`, `scripts/creators-*`; локальные untracked-файлы — только как отдельная пометка.

## Итог одной фразой

Платёжный код сильнее, чем написано в черновике (адаптер, вебхуки, возвраты Creators, reconcile, stub-тесты), но **живой путь не проверен, школьный контур не сверяется, а стоимость AI в ветке не считается**. Включать живые деньги нельзя.

## Проверка фактов

| Утверждение черновика | Вердикт | Доказательство |
|---|---|---|
| YooKassa: redirect-платёж, статус, webhook, повторный `GET /payments/{id}`, сверка суммы/валюты, audit | **подтверждено** | `payments/yookassa.client.ts:43–126`; `creators.service.ts:2898–2925`; `delivery.service.ts:2334–2361` |
| Idempotence-Key на платежах | **частично** | Creators — стабильные ключи `creator-order-${order.id}` / `creator-refund-${order.id}` (`creators.service.ts:2904, 3519`). Школьный `createPayment` ключ не передаёт → дефолт `randomUUID()` (`yookassa.client.ts:83`, `delivery.service.ts:2334`) |
| Refund: полный возврат, `CreatorRefund` unique по `orderId`, отзыв доступа | **подтверждено, но только Creators** | `packages/db/prisma/control/schema.prisma:862–864`; `creators.service.ts:3382–3545`; `OPS_RUNBOOK.md:161` |
| Возврат школы | **неверно истолковано в черновике** | Школьный возврат — ручная смена статуса `Invoice=REFUNDED` + credit note + `Enrollment=REVOKED`, **провайдерный refund не вызывается** (`delivery.service.ts:3419–3445`) |
| «Школьный контур не имеет онлайн-платежей» | **неверно** | Онлайн-оплата счёта есть: `POST /invoices/:id/payment` → YooKassa `shop:"school"` (`delivery.controller.ts:629`, `delivery.service.ts:2298–2361`), реквизиты `YOO_KASSA_*` |
| Fail-closed: `503 PAYMENT_PROVIDER_NOT_CONFIGURED`; `YOOKASSA`-заказ без `providerPaymentId` вернуть нельзя | **подтверждено** | `yookassa.client.ts:70,99,112`; `creators.service.ts:2886, 3507–3510` |
| Reconciliation: read-only сверка control DB с YooKassa, пагинация, период | **подтверждено, но только Creators** | `scripts/creators-reconcile.mjs:67` — выборка `creatorOrder`; школьные `Invoice` в tenant-БД не покрыты |
| Тесты на stub-провайдере: `payments-client`, `creators-payments`, `creators-reconcile` | **подтверждено** | `package.json:79,83,84`; `scripts/payments-client.test.mjs`, `creators-*.test.mjs` |
| `AiWallet`, `AiCreditLot`, `AiLedgerEntry`, `AiReservation` отсутствуют | **подтверждено** | grep по `origin/dev` (`*.ts/*.py/*.prisma`) — 0 совпадений; в control-схеме нет `Subscription`/`Ai*`, только `Organization.plan String @default("TRIAL")` (`schema.prisma:167`) |
| Цена в коде расходится с `TOKEN_ECONOMICS` «в 5–20×» | **уточнено: 20×, но это не состояние ветки** | В `origin/dev` учёта стоимости нет вовсе: только токены в Redis с TTL 48 ч и `ai.usage` в AuditLog (`apps/api/src/ai/ai.service.ts:110–150`). Файл с `costUsd` и ценами — **untracked** `services/personal-api/app/course_spec.py:273–276, 740–751`; строки `$2/$10` — локальная правка `.env.example:90–91`, в `origin/dev` их нет. Если этот слой попадёт в ветку: $2/$10 против $0.10/$0.50 в `TOKEN_ECONOMICS.md §1` — ровно 20×. Плюс расхождение модели: `.env.example:79` — `gpt-6-luna`, комментарий цены — «GPT-6.2 Sol» |
| Маржа 200–300% не подтверждена реальным прогоном | **подтверждено и усилено** | В ветке нет ledger и `costUsd`; `TOKEN_ECONOMICS.md §3` считает на $0.10/$0.50. Для локального варианта $2/$10 2M-курс: ~$8.8 (≈880 ₽) сырых затрат × 2.79 множителей ≈ **2 460 ₽** против **484 ₽** выручки при 110 ₽/1000 кредитов — экономика отрицательная |
| Подписочная модель не выбрана | **подтверждено** | Нет ни `Subscription`, ни recurring-платежей; есть только строковый `plan` у организации и разовые счета |
| Выплаты учителям заблокированы юридически (by design) | **подтверждено** | `TEACHER_PAYOUTS.md:3,12`; `TEACHER_PAYOUTS_ENABLED=false`, в prod без `TEACHER_PAYOUTS_LEGAL_SIGNOFF` API не стартует (`TEACHER_PAYOUTS.md:63`) |
| `PILOT_CORE_STATUS.md:49` «YooKassa test adapter/webhook и payment state machine не сделаны» | **устарело/противоречит** | Док от 28.10; `PRODUCTION_READINESS.md` (03.11, волна 4 закрыта 15.11) и код говорят обратное. Верить коду и readiness, не этой строке |
| Creators checkout: серверная запись согласий | **отсутствует** | `LEGAL.md:47` — галочки только на клиенте, server-side acceptance ledger не пишется; в `creators.service.ts` нет проверки consent |

## P0 — блокирует деньги

1. **Маржа не измеряется, цена модели не подтверждена.** В ветке нет ни ledger/кошелька, ни `costUsd` — только токены в Redis с TTL 48 ч и `ai.usage` в AuditLog (`ai.service.ts:110–150`). Восстановить себестоимость можно лишь по логам и только при известной цене. `TOKEN_ECONOMICS` строит 200–300% на $0.10/$0.50; локальный untracked-слой — на $2/$10 (20×), и тогда 2M-курс стоит ~2 460 ₽ против 484 ₽ выручки. Обещать маржу и включать платный AI нельзя.
2. **Живой путь не проверен ни разу.** Платёж → webhook → доступ → возврат → отзыв доступа существует только на stub. Нет ни одного реального id платежа; юридический review оферты/возвратов не пройден (`PRODUCTION_READINESS.md:63`, `LEGAL.md:44`).
3. **Двойная оплата школьного счёта.** Нет стабильного `Idempotence-Key` при создании школьного платежа: сетевой ретрай или гонка двух запросов создаёт второй платёж, в `Invoice.providerPaymentId` остаётся последний, а успешный первый вебхук отбрасывается как `PAYMENT_ID_MISMATCH` (`yookassa.client.ts:83`; `delivery.service.ts:2334, 2435–2436`). Деньги списаны, доступ не выдан.
4. **Юридический гейт Creators открыт.** Server-side consent ledger не пишется (`LEGAL.md:47`). Живые ключи включать нельзя, даже если юрист одобрит тексты.
5. **Фейковый успех.** Fail-closed подтверждён: `schoolPaymentsSimulate` принудительно выключен в production (`config/env.ts:97–100`), `CREATORS_YOO_KASSA_SIMULATE` запрещён env-check. Это нельзя ослаблять; любой SIMULATED-платёж обязан быть видим как тест.
6. **Приёмка не привязана к коммиту.** Локальный `dev` (`268925f`) отстаёт от `origin/dev` (`e0fa452`) на 227 коммитов; в дереве 93 грязных файла, включая untracked `course_spec.py` и правку `.env.example`. Любой прогон «зелёный» подтверждает неизвестный код; платёжный контур подписывать не на чем.

## P1 — мешает пилоту

1. **Школьные счета не сверяются.** Reconcile покрывает только `CreatorOrder` в control DB; `Invoice` живут в tenant-БД по организациям — расхождения по ним никто не ищет.
2. **Стоимость неудачных прогонов не видна.** В ветке `costUsd` нет вообще; в локальном untracked `course_spec.py` FAILED-ветка пишет токены без стоимости (`730` против `740–751`), поэтому неудачи и ретраи занижают факт.
3. **Школьный вебхук слабее Creators.** Нет IP-allowlist и проверки hash; обрабатывается только `payment.succeeded`, события `payment.canceled`/refund не приходят (`delivery.service.ts:2381–2395`). Компенсируется перепроверкой платежа у провайдера, но не заменяет её.
4. **Гонка заказов Creators.** Два параллельных `purchase` могут создать два `PENDING`-заказа: уникального индекса на `(buyerUserId, cohortId, PENDING)` нет (`schema.prisma:814–836`).
5. **Нет ежедневной сверки.** Скрипт есть, расписания/таймера нет (`OPS_RUNBOOK.md:168` — только инструкция «запускать ежедневно»).
6. **Частичный возврат и chargeback не автоматизированы** — ручной разбор; второй refund только аудитируется (`OPS_RUNBOOK.md:161`).

## P2 — гигиена

- Ручная отметка оплаты не формирует чек, а в UI нет явного предупреждения, что чек выдаёт школа (`TEACHER_PAYOUTS.md:32`; `components/delivery/billing-client.tsx:232`).
- Нет отдельного экрана/отчёта «к выплате учителю» с банковской сверкой первых периодов.
- Retention `CreatorPaymentEvent` 180 дней реализован, но не поставлен на расписание (`OPS_RUNBOOK.md:170–175`).

## Задачи

| Задача | Приоритет | Владелец | Критерий готовности |
|---|---|---|---|
| Ledger: `AiAccount/Wallet/CreditLot/LedgerEntry/Reservation`, reserve/commit/release + `costUsd` на каждый ран, включая FAILED | P0 | payments + platform_core | маржа считается по факту; месячная сверка с счётом провайдера < 2% |
| Зафиксировать реальную цену модели и валютный курс | P0 | payments + владелец | один источник правды в env/доке; неизвестные цены не попадают в прод |
| Привязать приёмку к коммиту `origin/dev` | P0 | payments + devops | прогон на чистом чекауте `e0fa452`; untracked-эксперименты вне приёмки |
| Sandbox-E2E: платёж → webhook → доступ → возврат → отзыв | P0 | payments + platform_core | отчёт с id платежей и статусами, без живых денег |
| Школьный `Idempotence-Key` + защита от дублей | P0 | payments | повторный запрос возвращает тот же платёж; тест на гонку |
| Server-side consent ledger для checkout Creators | P0 | payments + privacy_legal | запись user/версия/время; без неё live-ключи запрещены |
| Reconcile школьных `Invoice` по tenant-БД | P1 | payments + devops | ежедневный отчёт по всем организациям |
| IP-allowlist и обработка `payment.canceled` на школьном вебхуке | P1 | payments | паритет с Creators |
| Выбрать модель подписки (ручные счета vs recurring) | P1 | payments + владелец | решение с ценой и рисками |
| Юридика: оферта, возвраты, чеки, vat_code, receipt | P1 | payments + privacy_legal | чек-лист юриста; live-ключи только после |
| Расписание reconcile + алерт на расхождение | P1 | payments + devops | таймер, отчёт, алерт |

## Открытые вопросы

1. Какая цена модели и курс настоящие: локальные $2/$10 (untracked) или $0.10/$0.50 из `TOKEN_ECONOMICS`? От ответа зависит, есть ли вообще маржа.
2. Включаем ли школьные онлайн-платежи в пилот или только Creators/ручные счета?
3. Кто и когда даёт внешнее юридическое заключение по оферте, возвратам и 54-ФЗ?
4. Подписка: ручные счета на пилоте или сразу recurring?
5. Целевая маржа по факту с учётом всех AI-вызовов — 200% или другая?

## Токены

Изучение: input ≈ 100–150k, output ≈ 12–20k; этот проход — ещё ≈ 120–180k input.
Реализация: ledger + sandbox E2E + idempotency — 400–600k; юридическое/чеки — вне токенов; пилот — 150–250k.

## Подпись специалиста

Проверил: `payments`, 26.11.2026, режим «только чтение и план».
Факты с источниками:
1. YooKassa adapter/webhook/refund/reconcile есть — `apps/api/src/payments/yookassa.client.ts:43–126`, `creators.service.ts:1918–2440`.
2. Школьный платёж без стабильного `Idempotence-Key` — `yookassa.client.ts:83`, `delivery.service.ts:2334`.
3. Цена `$2/$10` против `$0.10/$0.50` — `.env.example:90–91`, `TOKEN_ECONOMICS.md §1`.
4. `AiWallet/AiLedgerEntry` отсутствуют — grep 0 по `*.ts/*.py/*.prisma`.
5. Школьный refund — ручная смена статуса, провайдерный refund не вызывается — `delivery.service.ts:3419–3445`.

Подпись: **payments**, 26.11.2026.
