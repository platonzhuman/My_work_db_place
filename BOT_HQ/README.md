# Штаб ботов

**Создано:** 26.11.2026  
**Владелец:** Платон  
**Оркестратор:** `general_bot`

---

## Что здесь

Это единая точка контекста для ботов, которые работают над тремя направлениями:

| Направление | Проекты | Портрет |
|---|---|---|
| **Школа** | `Documents/work`, `Documents/presentation` | [portraits/WORK_SCHOOL.md](portraits/WORK_SCHOOL.md) |
| **Learning3** | `Documents/Learning3-v4` | [portraits/LEARNING3_PROD.md](portraits/LEARNING3_PROD.md) |
| **Учёба** | `Documents/Learning`, `DB`, `AI_bergant`, `Data_analytic`, `web_proga`, `db_base`, `operation_system` | [portraits/HOME_STUDY.md](portraits/HOME_STUDY.md) |

Главный документ: **[OWNER_PORTRAIT.md](OWNER_PORTRAIT.md)** — кто владелец, как он думает, что требует и что ненавидит.

---

## Файлы

| Файл | Зачем |
|---|---|
| [OWNER_PORTRAIT.md](OWNER_PORTRAIT.md) | Краткий портрет владельца и правила для всех ботов |
| [OWNER_PORTRAIT_FULL.md](OWNER_PORTRAIT_FULL.md) | Полный портрет по всем 640 сессиям: характер, решения, триггеры, стиль |
| [portraits/WORK_SCHOOL.md](portraits/WORK_SCHOOL.md) | Школа: itbeta, деки, домашки, ферма, мобилка |
| [portraits/LEARNING3_PROD.md](portraits/LEARNING3_PROD.md) | Learning3: AI-курсы, организации, Personal, экономика |
| [portraits/HOME_STUDY.md](portraits/HOME_STUDY.md) | Учёба: SQL, ИИ/DA, веб, конспекты, PR |
| [AGENT_TEAM_PLAN.md](AGENT_TEAM_PLAN.md) | 21 бот, их зоны, границы, фазы запуска |
| [GROUPS.md](GROUPS.md) | Кого в какую группу объединять и почему |
| [MODEL_POLICY.md](MODEL_POLICY.md) | Единая модель всех ботов: `deepseek-v4.1-flash / high` |
| [PROJECT_STATE.md](PROJECT_STATE.md) | Текущее состояние, риски, следующие шаги |
| [DECISIONS.md](DECISIONS.md) | Решения владельца, чтобы не спорить заново |
| [SESSION_MAP.md](SESSION_MAP.md) | Карта 640 сессий и выводы |
| [data/sessions.csv](data/sessions.csv) | Машинный список всех сессий |

---

## Быстрый старт для нового бота

1. Прочитай `OWNER_PORTRAIT.md` — 10 минут.
2. Прочитай портрет своего направления.
3. Прочитай `PROJECT_STATE.md` и `DECISIONS.md`.
4. Найди свою зону в `AGENT_TEAM_PLAN.md`.
5. Не начинай работу, пока не сформулируешь:
   - цель;
   - пользователя;
   - ограничения;
   - что нельзя трогать;
   - критерий готовности;
   - доказательство.

---

## Контракт отчёта

```text
РЕЗУЛЬТАТ: 3–5 строк
ДОКАЗАТЕЛЬСТВО: тест / скриншот / файл / URL
РИСКИ: что может сломаться
НЕ СДЕЛАНО: честно
СЛЕДУЮЩИЙ ШАГ: один
```

Без доказательства — не «готово».

---

## Главные запреты

- Не выдумывать факты о владельце и проектах.
- Не делать незапрошенный рефакторинг и новые страницы.
- Не заявлять «готово» без проверки.
- Не хранить секреты в доках и памяти.
- Не давать готовые ответы за ученика.
- Не трогать прод, платежи, удаление и публикацию без подтверждения.
- Не показывать ответы в учебных деках.

---

## Что дальше

1. Создать 6 ботов фазы 0: `chief_of_staff`, `memory_keeper`, `school_lead`, `l3_lead`, `study_lead` + уже существующий `general_bot`.
2. Выдать каждому первый результат на неделю.
3. Запустить ежедневный дайджест в 14:00 и план на воскресенье 18:00.
4. Через неделю — фаза 1: `curriculum_lead`, `school_backend`, `school_frontend`, `course_engine`, `learning_experience`, `platform_core`, `db_tutor`.
