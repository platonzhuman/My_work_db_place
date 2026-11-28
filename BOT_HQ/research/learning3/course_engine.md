# course_engine — AI-курсы: intake, blueprint, генерация, гейты, утечка ответов, токены

Дата отчёта: 2026-11-26. Режим: только чтение, без правок кода и данных.
Снимок: `Learning3-v4`, ветка `dev`, HEAD `268925f`, дерево грязное (92 файла) — все выводы ниже
относятся к рабочему дереву, а не к чистому коммиту.

## Что я прочитал

Документы (`~/Documents/Learning3-v4/docs/`):
- `COURSE_ENGINE_V1.md` (2026-10-28) — requirements compiler, blueprint IR, G0–G8, materialization.
- `COURSE_QUALITY_GATES.md` (2026-10-28) — strict rubric 100 баллов, HF-01…HF-14, аудит 20 курсов (0/20).
- `INDIVIDUAL_COURSE_ENGINE.md` (2026-10-28) — intake, генерация, human approval.
- `AI_COURSE_BUILDER.md` — роутер, profiler, builder, validator.
- `COURSE_SPEC_V2.md` — course contract, lesson blueprint, practice runtime, release gates.
- `PERSONAL_COURSE_AUDIT_PLAN.md` (2026-11-18) — zero-knowledge аудит двух курсов (Python 1.5/5, SQL 1.3/5), P0-1…P0-10.
- `AI_TUTOR.md` (2026-10-28) — контракт tutor, что видит модель.
- `TOKEN_ECONOMICS.md` (2026-10-28) — кредиты, CNT, себестоимость, планы, пороги запуска.
- `COURSE_DESIGN_QUESTIONNAIRE.md` (2026-10-28) — design brief, 6 осей.

Код (читал, не менял):
- `services/personal-api/app/main.py` — living: plan/projects/module/complete/choose/finalize.
- `services/personal-api/app/course_spec.py` — CourseSpec: intake, spec, plan, generate, quality.
- `services/personal-api/app/content_quality.py` — deterministic gate для lesson packs.
- `services/personal-api/app/lesson_ai.py` — AI-генерация lesson pack + гейты.
- `services/personal-api/app/ai_orchestrator.py` — провайдер, JSON, ledger, stub.
- `services/personal-api/app/lesson_blueprint.py`, `curriculum.py`, `gold_module.py`, `practice_blocks.py`.
- `apps/api/src/personal/*` — Nest-версия living (в т.ч. `living.quality.ts`) и `personal.module.ts`.
- `apps/api/src/config/env.ts`, `apps/api/src/ai/ai.service.ts` — модель, лимиты, usage.
- `apps/web/components/living/personal-planner-chat.tsx`, `apps/web/components/personal/courses/course-spec-builder.tsx` — точки входа.

Данные (read-only SQL в `learning3_personal`):
- `PersonalLivingProject` / `PersonalLivingModule` — 6 проектов, у всех 1 модуль, все `source=fallback`.
- `PersonalCourseVariation` — 71 `PLANNED`, 3 `READY` (fallback, score 100, 3 шага), остальные `NEEDS_FIX` (AI, score 52–72).
- `PersonalQualityReport`, `PersonalGenerationRun`, `PersonalAIInteraction` — история прогонов, токены, стоимость.

Сессии OpenCode (63 в `%Learning3-v4%`, читал пользовательские сообщения выборочно):
`ses_e15ba6829…` (Python audit), `ses_e15ba6828…` (SQL audit), `ses_dfd1eaa59…` (learning engine quality),
`ses_dfd003aba…` (Wave 8 learning quality), `ses_dfd003ab9…` (AI flow), `ses_df30692a0…` (plan-build bug),
`ses_df1d65adf…` (theory, answer leakage), `ses_e175af5f0…` (цели владельца).

Свой прогон: `~/.orca/bots/course-engine/artifacts/2026-11-26-sql-run/` (план, проект, сырые модули, промпты, ledger).

## Цели владельца, которые нашёл

Дословно, с датой и источником:

1. 2026-11-18, owner, `ses_e175af5f0ffebRONNbhHnB4lZN`:
   «прежде чем составить курс, нужно улучшить страницу, чтобы ИИ спрашивала тебя конкретно,
   что ты знаешь, чего хочешь, что умеешь, потому что курс должен изначально составляться
   грамотно».
2. 2026-11-18, там же:
   «сами текста обучения, само обучение говно полное… нужно продумать только что нам стоит
   закачивать, а что луЧше продумать, чтобы качество было везде, не только там в
   программировании, а в любом направлении».
3. 2026-11-18, там же:
   «вот нам надо как на локалке, только под любое направление, поднаправление, модуль и под
   любой запрос, а еще нам нужно давать при создании курса ИИ отдельную задачу чтобы ИИ
   пыталась как можно больше вдуматься и понять, какой уровень знаний у человека».
4. 2026-11-22, `ses_e175af5f0…`:
   «как нам лучше обучение продумать? чтобы не ИИ говно а реально что то???»
5. 2026-11-22, там же:
   «я хочу, чтобы человек мог просматривать все, что ИИ запоминает о нем на сайте, все ошибки
   его, все запросы, и так далее и мог это контроллировать».
6. `COURSE_ENGINE_V1.md`, 2026-10-28: «AI никогда не публикует сам», «Answer keys никогда
   не уходят в learner payload», «Ни один AI-блок не попадает в `Course` до явного Apply».
7. `TOKEN_ECONOMICS.md`, 2026-10-28: «Do not enable paid AI before steps 1–5 and a shadow
   billing cycle against real provider invoices».

## Что сделано

1. **Два работающих Personal-движка, не один.**
   - CourseSpec (`/api/personal/courses/specs/*`): registry → intake-карточка → spec → plan →
     generate. Есть детерминированные гейты (`content_quality.audit_pack`,
     `lesson_blueprint.audit_steps`, `stage_coverage`) + AI-критик + repair-попытка (2).
     Fallback — `curriculum.lesson_pack` (детерминированный), помечается `source=fallback`.
     Пишутся `PersonalCourseSpec`, `PersonalCourseVariation`, `PersonalQualityReport`,
     `PersonalGenerationRun` (токены и `costUsd`).
   - Living (`/api/personal/living/*`): planner chat → AI-план → проект → модули. Гейтов
     содержания нет; проверяется только наличие `title/diagnostic/guided`.
2. **Утечка ответов закрыта в обоих публичных путях.**
   - `lesson_session._public_step` вырезает `key`/`practice.key`.
   - Nest `safeModule` вырезает `correct/explain/misconception` и `sandbox.expected`.
   - `final-test` отдаёт вопросы без `correct`, проверка на сервере.
   - Проверка по коду и по payload своего прогона: ответов в клиентском JSON нет.
3. **Гейты lesson pack реально строгие.** `content_quality.py`: hands-on практика, дубли
   блоков/промптов/сценариев, «вода» (список фраз), утечка ответа в теорию до попытки,
   SQL: starter/schema/expectedRows/язык/«starter уже ответ», запрет JOIN/HAVING/EXPLAIN
   в первом SELECT. Есть тесты (`tests/test_content_quality.py` и др.).
4. **Ledger токенов.** `PersonalAIInteraction` пишет stage/provider/model/status/токены/
   latency/attempts/promptHash; `PersonalGenerationRun` — `costUsd`.
5. **Свой реальный прогон (living).** Проект `faa96cf1…`: AI-план 6 модулей, 3 урока,
   2 приняты AI-оценкой, 22 380 токенов, 8 вызовов, все `OK`, fallback ни разу.
   Провайдер `opencode.ai`, модель `gpt-6.2-sol`.
6. **Ответы на zero-knowledge аудит внедрены частично** (`PERSONAL_COURSE_AUDIT_PLAN.md`, Stage 1):
   structured practice больше не уходит в tutor harness, SQL-диалект определяется по goal,
   Python-песочница убрана из SQL-курса, step-scoped canvas.

## Что не сделано / сломано

1. **Документы описывают код, которого нет.** `COURSE_QUALITY_GATES.md` ссылается на
   `apps/api/src/intakes/intakes.service.ts`, `qualityReport()`, `materialize()`. В текущем
   `dev` каталога `apps/api/src/intakes` нет; `qualityReport` не находится. Org-движок
   «AI-курс для организации» из `COURSE_ENGINE_V1` в этой ветке отсутствует.
2. **Nest-живой путь — мёртвый код.** `PersonalLivingController` и `living.quality.ts`
   не зарегистрированы в `personal.module.ts` (controllers только `PersonalController`).
   Значит, гейты `planIssues/moduleIssues` в проде не выполняются нигде.
3. **У living-модуля нет содержательного гейта.** `build_module` проверяет только
   `title/diagnostic/guided`; `content_quality.py` к living-модулю не применяется.
   Поэтому возможен SQL-курс с Python-заготовкой и диагностикой из метавопросов.
4. **Тихий fallback = HF-13 «AI failure masked».** `except Exception` в `build_module`
   возвращает шаблон (`source=fallback`) и курс выглядит рабочим. Все 6 living-проектов
   в БД — по 1 модулю; у проверенного проекта план `source=rules`, модуль `source=fallback`
   (Python-заготовка, метавопросы). Остальные созданы тем же путём и имеют ту же форму.
5. **AI ни разу не прошёл гейты CourseSpec в этой БД.** `PersonalCourseVariation`:
   3 `READY` — все `fallback`, score 100, по 3 шага (15m); все `ai`-варианты —
   `NEEDS_FIX` со score 52–72 и содержательными issues. 71 вариант — `PLANNED`
   (план есть, генерации не было).
6. **Оценщик не привязан к acceptance.** На моём прогоне модуль 0 сначала отклонён
   за отсутствие `AS order_id`, которого нет в acceptance; затем — за «не показан
   локальный прогон», тоже не описанный в критериях. Оценка зависит от формулировки
   модели, а не от контракта модуля.
7. **Intake — не опросник.** В living запрос = `problem + duration + artifactType + context`;
   уровня, предпосылок, формата, ограничений и диагностики до плана нет. Цель владельца
   «спросить, что знаешь/умеешь» в этом пути не выполнена. CourseSpec использует карточки
   registry, а не адаптивные вопросы.
8. **Ключи ответов уходят в AI-промпт.** `choose_next` передаёт в `build_module` прошлые
   модули целиком (`content` с `correct/explain/misconception`). Ученику не утекает,
   но провайдеру отправляются лишние answer keys — нарушение data minimization.
9. **Токен-экономика не реализована.** Нет `AiWallet/AiCreditLot/AiLedgerEntry/AiReservation`
   (шаги 3–5 `TOKEN_ECONOMICS`). Есть только дневные лимиты запросов/токенов и ledger
   `PersonalAIInteraction`; списаний, резервов и 402 нет. `costUsd` в старых прогонах = 0,
   потому что fallback не вызывает AI.
10. **Цена в коде расходится с документом.** `course_spec._cost_usd` по умолчанию
    $2 input / $10 output за 1M, а `TOKEN_ECONOMICS` считает по $0.10/$0.50 (Claude Haiku 5.5).
    `AI_INPUT_PRICE_PER_1M_USD`/`AI_OUTPUT_PRICE_PER_1M_USD` в `.env` не заданы — считается
    по дефолту, то есть в 5–20 раз дороже документа. Маржа из документа не подтверждена.
11. **Диагностика слабая там, где гейта нет.** В AI-модуле 0 — вопросы с 2 вариантами
    («Да/Нет»), 50% угадывания; в fallback — 5 вопросов, все `correct=0`. Проверки
    числа вариантов и распределения `correct` в living нет.
12. **71 `PLANNED` вариант не имеет resume/cleanup.** Статус-машина не доводит их
    до генерации и не чистит; пользователь видит «план есть», курса нет.

**Ответ на вопрос лида.**

**Может ли движок сегодня выдать курс, проходящий гейты по существу?**
Нет. CourseSpec-гейты существуют и работают, но в этой БД **ни один AI-вариант их не прошёл**
(все `NEEDS_FIX`, 52–72); проходят только 3 детерминированных fallback-пака по 3 шага.
Living-путь не имеет содержательных гейтов вообще, поэтому «прошёл» там ничего не значит.

**Сколько токенов стоит один курс?**
Измерено на реальном прогоне: 3 модуля из 6 — 22 380 токенов, 78,9 credits по формуле
CNT (`input + 5×output`), 8 вызовов, $0,158 по дефолтным ценам кода ($2/$10 за 1M).
Экстраполяция на 6 модулей: ~45 000 токенов, ~130–160 credits, ~$0,30 (~30 ₽) по коду;
по ценам документа ($0.10/$0.50) — ~2–4 ₽ с накладными. Это в 30–60 раз меньше
«2M-token course» из `TOKEN_ECONOMICS` (4 400 credits, 123 ₽), то есть документ считает
курс сильно тяжелее фактического — либо фактический курс сильно беднее заявленного.

## Уязвимости и риски

1. **Ложная уверенность в гейтах.** Документ обещает G0–G8 и HF-01…HF-14, в коде текущей
   ветки их нет. Релизное решение по документу будет ошибочным.
2. **Маскировка сбоя AI.** Fallback выдаётся за собранный курс; ученик получает шаблон,
   владелец — «курс готов». Это прямое нарушение HF-13 и главный источник «воды».
3. **Оценщик без контракта.** Один и тот же артефакт может быть принят или отклонён
   по критериям, которых нет в уроке; нет deterministic-проверки, нет привязки к acceptance.
4. **Answer keys в промптах.** Провайдер получает `correct/explain/misconception` прошлых
   модулей; при утечке логов/промптов это раскрытие ключей. Плюс риск prompt injection
   через `workspace` и контент модулей (помечены «данные», но технически не изолированы).
5. **Нет кредитного контура.** Дневные лимиты не равны бюджету: нет резерва, нет запрета
   отрицательного баланса, нет биллинга по факту. Массовая генерация упирается только
   в лимит запросов.
6. **Две несовместимые модели качества.** CourseSpec блокирует плохое, living — нет.
   Один и тот же продукт может отдать курс через «дырявый» путь.
7. **Слабые диагностики + финальный тест.** Финальный тест собирается из диагностик
   завершённых модулей; при 2 вариантах и пороге 80% (4/5) вероятность пройти угадыванием
   ≈ 19% на тест, а не «экзамен».
8. **Персональные данные в ledger.** `PersonalAIInteraction` хранит hash, не текст — хорошо;
   но при добавлении prompt-хранения (задача ниже) нужна редакция PII, иначе появится
   новый риск.

## Задачи

P0 — до любого «курс готов»:
1. Определить один канонический Personal-движок. Либо зарегистрировать Nest living и убрать
   дубль, либо удалить Nest-копию и оставить Python. Сейчас это два разных продукта.
2. Перенести гейты в живой Python-путь living: запрет шаблона (`source=fallback` не может
   быть `ACTIVE`), subject/language match (SQL ≠ Python), число вариантов ≥3,
   распределение `correct` (≥2 индекса, ни один >60%), запрет метавопросов.
3. Снять маскировку AI-сбоя: `MODULE_GENERATION_FAILED` вместо шаблона или явный
   `status=DRAFT/fallback` с текстом «AI недоступен»; лог класса ошибки; HF-13 как тест.
4. Привязать оценщика к `independent.acceptance`: передавать только критерии урока,
   требовать evidence по каждому, добавить deterministic pre-check; при сомнении — fail.
5. Убрать answer keys из промптов `choose_next`: передавать заголовок/outcome/фрагмент
   без `correct/explain/misconception`.

P1:
6. Вернуть intake-опросник до плана: уровень, предпосылки, время, формат, что уже умеет;
   сохранять в профиль и использовать в prompt (цель владельца от 2026-11-18).
7. Ввести кредитный контур по `TOKEN_ECONOMICS` (кошелёк, лоты, резерв/списание/возврат,
   идемпотентность, 402) или явно запретить платный AI до его появления.
8. Зафиксировать цену провайдера в env и считать `costUsd` по факту; привести
   `TOKEN_ECONOMICS` к реальной модели (сейчас расхождение 5–20×).
9. Довести 71 `PLANNED` вариант: resume, TTL, cleanup, честный статус в UI.
10. Сохранять prompt (с редакцией PII) или хотя бы `promptHash + model + price` на вызов;
    без этого нельзя ни аудитить, ни считать стоимость.

P2:
11. Провести truth-pass документов: пометить `COURSE_ENGINE_V1`/`COURSE_QUALITY_GATES` как
    «org-движок отсутствует в dev»; убрать ссылки на несуществующие файлы.
12. Добавить regression-фикстуру из прогона `faa96cf1` и тесты: шаблон не проходит,
    SQL/Python mismatch ловится, correct-распределение ловится, ключи не в payload/промпте.

## Открытые вопросы

1. Какой движок канонический для Personal: CourseSpec (с гейтами) или Living (planner chat)?
   От ответа зависит, что чинить, а что удалять.
2. Org-движок AI-курсов (`intakes`, blueprint, materialization) выброшен из `dev` или живёт
   в другой ветке/репозитории? Документы говорят «сделано», код — «нет».
3. Какая реальная цена `gpt-6.2-sol` и какой FX считать? Без этого токен-экономика —
   оценка, а не расчёт.
4. Fallback разрешён как черновик или это всегда ошибка? Сейчас он выглядит как готовый курс.
5. Нужен ли отдельный «второй проход критика» на living, или living должен переиспользовать
   lesson-pack гейты CourseSpec?
6. Кто владелец политики хранения промптов и PII в ledger?
7. Финальный тест из диагностик — это временно или целевой экзамен? При 2 вариантах
   он не доказывает навык.
