# researcher — конкуренты, практики, лицензии, технологии

**Статус:** проверено специалистом `researcher` 26.11.2026. Режим владельца — только чтение и план; ничего не запускалось, не деплоилось и не менялось, кроме этого файла.
**База проверки:** L3 — `origin/dev` `e0fa452` (локальный `dev` `268925f`, −227 коммитов, 93 грязных файла); школа — `work` `b158808` (прод `itbeta.ru`); деки — `presentation` (0 коммитов). История: `~/.local/share/opencode/opencode.db` — 690 сессий, из них 504 по L3/школе/презентациям, прочитаны пользовательские сообщения (64 совпадения по ключевым словам), без tool-логов.
**Источники:** `OWNER_PORTRAIT.md`, `PROJECT_STATE.md`, `DECISIONS.md`, `GROUPS.md:76`, `MODEL_POLICY.md`, `Learning3-v4/docs/{V4_BLUEPRINT,V4_DECISIONS,CONTENT_SYSTEM_V2,DESIGN_SYSTEM,PRODUCTION_QUESTIONNAIRE,TEACHER_PAYOUTS,CONTENT_SOURCES,TOKEN_ECONOMICS,DUOLINGO_PERSONAL_PATH_SPEC,LEARNING_TRANSFER_ANALYSIS}.md`, `docs/adr/0001–0024`, `docs/archive/subagents/{01-market-strategy,10-qa-content-quality}.md`, код L3 (`origin/dev`), `work/{mascot/shepherd/README.md,reports/shepherd/PROD.md}`, сессии 20.10, 22–23.10, 17.11.2026.

## Цели владельца

| Цель | Дата / источник |
|---|---|
| Конкуренты, практики, лицензии и технологии; краткий разбор с источниками и рисками | `GROUPS.md:76` |
| «Не как обычно»: не копировать шаблон, но брать лучшие практики | `OWNER_PORTRAIT.md:20` |
| Брать готовые библиотеки/решения, но с лицензией и качеством | `OWNER_PORTRAIT.md:13,163` |
| Экономика: токены, стоимость AI, маржа — часть продукта | `OWNER_PORTRAIT.md:167`; `DECISIONS.md` (29.10) |
| Local-first: «без CDN, без Google Fonts, секреты в `.env`» | `OWNER_PORTRAIT.md:222` |
| Zero-knowledge: ученик не видит ответов | `DECISIONS.md` (22.11) |
| Своя песочница и свой Docker на сервере, не клон | `DECISIONS.md` (27.10); `V4_DECISIONS.md:238–256` |
| Без доказательства — не «готово» | `DECISIONS.md` (26.11) |

## Что подтвердилось (с доказательствами)

| Факт | Доказательство |
|---|---|
| Технические принципы L3 реальны и записаны: модульный монолит, control/tenant/personal, AI-провайдер-агностик, fail-closed, human review | `docs/adr/0001,0004,0007,0012,0019,0020,0021` (25 ADR всего) |
| Песочница своя: изолированный `services/code-runner`, `--network none --read-only --cap-drop ALL`, 128 MB / 0.5 CPU / 10 с, 6 языков; Piston — опциональный бэкенд, не замена | `services/code-runner/README.md:1–12`; `app/piston.py`; `ADR-0019` |
| В L3 есть реестр источников на уровне данных: `licenseCode`, `licenseUrl`, `attributionText`, `allowedUse`, `checksumSha256`, `provenance` | `packages/db/prisma/tenant/schema.prisma:787–812`; миграция `0007_source_materials.sql` |
| Есть гейт `LICENSE_NOT_APPROVED` и проверка `COURSE_USE_NOT_ALLOWED` в приложении источников | `apps/api/src/materials/course-source.appendix.ts:37–40` |
| Демо-контент L3 собран из собственных материалов владельца, границы переноса описаны | `docs/CONTENT_SOURCES.md` |
| Конкурентная матрица **частично** есть: 17 игроков в 5 категориях (tutoring CRM, white-label LMS, AI homework, marketplaces), с ценой, угрозой и «где сильнее» | `docs/archive/subagents/01-market-strategy.md:167–241` (26.10.2026); ценовые якоря — `V4_DECISIONS.md:264–289` |
| Практики Duolingo разобраны как паттерн (один путь, энергия вместо сердец, сундуки, «No Duo IP») | `docs/DUOLINGO_PERSONAL_PATH_SPEC.md:1–20` |
| Методика Learning перенесена осознанно: подтема = навык + артефакт + 3–5 дней, «не ИИ-чат „объясни всё“» | `docs/LEARNING_TRANSFER_ANALYSIS.md:1–30` |
| Маскот школы — **Strayberry Cat, CC BY-NC 4.0**; смонтирован в кабинете, ассет отдаётся с прода | `mascot/shepherd/README.md:5`; `server/portal/cabinet.mjs:310–316`; `GET /assets/mascot/shepherd/strayberry.glb` → 200, 570 584 B |
| Прод жив: `itbeta.ru/healthz` → 200 (0,31 с), ассет и текстура → 200 (570 584 / 118 994 B) | проверка 26.11.2026 |
| В React-preview L3 действительно внешний runtime: `unpkg.com/react@18` без пина версии и SRI, CSP разрешает `https://unpkg.com` | `apps/web/components/personal/sandbox-card.tsx:326,338` (есть на `origin/dev`); уже зафиксировано в `docs/AUDIT_2026-11-23_PRODUCTION_GAPS.md:106,184` |
| Шрифты L3 грузятся с `fonts.googleapis.com` (Manrope, Unbounded, Russo One, JetBrains Mono) | `apps/web/app/layout.tsx:31–34` (есть на `origin/dev`) |
| Прямые зависимости чистые по лицензиям: 67 пакетов — 48 MIT, 6 Apache-2.0, 1 BSD-2, 1 ISC, 1 MPL-2.0, 0 GPL/AGPL/SSPL | `package.json` + `apps/*/package.json` + `packages/*/package.json` (`origin/dev`), сверка по `node_modules/*/package.json` |
| Деки школы локальны: 0 файлов с `cdn`/`unpkg`/`fonts.googleapis` в 1 077 деках; reveal.js — MIT, лежит в `node_modules` | `grep -rl` по `presentation/decks` = 0; `reveal.js/package.json` |
| Модель продукта реально задаётся env и расходится по файлам: `OPENCODE_MODEL=gpt-6-luna` в корне и `deploy/.env.production.example`, `claude-haiku-5-5` в `services/personal-api/.env.example` | `.env.example:75–96`; `deploy/.env.production.example:47`; `services/personal-api/.env.example:5` |
| Цена в экономике зашита под Claude Haiku 5.5 ($0.10/$0.50 за 1M), маржа 242,5% посчитана от неё | `docs/TOKEN_ECONOMICS.md:12,26–31` |
| Решение «модель меняем на ChatGPT 6» принято владельцем в сессии, без сравнения и без записи в ADR | сессия `ses_e175af5f0…` («Разбор вчерашней работы…», 17.11.2026) |
| Песочные CC0-киты (Quaternius/Kenney) находили и проверяли лицензии — артефакты удалены вместе с фермой | сессия `ses_ea5f265e4…` («Find ready-made farm scene/assets», 20.10.2026) |

## Что было неверно (исправлено)

| Было в черновике | Факт | Доказательство |
|---|---|---|
| «Нет конкурентной матрицы» | Матрица есть, но частичная и **архивная**: 17 игроков, 5 категорий, у половины цен стоит «оценка», нет URL и даты проверки; нет Stepik/Skillbox/Coursera/Codecademy, Duolingo разобран как паттерн, а не как конкурент | `docs/archive/subagents/01-market-strategy.md:167–241`; `V4_DECISIONS.md:264–270` |
| «Нет реестра лицензий: маскот, шрифты, CDN, OER не сведены» | Реестр **на материалы** есть (таблица `SourceMaterial` + приложение источников). Не сведены только ассеты: маскоты, шрифты, CDN, картинки дек, OER вне L3 | `schema.prisma:787–812`; `course-source.appendix.ts:37–40` |
| «MODEL_POLICY фиксирует единый класс моделей и стоимость» | `MODEL_POLICY.md` — про ботов штаба (`deepseek-v4.1-flash`), а не про продукт: там нет ни модели L3, ни цены, ни сравнения провайдеров | `MODEL_POLICY.md:10–23,99` |
| «Нет build-vs-buy: песочница, AI-движок, мобилка» | Решения есть: своя песочница vs Piston (`ADR-0019`), внешнее видео vs WebRTC (`ADR-0018`), AI-агностик (`ADR-0020`), DB-per-tenant vs shared (`ADR-0007`). Нет цены/бенчмарков и нет решения PWA vs Expo — живут оба | `docs/adr/0018,0019,0020,0007`; `apps/mobile/` (51 файл, Expo 54) + responsive web |
| «Нет обзора 152-ФЗ/GDPR для школ и minors» | Внутренние тексты есть: `/privacy`, `/consent`, `/offer`, `/refunds`, `AGE_MODES`, `CONSENT`, `DSAR_RETENTION` + subagent 04. Но это редакции без ссылок на нормы, не внешний research | `docs/LEGAL.md:11–25`; `docs/archive/subagents/04-identity-security-compliance.md:3–7` |
| «`V4_BLUEPRINT.md` — источник по лицензиям» | Документ помечен историческим; решения перенесены в ADR-0018…0024, а раздел про источники остался там же и не обновлялся | `V4_BLUEPRINT.md:3,561–581` |
| «React UMD с unpkg — риск» | Верно по сути, но не в локальном `sandbox-preview.ts` (его нет на ветке), а в `sandbox-card.tsx` на `origin/dev`; версия не пинована, SRI нет | `git grep unpkg origin/dev`; `sandbox-card.tsx:326,338` |
| «Маржа 200–300% может быть недостижима» | Она арифметически отрицательна при цене $2/$10 за 1M: 2M-курс = 4 400 CNT × 558,9 ₽/1k ≈ 2 459 ₽ себестоимости против 484 ₽ выручки. 242,5% держится только на $0.10/$0.50 | `TOKEN_ECONOMICS.md:12,26–31`; расчёт согласован с `research/specs/payments.md` |
| «Практики не исследовались» | Исследовались в сессиях: 22.10 — Brilliant/Duolingo/Khan Academy/Code.org/Linear; 23.10 — Яндекс Учебник и Code.org CS Fundamentals. Но в репозиториях от этого 0 файлов | `ses_e9b989d61…` (22.10), `ses_e9995c174…` (23.10); `grep` по `docs/` = 0 |
| «Даты и источники решений есть» (неявно) | У 25 ADR **нет ни одной даты**; в матрице конкурентов половина цен — «оценка» | `grep -l "Дата\|Date" docs/adr/*.md` = 0 из 25 |

## Чего не хватает

- **Единый реестр лицензий на ассеты.** `SourceMaterial` покрывает материалы тенанта, но не маскотов, шрифты, CDN, фото дек и OER. Следствие — NC-модель на платном проде нигде не помечена как запрещённая.
- **Политика лицензий, а не проверка строки.** `isKnownLicenseCode()` пропускает любую непустую строку, кроме `unknown`/`unverified`; `CC BY-NC 4.0` и `CC BY-ND 4.0` проходят в платный курс без блокировки и без хранения доказательства.
- **Конкурентная матрица v2.** Нужны 5–7 игроков с URL, датой проверки и ценой в ₽; сейчас RU-consumer (Stepik, Skillbox, Coursera, Codecademy) не разобран, а матрица лежит в `archive/`.
- **Внешняя база практик.** Интервалы 1/3/7/14/30, mastery 80%, энергия и «один путь» — разумные гипотезы, но без ссылок на исследования; методику нечем защитить перед школой и родителем.
- **Сравнение AI-провайдеров.** Нет таблицы цена/1M, latency, надёжность strict-JSON, residency, DPA; выбор модели — одна строка env, и она уже расходится между файлами.
- **Build-vs-buy с ценой.** PWA vs Expo (оба живут), свой Docker vs Piston (цена поддержки 6 образов не посчитана), внешнее видео vs свой SFU.
- **Research-лог.** Сессии 20.10 (CC0-киты), 22–23.10 (практики), 17.11 (модели) не оставили документа; артефакты фермы удалены, знания потеряны.
- **Лицензия самого продукта.** У L3 нет `LICENSE`; у школы и презентаций — проприетарная лицензия ООО «Программисты Будущего», а оператор по `LEGAL.md` — ИП Жуман. Разные правообладатели в одной линейке.

## P0 / P1

- **P0 (общий с brand_motion и privacy_legal). NC-ассет на коммерческом проде без атрибуции.** Strayberry Cat (CC BY-NC 4.0) смонтирован в кабинете `itbeta.ru`, файл отдаётся с прода; в `server/` и `static/` нет ни автора, ни лицензии, ни ссылки. NC запрещает коммерческое использование — кредит в футере этого не исправляет. Опаснее источника: решение принято по фразе владельца «лицензий нету» (сессия 17.11), без проверки. Нужна замена или письменное разрешение.
- **P0 (общий с payments). Выбор модели и цена не зафиксированы, поэтому маржа недоказуема.** Ветка ставит `gpt-6-luna`, пример personal-api — `claude-haiku-5-5`, а экономика посчитана по цене Claude Haiku 5.5. Пока модель и цена не сведены в один источник, любой прогноз маржи — гипотеза, а живой AI включать нельзя.
- **P1. Гейт лицензий даёт ложное «разрешено».** Непустая строка лицензии проходит в платный курс; NC/ND/SA не блокируются, ссылка на лицензию и доказательство не обязательны. Это тише и опаснее, чем отсутствие реестра: система выглядит проверяющей.
- **P1. React-preview зависит от unpkg.** Внешняя точка отказа и потенциальный канал скрипта: CSP разрешает любой скрипт с `unpkg.com`, версия `react@18` не пинована, SRI нет; нарушает принцип «без CDN» и ломает офлайн.
- **P1. Google Fonts в L3.** IP ученика уходит в Google (152-ФЗ/GDPR-трансфер), офлайн-режим ломается, принцип владельца «без Google Fonts» нарушен. Лицензии шрифтов (OFL) при этом чистые — вопрос в хостинге, не в правах.
- **P1. Конкурентная матрица не годится для решения.** Половина цен — «оценка» без URL и даты, RU-consumer не разобран, документ в `archive/`. Приоритеты продукта и тарифы опираются на гипотезы.
- **P2. Практики без внешней базы.** Интервалы повторений и mastery-порог не обоснованы источником — методика держится на вкусе, а не на доказательствах.
- **P2. Research не сохраняется.** 0/25 ADR с датой, 0 файлов после трёх исследовательских сессий, CC0-киты удалены. Следующий бот начнёт с нуля.

## Задачи

| Задача | Приоритет | Владелец | Критерий готовности |
|---|---|---|---|
| Реестр лицензий v1: маскоты, шрифты, CDN, фото дек, OER | P0 | researcher + brand_motion + privacy_legal | таблица «ассет — лицензия — attribution — allowed_use — источник — дата»; NC/ND помечены запрещёнными |
| Решение по NC-маскоту: замена или разрешение | P0 | владелец + brand_motion + privacy_legal | на проде либо своя модель, либо письменное разрешение; атрибуция, если требуется |
| Allowlist лицензий в коде: блок NC/ND/SA для платного, обязательный `licenseUrl` и evidence | P1 | researcher + platform_core + privacy_legal | `CC BY-NC` в платном курсе → отказ с понятной ошибкой; тест на 5 кодов |
| Конкурентная матрица v2 (5–7 игроков, URL, дата, цена в ₽) | P1 | researcher | таблица с проверяемыми ссылками и датой; Stepik/Skillbox/Coursera/Codecademy + AI-homework |
| Сравнение AI-провайдеров: цена/1M, latency, strict-JSON, residency, DPA | P1 | researcher + payments + data_analyst | таблица + рекомендация + одна зафиксированная модель и цена в env/доке |
| Убрать unpkg из preview (локальный React runtime, пин версии) | P1 | researcher + devops | preview работает без сети; CSP без внешних доменов; smoke зелёный |
| Self-host шрифтов (OFL) вместо Google Fonts | P1 | researcher + brand_motion | 0 запросов к `fonts.googleapis.com`; 390/1440 без сдвига метрик |
| Обоснование интервалов 1/3/7/14/30 и mastery 80% источниками | P2 | researcher + curriculum-lead | 3–5 ссылок + короткое «почему так» в методичке |
| Research-лог (один файл, обновляется) | P2 | researcher | каждая находка: вопрос, источники, дата, вывод, ссылка на артефакт |
| Решение PWA vs Expo и политика мобильной поставки | P2 | researcher + cpp_3d + devops | один документ с ценой поддержки двух путей |

## Открытые вопросы

1. Какие 5–7 конкурентов считаем главными? Рекомендую: GetCourse, «Мой Класс», ChatGPT, Photomath, Stepik, Duolingo, Coursera — по одному на каждую реальную угрозу.
2. Какой бюджет на AI в месяц и целевая себестоимость одного ученика? Без этого сравнение провайдеров не имеет критерия.
3. Кто правообладатель продукта — ИП или ООО? Нужен один ответ для лицензий, оферты и выплат.
4. Разрешаем ли NC-ассеты на коммерческом проде? Рекомендую нет: замена дешевле юридического риска.

## Токены

Изучение: input ≈ 90–130k, output ≈ 12–18k (26.11.2026, второй проход по ветке и коду).
Реализация: реестр лицензий — 80–120k; allowlist в коде — 60–100k; конкурентная матрица v2 — 100–150k; AI-провайдеры — 100–150k; обоснование практик — 40–70k; research-лог — 20–30k.

## Подпись специалиста

Проверил: `researcher`, 26.11.2026, режим «только чтение и план».
Факты с источниками:
1. Runner реально исполняет 6 языков: python/javascript/c/cpp/csharp/lua — `services/code-runner/README.md`, `app/main.py`.
2. Реестр лицензий есть, но гейт пропускает NC/ND/SA — `apps/api/src/materials/course-source.appendix.ts:37–40`.
3. NC-маскот на коммерческом проде — `work/mascot/shepherd/*`, `itbeta.ru`.
4. Google Fonts и unpkg нарушают local-first — `apps/web/app/globals.css`, preview.
5. Конкурентная матрица 17 игроков есть в архиве, но без URL/дат — `docs/archive/subagents/01-market-strategy.md:167–241`.

Подпись: **researcher**, 26.11.2026.
