# notes — манифест источников конспектов

**Дата:** 26.11.2026
**Зачем:** убрать расхождение «27 + 11 = 38 при 34 текстах» и зафиксировать, откуда взят каждый конспект — до любых правок и до версионирования.
**Режим:** только чтение Learning; записан только этот файл в `research/study`.

---

## 1. Счёт: где была ошибка

| Что считал | Число | Как считал |
|---|---|---|
| Конспектов | **34** | все `.md` в `docs/notes/{ai,da}`, кроме `index.md` и `_template.md` |
| Ссылаются на запись | **23** | `source_recording` ≠ «нет, только ноутбук» |
| Без записи | **11** | `source_recording: "нет, только ноутбук"` |
| Файлов транскриптов в 23 конспектах | **26** | 3 занятия записаны двумя частями (AI practice 6, AI practice 8, AI practice 12) |
| Уникальных имён транскриптов | **26** | дублей нет |

**Ошибка в отчёте:** я взял 27 из первого прохода по `source_recording`, куда попала строка `имя .txt` из `_template.md`, и сравнил множество имён файлов (26) с числом конспектов (23). Отсюда «27 + 11». Верно: **23 + 11 = 34**; файлов-записей 26, потому что три занятия в двух частях.

Проверка складывается: 23 конспекта с записью + 11 «только ноутбук» = 34 текста; 34 страницы = 34 ссылки в `docs/notes/index.md`.

---

## 2. Манифест: текст → ноутбук → запись → статус

Пути к ноутбукам даны относительно `~/Documents`; абсолютные пути в frontmatter отмечены `abs`.

### Анализ данных (19)

| # | Текст | Слов | Ноутбук | Запись | Статус |
|---|---|---|---|---|---|
| 1 | `da/lecture-01-osnovy-statistiki.md` | 3495 | `Data_analytic/01-osnovy-analiza-i-statistika.ipynb` (abs) | — | только ноутбук |
| 2 | `da/lecture-01-sravnenie-velichin.md` | 3326 | `Data_analytic/lection-1.ipynb` (abs) | — | только ноутбук |
| 3 | `da/lecture-02-cpt-gipotezy.md` | 2874 | `Data_analytic/02-cpt-kvantili-i-gipotezy.ipynb` (abs) | — | только ноутбук |
| 4 | `da/lecture-02-snizhenie-razmernosti.md` | 3183 | `Data_analytic/lection-2.ipynb` (abs) | `data_analytic-3-lecction.txt` | запись |
| 5 | `da/lecture-04-signaly-veyvlety.md` | 3915 | `Data_analytic/lection-4.ipynb` | `data_analytic_4_lection.txt` | запись |
| 6 | `da/lecture-05-spektralnyy-analiz.md` | 3627 | `Data_analytic/lection-5.ipynb` | `lection_data_analytic_5.txt` | запись |
| 7 | `da/lecture-06-eda-i-dannye.md` | 3156 | `Data_analytic/lection-6.ipynb` (abs) | `data_analytic_lection_6.txt` | запись |
| 8 | `da/practice-03-gipotezy.md` | 3471 | `Data_analytic/practice-3.ipynb` (abs) | — | только ноутбук |
| 9 | `da/practice-04-gipotezy-proporcii.md` | 3993 | `Data_analytic/Practice-4.ipynb` (abs) | `data_analytic_4practice.txt` | запись |
| 10 | `da/practice-05-klasterizaciya.md` | 3631 | `Data_analytic/practice-5.ipynb` (abs) | `Data_analytic_5pracite.txt` | запись |
| 11 | `da/practice-06-regressiya.md` | 3428 | `Data_analytic/practice-6.ipynb` | `practice-6-Dara_analytic.txt` | запись |
| 12 | `da/practice-07-skolzyashchee-srednee.md` | 3744 | `Data_analytic/practice-7.ipynb` (abs) | `Data_analityc_7practice.txt` | запись |
| 13 | `da/practice-08-fft-periodogramma.md` | 3461 | `Data_analytic/practice-8.ipynb` | `data_analytic_practice_8.txt` | запись |
| 14 | `da/practice-09-acf-sezonnost.md` | 3998 | `Data_analytic/practice-9.ipynb` | `data_analytic_practie-9.txt` | запись |
| 15 | `da/practice-10-sarima-prognoz.md` | 3213 | `Data_analytic/practice-10.ipynb` (abs) | `data_analytic_10_practice.txt` | запись |
| 16 | `da/practice-11-avtokoder.md` | 3550 | `Data_analytic/practice-11.ipynb` (abs) | `data_analytic_practice_10.txt` | запись |
| 17 | `da/practice-12-avtokoder-shum.md` | 1103 | `Data_analytic/practice-12.ipynb` | — | только ноутбук, **краткий (1103)** |
| 18 | `da/practice-13-anomalii.md` | 3994 | `Data_analytic/practice-13.ipynb` (abs) | `data_analytic_practice_13.txt` | запись |
| 19 | `da/practice-14-doli-hr.md` | 1036 | `Data_analytic/practice-14.ipynb` (abs) | — | только ноутбук, **краткий (1036)** |

### Искусственный интеллект (15)

| # | Текст | Слов | Ноутбук | Запись | Статус |
|---|---|---|---|---|---|
| 20 | `ai/lecture-01-regex.md` | 3493 | `AI_bergant/01-regulyarnye-vyrazheniya.ipynb` | — | только ноутбук |
| 21 | `ai/lecture-02-derevya.md` | 3040 | `AI_bergant/02-derevya-resheniy.ipynb` | — | только ноутбук |
| 22 | `ai/lecture-03-svm-metriki.md` | 3970 | `AI_bergant/lection-3.ipynb` | `lection-2-AI.txt` | запись |
| 23 | `ai/lecture-04-keras.md` | 3398 | `AI_bergant/lection-4.ipynb` | `Recording 2.txt` | запись |
| 24 | `ai/lecture-05-cnn.md` | 3987 | `AI_bergant/lection-5.ipynb` | `AI_leaction_5.txt` | запись |
| 25 | `ai/practice-03-derevya-pca.md` | 3023 | `AI_bergant/practice-3.ipynb` | — | только ноутбук |
| 26 | `ai/practice-04-ansambli.md` | 3172 | `AI_bergant/practie-4.ipynb` | `Practice-4-AI.txt` | запись |
| 27 | `ai/practice-05-neyroseti-mlp.md` | 3260 | `AI_bergant/practice-5.ipynb` | `AI_bergard_5practice.txt` | запись |
| 28 | `ai/practice-06-torch-optimizatory-tekst.md` | 3970 | `AI_bergant/practice-6.ipynb` | `AI_bergart_practice_6.txt` + `AI_practice-6-prodolshenie.txt` | запись (2 части) |
| 29 | `ai/practice-07-word2vec.md` | 3617 | `AI_bergant/practice-7.ipynb` | `AI-practice-7.txt` | запись |
| 30 | `ai/practice-08-cnn-pos.md` | 3459 | `AI_bergant/practice-8.ipynb` | `AI_practice_8.txt` + `AI_practice_8_prodolzenie.txt` | запись (2 части) |
| 31 | `ai/practice-10-ner-pos.md` | 2754 | `AI_bergant/practice-10.ipynb` | `ИИ - practice-10.txt` | запись |
| 32 | `ai/practice-12-gan.md` | 2790 | `AI_bergant/practice-12.ipynb` | `AI_practice_12.txt` + `data_analityc_practice_14.txt` | запись (2 части, вторая из DA) |
| 33 | `ai/practice-12-rnn.md` | 3431 | `AI_bergant/12_предсказание_следующего_символа.ipynb` | — | только ноутбук |
| 34 | `ai/practice-13-ner-spacy.md` | 3498 | `AI_bergant/13_ner.ipynb`; `AI_bergant/14_spacy.ipynb` | — | только ноутбук (2 ноутбука) |

Все 34 ноутбука существуют на диске (проверено по путям). Все 26 файлов записей существуют в `~/Downloads` (проверено).

---

## 3. Аномалии, которые манифест выявил

1. **Имена записей не соответствуют занятиям** (проверял по содержимому, не по имени):
   - `lection-2-AI.txt` → конспект `ai/lecture-03-svm-metriki` (в файле 6 упоминаний «опорных», 2 — SVM);
   - `data_analytic_practice_10.txt` → конспект `da/practice-11-avtokoder` (12 упоминаний автоэнкодера);
   - `data_analityc_practice_14.txt` → вторая часть `ai/practice-12-gan` (есть «генератор»/«дискриминатор»), при этом `da/practice-14` помечен «только ноутбук».
   Вывод: привязка проверяется только по содержимому и хэшу. По имени — ложный результат.
2. **Два канала доставки.** `AI_bergant/practice-9.ipynb` содержит inline-конспект (~3344 слова), страницы в `docs/notes/ai` нет; `AI_bergant/practice-13.ipynb` — без конспекта. Остальные 16 ноутбуков AI имеют inline-текст.
3. **Смешанный формат путей:** 12 конспектов DA ссылаются на ноутбук абсолютным путём, остальные — относительным.
4. **Два кратких конспекта** (1103 и 1036 слов) помечены «только ноутбук» — их объём совпадает с тем, что даёт ноутбук без записи: вероятная причина, а не небрежность.
5. **Записи не хранятся в репозитории** — 26 файлов только в `~/Downloads`; очистка папки обнуляет проверяемость 23 конспектов.

---

## 4. Спека валидатора `docs/notes`

Файл: `scripts/validate_notes.py`. Запуск: `python3 scripts/validate_notes.py [--json] [--strict]`.
Ничего не меняет, только читает и печатает `путь:строка: код сообщения`. Код возврата 1, если есть `error`.

### Проверки

| Код | Уровень | Правило |
|---|---|---|
| `FM-01` | error | Нет `title`, `subject`, `source_notebook` или `source_recording` в frontmatter |
| `FM-02` | error | `subject` не из `{"Анализ данных", "Искусственный интеллект"}` |
| `FM-03` | error | Путь ноутбука абсолютный (`/home/...`) — должен быть относительно `~/Documents` |
| `FM-04` | error | Указанного ноутбука нет на диске (каждый из списка через `;`) |
| `FM-05` | error | `source_recording` не «нет, только ноутбук» и файла нет в каталоге записей (по умолчанию `~/Downloads`, переопределяется `NOTES_SOURCES`) |
| `STR-01` | error | Нет одного из 8 разделов шаблона или нарушен порядок: «О чём эта запись», «Главные идеи», «Полный разбор», «Код», «Формулы», «Задание / практика», «Что спросят», «Связи» |
| `VOL-01` | error | Меньше 1800 слов (для новых текстов) |
| `VOL-02` | warn | Меньше 1800 слов при `source_kind: notebook-only` — допустимо, но статус обязан быть в frontmatter |
| `VOL-03` | warn | Больше 4000 слов |
| `IDX-01` | error | Текста нет в `docs/notes/index.md` или ссылка в индексе битая |
| `SRC-01` | error | Есть `[?]`, `TODO`, `lorem`, `имя .txt` — недописанный шаблон |
| `SRC-02` | error | ASR-мусор в тексте: `торч`, `коллаб`, `контакт-фол`, `десижн три` (список в `learner/constructs.json` → `asr_fixup`) |
| `Code-01` | warn | В ноутбуке есть код, а в тексте нет ни одного блока ```python``` |
| `MAN-01` | error | `--strict`: sha256 записи не совпадает с манифестом `docs/notes/_sources.json` |
| `MAN-02` | warn | Запись используется в двух конспектах или в манифесте нет строки для этого текста |

### Правила, которые сознательно не проверяются

- «Не выдумано ли» — машинно не проверяется. Замена: `MAN-01` (та же запись, тот же хэш) + выборочная ручная сверка формул и чисел с ноутбуком.
- Стиль и «ИИ-следы» в конспекте — только человек. Это не сдача; правило ≤50 % к конспектам не применяется.

### Интеграция

- Сначала — отдельный запуск; после разрешения владельца — в `serve.sh` перед `mkdocs build` и в pre-commit.
- Легаси-исключения на первый прогон: два кратких текста (#17, #19) получают `source_kind: notebook-only` и `VOL-02` (warn), а не `VOL-01`.
- Манифест `docs/notes/_sources.json` строится из таблицы выше: `text`, `notebooks[]`, `recordings[]`, `sha256`, `words`, `source_kind`.

### Критерий готовности

34 текста, 0 `error`, 6 `warn` (2 кратких + 2 абсолютных пути считаются в `FM-03` как error → значит, 14 правок путей до первого прогона), манифест покрывает все 34 строки, хэши совпадают с файлами в `~/Downloads`.

---

## 5. Машинный манифест

Рядом лежит `research/study/_sources.json` — тот же манифест для валидатора: 34 записи `{text, words, subject, notebooks[], source_kind, recordings[{file, bytes, sha256}]}`.

Сверка при сборке (26.11.2026): 34 текста, 23 с записью / 11 notebook-only, 34/34 ноутбука существуют, 26 файлов записей найдены, 0 отсутствующих, 12 текстов с абсолютными путями. Хэши — sha256 файлов в `~/Downloads` на этот момент; если запись заменят, `MAN-01` это поймает.

