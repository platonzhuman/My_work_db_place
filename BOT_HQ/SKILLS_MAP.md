# Карта скиллов

**Дата:** 26.11.2026  
**Правило:** у каждого бота — свой обязательный минимум скиллов. Остальные он может вызвать только по необходимости.

Скиллы уже установлены глобально в `~/.config/opencode/skills`. Бот подключает нужный через инструмент `skill`. В `SOUL.md` каждого бота закреплён его набор.

---

## Штаб

| Бот | Обязательные скиллы |
|---|---|
| `general_bot` | `opencode`, `architecture-designer`, `feature-forge`, `code-reviewer`, `prompt-engineer`, `report` |
| `chief_of_staff` | `feature-forge`, `the-fool`, `report`, `architecture-designer` |
| `memory_keeper` | `spec-miner`, `code-documenter`, `report` |

## Школа

| Бот | Обязательные скиллы |
|---|---|
| `school_lead` | `architecture-designer`, `learning-course-builder`, `code-reviewer`, `design-review`, `report` |
| `curriculum_lead` | `learning-course-builder`, `prompt-engineer`, `code-documenter`, `design-review`, `frontend-design` |
| `school_backend` | `javascript-pro`, `api-designer`, `secure-code-guardian`, `sql-pro`, `debugging-wizard` |
| `school_frontend` | `javascript-pro`, `frontend-design`, `design-review`, `playwright-expert`, `impeccable-design-polish` |
| `farm_lead` | `game-developer`, `cpp-pro`, `websocket-engineer`, `secure-code-guardian`, `playwright-expert` |
| `school_qa` | `test-master`, `playwright-expert`, `code-reviewer`, `security-reviewer`, `debugging-wizard` |

## Learning3

| Бот | Обязательные скиллы |
|---|---|
| `l3_lead` | `architecture-designer`, `api-designer`, `feature-forge`, `code-reviewer`, `sre-engineer` |
| `course_engine` | `prompt-engineer`, `rag-architect`, `learning-course-builder`, `python-pro`, `api-designer` |
| `learning_experience` | `react-expert`, `nextjs-developer`, `learning-course-builder`, `design-review`, `test-master` |
| `platform_core` | `nestjs-expert`, `postgres-pro`, `api-designer`, `secure-code-guardian`, `typescript-pro` |
| `product_design` | `frontend-design`, `design-review`, `impeccable-design-polish`, `emil-design-eng`, `nextjs-developer` |
| `org_creators` | `fullstack-guardian`, `api-designer`, `secure-code-guardian`, `feature-forge`, `test-master` |
| `reliability_qa` | `security-reviewer`, `test-master`, `playwright-expert`, `sre-engineer`, `kubernetes-specialist`, `monitoring-expert` |

## Учёба

| Бот | Обязательные скиллы |
|---|---|
| `study_lead` | `learning-course-builder`, `the-fool`, `report`, `feature-forge` |
| `db_tutor` | `sql-pro`, `postgres-pro`, `database-optimizer`, `code-reviewer` |
| `ai_da_tutor` | `python-pro`, `pandas-pro`, `ml-pipeline`, `prompt-engineer`, `rag-architect` |
| `web_tutor` | `javascript-pro`, `frontend-design`, `debugging-wizard`, `test-master` |
| `notes_reviewer` | `code-documenter`, `learning-course-builder`, `prompt-engineer`, `code-reviewer` |

## Специалисты по вызову

| Бот | Обязательные скиллы |
|---|---|
| `cpp_3d` | `cpp-pro`, `game-developer`, `debugging-wizard` |
| `payments` | `secure-code-guardian`, `api-designer`, `sre-engineer` |
| `privacy_legal` | `security-reviewer`, `secure-code-guardian`, `spec-miner` |
| `data_analyst` | `pandas-pro`, `sql-pro`, `monitoring-expert` |
| `brand_motion` | `frontend-design`, `emil-design-eng`, `impeccable-design-polish` |
| `devops` | `devops-engineer`, `kubernetes-specialist`, `terraform-engineer`, `sre-engineer`, `monitoring-expert` |
| `content_editor` | `learning-course-builder`, `prompt-engineer`, `code-documenter` |
| `researcher` | `spec-miner`, `architecture-designer`, `the-fool` |

---

## Правила использования

1. **Сначала обязательный скилл, потом импровизация.**
2. **Не вызывать 10 скиллов ради отчёта.** 1–3 под задачу.
3. **Скилл не заменяет чтение проекта.** Сначала `bot-hq` и код.
4. **Если скилл противоречит правилам владельца — побеждает владелец.**
5. **Новый бот** получает набор из этой карты до первого запуска.
6. **Раз в месяц** проверять, что скиллы не удалены и не переименованы.

---

## Почему именно эти

- `learning-course-builder` — единственный, кто знает формат курсов, домашек и 7 стадий.
- `design-review` + `impeccable-design-polish` — визуальная приёмка «глазами».
- `playwright-expert` / `test-master` — доказательства, а не «готово».
- `security-reviewer` / `secure-code-guardian` — роли, tenant, minors, деньги.
- `postgres-pro` / `sql-pro` — школа и учёба.
- `prompt-engineer` / `rag-architect` — AI-курсы и intake.
- `sre-engineer` / `kubernetes-specialist` / `monitoring-expert` — прод, бэкапы, наблюдаемость.
- `the-fool` — pre-mortem и критика идей до того, как они сломают продукт.
