# brand_motion — айдентика, маскот, анимации, визуал

**Статус:** проверено специалистом `brand_motion`, два прохода 26.11.2026 (12:2x и 13:16). Режим владельца — только чтение и план; ничего не запускалось и не менялось, кроме этого файла.
**База проверки:** L3 — `origin/dev` `e0fa452` (локальный `dev` `268925f`, −227 коммитов, 93 грязных файла); школа — `work` `b158808` (89 грязных файлов, прод `itbeta.ru`); деки — `presentation` (0 коммитов, 5 066 изменений, 2,9 ГБ, 22 628 файлов).
**Источники:** `OWNER_PORTRAIT.md`, `PROJECT_STATE.md`, `DECISIONS.md`, `plans/SCHOOL_PLAN.md`, `portraits/{WORK_SCHOOL,LEARNING3_PROD}.md`, `Learning3-v4/docs/{DESIGN,DESIGN_SYSTEM,MOTION,MOBILE_DIRECTION,PERSONAL_DESIGN_SYSTEM,DUOLINGO_PERSONAL_PATH_SPEC}.md`, `Learning3-v4/.cursor/skills/learning3-design/tokens.md`, `work/docs/{DESIGN,DESIGN_DIRECTION,PREMIUM_LAYOUT_RULES,ENGINE_AUDIT_VISUAL}.md`, `work/reports/all-decks-visual-audit-{summary,scored}.json`, `presentation/{PRODUCT,CONTEXT}.md`, `presentation/catalog/{themes,references}/*`, `data/sessions.csv`, сессии по дизайну/анимациям/маскоту.

## Цели владельца

| Цель | Дата / источник |
|---|---|
| «Не как обычно. Как на проду. Красиво, честно и работало» | `OWNER_PORTRAIT.md:20` |
| Проверять глазами 360/390/1440, скриншоты — обязательное доказательство | `OWNER_PORTRAIT.md:136,179`; `PROJECT_STATE.md:35,68` |
| Два регистра: школа — Calm Editorial Academy; детские экраны/деки — тактильный Duolingo | `WORK_SCHOOL.md`, `work/docs/DESIGN.md:17`, `work/docs/DESIGN_DIRECTION.md` |
| L3 — премиальный продукт, первый экран «кино», один градиент, плавный скролл | `LEARNING3_PROD.md`, `Learning3-v4/docs/DESIGN.md` |
| Мобилка — не сжатый десктоп; 390/1440, без overflow | `DECISIONS.md` (27.10, 23.10) |
| Анимации плавные, но не мешающие; не «красиво и пусто» | `OWNER_PORTRAIT.md:60`; `ENGINE_AUDIT_VISUAL.md` |
| Маскот и 3D — смысл, а не аттракцион; лицензия должна быть | `WORK_SCHOOL.md`, `plans/SCHOOL_PLAN.md:47` |
| «Без доказательства — не готово» | `DECISIONS.md` (26.11) |

## Что подтвердилось (с доказательствами)

| Факт | Доказательство |
|---|---|
| L3: бумага `#f3efe6`, ink `#080b10`, primary `#2456ff`, lime `#d9ff3f`, coral `#ff6b4a` | `apps/web/app/globals.css:8–21` (есть и в `origin/dev`) |
| L3 display — **Russo One**, Unbounded только запасной; body Manrope; mono JetBrains Mono | `globals.css:166–200`, `apps/web/tailwind.config.ts:12`; `tokens.md`: «docs/DESIGN.md, где display назван Unbounded, устарел» |
| L3 motion — системный: 0.9s reveal, stagger 45ms, `cubic-bezier(.22,1,.36,1)`, выход 210ms, только `opacity/transform/filter`, `prefers-reduced-motion` | `docs/MOTION.md`; `apps/web/components/motion/page-motion.tsx`; 9 блоков reduced-motion в `globals.css` |
| Motion не только описан, но и проверяется тестом — reveal, route-overlay, очистка exit-класса, `reducedMotion: reduce` | `apps/web/scripts/motion-smoke.mjs`; входит в `verify:ui` (`package.json`: smoke:motion) |
| L3 mobile-базлайн 390×844 и 5 вьюпортов 320–768 | `apps/web/scripts/design-audit.mjs:36`, `mobile-smoke.mjs:41`, `scripts/personal-mobile-visual.mjs:14` |
| Школа: Calm Editorial Academy, тёмный лес + тёплая бумага, лайм/мох, Nunito + Inter, локальные шрифты | `work/docs/DESIGN.md:17–44`, `server/ui/css.mjs:1367+` (SITE) |
| Маскот школы — Strayberry Cat (3D), смонтирован в кабинете, мобильные размеры 138–210px, reduced-motion учтён | `server/portal/cabinet.mjs:310–316`, `static/assets/mascot/shepherd/{mount.js,strayberry.glb,widget.css:26}` |
| Лицензия Strayberry Cat — **CC BY-NC 4.0** | `mascot/shepherd/README.md:5`; модель в `static/assets/mascot/shepherd/strayberry.glb` |
| Визуальный аудит 1 077 дек: 123 critical / 95 major / 218 deep-flagged / 694 ok, снимок сайта 10.11 | `work/reports/all-decks-visual-audit-summary.json` |
| Деки: 1 077 `presentation.html` в `work`, mobile-проход 390×844 (2–3 слайда на деку, выборочно) | `work/scripts/qa-visual.mjs:14,36`, `work/docs/ENGINE_AUDIT_VISUAL.md` |
| `presentation` — не копия `work/decks`, а отдельная фабрика: 1 080 `deck.json`, у каждой деки тема | `presentation/decks/**/deck.json` |

## Что было неверно (исправлено)

| Было в черновике | Факт | Доказательство |
|---|---|---|
| «В `mobile-personal.css` ~80 хардкодов мимо токенов» | Файл лежит по другому пути (`components/personal/mobile/mobile-personal.css`, 2 402 строки), и в нём **5** литералов цвета (`3×rgba` + `#0b7a55` + `#fff`) против **263** `var(--p-*)`. Проблема не в хардкодах, а в трёх CSS-слоях Personal: `personal.css` 7 269 строк + `mobile-shell.css` 550 + `mobile-personal.css` 2 402 | `grep -c` по файлу; `app/personal/layout.tsx:8–9`, `components/personal/mobile/mobile-path.tsx:12` |
| «Нет единого motion-бюджета» | Бюджет есть, реализован и покрыт смоуком (`motion-smoke.mjs`). Нет не бюджета, а **общего бренд-стандарта движения между L3, школьным порталом и деками** | `docs/MOTION.md`; `motion-smoke.mjs`; `work/docs/DESIGN.md` §8 (120–180ms) |
| «Нет доказанных скриншотов 390/1440» | Гейты написаны, но в CI идёт только часть: `verify:ui` = personal, catalog, mobile, motion, chat, constructor, constructor-mobile, learn-certificates, learn-course. **`audit:design` (19 маршрутов ×1440 и ×390) в CI не входит вовсе** | `package.json:106`; `.github/workflows/ci.yml` job `ui-verify` |
| «123 critical — это overflow/плотные деки» | Скоринг 10.11 считает critical по плотности/длине/плейсхолдерам: 575 dense-слайдов на 123 деки, 8 дек длиной 36–38 слайдов, 3 — с плейсхолдерами. Overflow в этом прогоне **не измерялся**; QA 9 дек (26.10) дал 0 critical и 0 overflow | `all-decks-visual-audit-scored.json`; `ENGINE_AUDIT_VISUAL.md:18,94` |
| «1 077 дек» как единственный факт | 1 077 — это `work`. В `presentation` отдельная фабрика: **1 080** `deck.json` / 1 081 `presentation.html`, 12 тем, **0 коммитов** и 5 066 изменений | `find`; `git log` = 0 |
| «Два источника CSS-правды» | Школьный layout склеивает **три** токен-набора: `CSS + DUO + SITE`; в `css.mjs` пять экспортов стилей (CSS/CLAY/GLASS/DUO/SITE) и 64 `!important` | `server/ui/layout.mjs:4,229`; `css.mjs:6,496,628,816,1367` |
| «Unbounded — display L3» | В CSS и Tailwind первым идёт **Russo One**, Unbounded — fallback; `docs/DESIGN.md` отстал. Плюс L3 грузит шрифты с `fonts.googleapis.com`, хотя школьный стайлгайд требует «без CDN» | `globals.css:166`; `app/layout.tsx:31–34`; `work/docs/DESIGN_DIRECTION.md` |
| «`DESIGN_SYSTEM.md` описывает кабинеты» | На `origin/dev` организации удалены (`feat/remove-organizations`): `/app` — редирект по роли, в `app/app/` остался один файл. `docs/DESIGN_SYSTEM.md:32–41` и `design-audit.mjs` продолжают перечислять `/app/students`, `/app/team`, `/app/consents` | `git ls-tree origin/dev apps/web/app/app/` |
| «Старый SVG-Мурзик — dead code» | SVG-Мурзика в дереве нет. Мёртвый код — CSS `.site-mascot` под Jake и прототип `mascot/jake` (CC BY-NC-SA 4.0), плюс `shepherd.glb` «для отката» | `grep "svg" widget.css` = 0; `mascot/jake/README.md:35` |
| «Маскот = Strayberry Cat» без уточнения | У L3 маскота в коде нет: «Cute Ghost» существует только в спеке Personal-пути | `docs/DUOLINGO_PERSONAL_PATH_SPEC.md:12,79` |
| «`DESIGN_SYSTEM.md` задаёт primary `#2f5bff`, coral `#ff8a68`» | Живой CSS — `#2456ff` / `#ff6b4a`; документ расходится с кодом на двух ключевых акцентах | `docs/DESIGN_SYSTEM.md:15` против `globals.css:17,21` |
| «Деки — один бренд с темами» | Темы — это фактически 10 брендов: neuro 420, kids 143, blender 120, web 100, js 91, arcade 75, terminal 68, ps 44, comp 17, business 2. При этом `catalog/references/palettes.md` прямо запрещает «нейро-фиолетовый», а neuro (чёрный + фуксия + циан) — самая частая тема | `presentation/decks/**/deck.json`; `catalog/themes/neuro.css`; `catalog/references/palettes.md:3` |

## Второй проход: что добавилось

| Новое | Доказательство | Почему важно |
|---|---|---|
| Лицензионный гейт ассетов L3 пропускает почти всё: `isKnownLicenseCode()` = «непустая строка, кроме unknown/unverified» | `apps/api/src/materials/material.contract.ts:199` (есть в `origin/dev`) | `CC BY-NC 4.0` проходит как «известная лицензия» и едет в платный курс; гейт `LICENSE_NOT_APPROVED` создаёт видимость проверки |
| Медиа дек без документированной лицензии: 2 743 изображения в 1 079 `media/`, **0** файлов `memory/builds/<slug>/media.md` | `find decks -type d -name media`; `find memory -name media.md`; `presentation/PRODUCT.md` критерий «готово» №4 | Собственный контракт фабрики дек не выполняется ни в одной деке: происхождение картинок не восстановить |
| Визуальные гейты на `origin/dev` ходят по удалённым маршрутам `/app/*` | `design-audit.mjs:11`, `mobile-smoke.mjs` (учитель/ученик ведут на `/app/...`) | `design-audit` упадёт на assert 200; `mobile-smoke` статус не проверяет и сохранит скриншоты 404-страниц как «доказательство» |
| Новые кабинеты `/learn` (17 файлов) и `/teach` (10 файлов) не покрыты визуальными смоуками | `git ls-tree origin/dev apps/web/app/learn|teach`; `verify:ui` | 390-проверки для ученика и преподавателя после смены структуры отсутствуют |
| 1440-аудит `audit:design` в CI не запускается | `verify:ui` = 9 смоуков, `audit:design` вне списка | 1440 доказывается только вручную, а ручной скрипт сломан |
| Школьный портал: прод отдаёт NC-модель без атрибуции, проверено и снаружи | `curl` исследователя: 200, 570 584 B; `grep` по `server/` и `static/` = 0 совпадений | Риск не гипотетический — ассет уже в проде |
| Дизайн-работа последних двух недель — это мобилка L3, а не школа | `data/sessions.csv`: 18.11 — mobile shell/lesson/courses/analytics redesign; 22.11 — 6 mobile visual audits; 24.11 — mobile path/nav/motion/polish audits | Приоритет владельца сместился на L3-mobile; школьный визуал с 5.11 не проверялся |

## Чего не хватает

- **Brand kit.** Логотип, палитра, типографика, обложки, шаблоны занятий — в `DESIGN_DIRECTION.md` это «следующий уровень» п.2, не сделано. Отсюда расхождение: портал школы (лайм/мох, Nunito+Inter), деки `premium` (`#fff8eb`, cobalt `#3157f6`), 10 тем `presentation`, L3 (синий `#2456ff` + lime `#d9ff3f`, Russo One+Manrope).
- **Решение «один бренд или два регистра».** Бумага школы и L3 почти совпала (`#f3f0e7` vs `#f3efe6`), ink близок; расходятся акцент и шрифты. Объединение дешевле, чем кажется, но решения нет.
- **Visual baseline в git.** Скриншоты пишутся в `/tmp/opencode`; эталонов в репозиториях нет. Сессия «Design regression tests» (20.11, `presentation`) файлов baseline не оставила.
- **A11y-гейт для сайтов.** Контраст автоматически проверяется только `qa-studio` для дек; у L3 и школьного портала нет ни контраста, ни focus, ни alt в проверках.
- **Мобильный гейт школьного портала.** Автотеста 390 нет; последние скриншоты 21.10/5.11, а `server/ui/css.mjs` менялся 25.11.
- **Единый motion-стандарт между продуктами.** L3 — 0.9s/45ms, школа — 120–180ms, деки — переходы на кадр. По отдельности осмысленно, общего языка нет.
- **Реестр ассетов** (маскоты, шрифты, CDN, фото) и allowlist лицензий вместо проверки «строка не пустая».

## P0 / P1

- **P0. NC-маскот на живом коммерческом проде.** Strayberry Cat (CC BY-NC 4.0) смонтирован в кабинете школы на `itbeta.ru` и отдаётся наружу без атрибуции; NC запрещает коммерческое использование, поэтому кредит в футере проблему **не закрывает** — нужна замена или письменное разрешение. Риск уже активен.
- **P0 (рядом, общий с researcher).** Лицензионный гейт L3 принимает любую непустую строку как лицензию, а 2 743 изображения в деках не имеют документированного происхождения. То есть «лицензии проверены» — не свойство системы, а обещание.
- **P1. Визуальные гейты L3 не соответствуют новой структуре.** `design-audit` и `mobile-smoke` на `origin/dev` ходят по удалённым `/app/*`: первый упадёт, второй не проверяет статус и сохранит 404-страницы как «OK». `/learn` и `/teach` не покрыты 390-проверкой, 1440-аудит в CI не входит.
- **P1. Четыре палитры и три типографики без владельца.** Портал школы склеивает `CSS+DUO+SITE` с 64 `!important`; деки живут в 10 темах, где самая частая (neuro, 420 дек) нарушает собственный запрет «не нейро-фиолетовый»; L3 — отдельная система. Любая правка «в тон» ломает соседний экран.
- **P1. Лицензии персонажей не решены.** Strayberry (NC) на проде, Jake (NC-SA) в прототипе и мёртвом CSS; SA требует ту же лицензию для производных.
- **P2. Доказательства визуала не версионируются.** Скриншоты в `/tmp`, `presentation` без коммитов — правки дек не откатить и не сравнить.
- **P2. A11y без гейта.** WCAG AA заявлен в `DESIGN.md`, но не измеряется ни на сайте школы, ни в L3.

## Задачи

| Задача | Приоритет | Владелец | Критерий готовности |
|---|---|---|---|
| Маскот: разрешение правообладателя или замена на собственную модель | P0 | brand_motion + privacy_legal + владелец | на проде своя модель или письменное разрешение; атрибуция в футере |
| Allowlist лицензий вместо `isKnownLicenseCode()` + реестр ассетов | P0 | brand_motion + researcher + privacy_legal | NC/ND не проходят в платный курс; у каждого ассета есть источник и лицензия |
| Починить visual-гейт под `/learn`, `/teach`, `/personal`, `/creators`; проверять HTTP-статус | P1 | brand_motion + devops | `design-audit` и `mobile-smoke` зелёные на чистом `origin/dev`, 390 и 1440, 0 overflow, 0 404 |
| Включить `audit:design` (1440) в CI | P1 | brand_motion + devops | job падает на overflow/404, скриншоты — артефакт CI |
| Решение «один бренд / два регистра» + brand kit v1 | P1 | brand_motion + владелец | один документ: палитра, шрифты, логотип, правила для портала/дек/L3 |
| Свести школьный кабинет к одной токен-системе (`SITE`), убрать наслоение `CSS+DUO` | P1 | brand_motion + school_frontend | один набор токенов, 0 `!important` в новых правилах, скриншоты до/после |
| Baseline-скриншоты 390/1440 в git (вход, ученик, учитель, урок, оплата) | P1 | brand_motion + school_qa | 10 файлов в репозитории + команда сравнения |
| Mobile-гейт школьного портала 390×844 | P1 | brand_motion + school_qa | автотест с assert на overflow, свежие скриншоты после 25.11 |
| Визуальный ремонт дек: 123 critical → 0 | P1 | brand_motion + content_editor | повторный скоринг по тем же 1 077 декам, critical 0 |
| Правило темы vs палитра: либо разрешить neuro-направление, либо перевести 420 дек | P1 | brand_motion + content_editor | решение зафиксировано, `palettes.md` и `deck.json` не противоречат |
| Motion-стандарт между продуктами (длительности, easing, reduced-motion, бюджет FPS) | P2 | brand_motion | один документ + примеры в L3, портале, деках |
| A11y-гейт: контраст, focus, alt в чек-листе и в CI | P2 | brand_motion + school_qa | проверка падает на нарушении AA |

## Открытые вопросы

1. Один бренд на школу и L3 или два регистра? Бумага почти одна — объединять палитру и оставлять разные акценты?
2. Маскот: покупаем разрешение на Strayberry, меняем на свою модель или оставляем только 2D-персонажа?
3. Нужен ли L3 свой маскот (Cute Ghost) или это лишняя сущность?
4. Деки: 10 тем — это осознанная линейка продуктов или наследие? Кто владелец палитры?
5. Кто принимает визуал: владелец глазами или brand_motion по чек-листу и скриншотам?

## Токены

Изучение: input ≈ 180–240k, output ≈ 20–28k (два прохода по трём репозиториям и сессиям).
Реализация: починка гейтов + baseline — 120–200k; brand kit и сведение токенов школы — 150–250k; ремонт дек 123 critical — 400–700k (с content_editor); реестр ассетов и лицензионный allowlist — 80–150k; motion и a11y — 100–200k.

## Подпись специалиста

Проверил: `brand_motion`, 26.11.2026 (два прохода), режим «только чтение и план».
Факты с источниками:
1. NC-маскот Strayberry Cat на коммерческом проде — `work/mascot/shepherd/*`, `itbeta.ru`.
2. Visual-гейт L3 открывает 19 мёртвых `/app/*` — `apps/web/scripts/design-audit.mjs:36`, `mobile-smoke.mjs:41`.
3. L3 display — Russo One, Unbounded запасной — `globals.css:166–200`, `tokens.md`.
4. Четыре палитры и три типографики без владельца — `work/docs/DESIGN.md`, `presentation/catalog/themes/*`, `Learning3-v4/docs/DESIGN_SYSTEM.md`.
5. Motion-система L3 существует: 0.9s, stagger 45ms, reduced-motion — `docs/MOTION.md`.

Подпись: **brand_motion**, 26.11.2026.
