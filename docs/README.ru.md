# FreeLLMAPI Connect — Руководство на русском

[⬆ Наверх](../README.md) · [English](README.en.md) · [Español](README.es.md)

<div align="center">

# FreeLLMAPI Connect

**Установщик в один клик, который подключает [FreeLLMAPI](https://github.com/tashfeenahmed/freellmapi) к [OpenCode](https://opencode.ai) и [DeepSeek Harness](https://github.com/deepseek-ai/DeepSeek-Harness).**

</div>

---

## Что это

FreeLLMAPI — это локальный роутер, который объединяет множество бесплатных LLM-провайдеров
за одной точкой доступа, совместимой с OpenAI (`http://127.0.0.1:31415/v1`). OpenCode и
DeepSeek Harness говорят на протоколе OpenAI, поэтому могут его использовать — **если им
подключить провайдера.**

Именно это и делает данная программа. Это небольшой установщик для Windows, который:

- **проверяет**, что уже установлено, и **устанавливает** недостающее без вопросов;
- **запускает** локальный сервер FreeLLMAPI;
- **регистрирует** провайдера `freellmapi` в OpenCode и DeepSeek Harness;
- **проверяет** реальным запросом, что всё работает.

В репозитории **нет личных данных**: ни имён пользователей, ни путей, ни ключей.

## Что проверяется и устанавливается

| № | Компонент | Зачем | Как ставится, если нет | Источник |
|---|---|---|---|---|
| 1 | **Node.js** | Запускает сервер FreeLLMAPI и pnpm | `winget install OpenJS.NodeJS.LTS` | https://nodejs.org |
| 2 | **pnpm** | Ставит OpenCode и собирает сервер | `corepack enable` (идёт с Node.js) | https://pnpm.io |
| 3 | **Git** | Клонирует репозиторий FreeLLMAPI при необходимости | `winget install Git.Git` | https://git-scm.com |
| 4 | **OpenCode** | Командный агент, который будет использовать провайдера | `pnpm install -g opencode-ai` | https://opencode.ai |
| 5 | **DeepSeek Harness** | Харнесс агентов, который будет использовать провайдера | winget, затем официальный установщик | https://github.com/deepseek-ai/DeepSeek-Harness |
| 6 | **FreeLLMAPI** | Сам роутер моделей | winget, затем ZIP релиза GitHub, затем репозиторий | https://github.com/tashfeenahmed/freellmapi |

Если инструмент уже установлен, он не трогается (только проверяется). Запуск можно
повторять сколько угодно раз.

## Язык

Первая строка показывает определённый язык системы:

- `Idioma del sistema: español` → весь запуск на испанском;
- `Язык системы: русский` → весь запуск на русском;
- `System language: English` → весь запуск на английском.

Язык определяется по региональным настройкам Windows (`Get-UICulture`).

## По шагам

1. Скачайте ZIP со страницы **Releases** и распакуйте куда угодно.
2. Двойной щелчок по **`Arrancar-FreeLLMAPI.cmd`**.
3. В окне по разделам появится:

   ```
   FreeLLMAPI Connect
     Язык системы: русский

   == Node.js            [OK] Node.js v22.x
   == pnpm               [OK] pnpm en ...
   == Git                [OK] Git en ...
   == OpenCode           [OK] OpenCode en ...
   == DeepSeek Harness   [OK] DeepSeek Harness en ...
   == FreeLLMAPI         [OK] FreeLLMAPI en ...
   == Порт: 31415        [OK] API en http://127.0.0.1:31415/v1
   == Единый ключ        [OK] Единый ключ найден (...)
   == OpenCode: провайдер freellmapi      [OK] Provider записано в ...
   == DeepSeek Harness: провайдер freellmapi [OK] Ruta freellmapi записано в ...
   == Проверка API       [OK] API отвечает: <модель> -> 'listo'
   ```

4. Когда в итоге написано **FreeLLMAPI работает по адресу http://127.0.0.1:31415/v1**, откройте инструмент:

   - **OpenCode:** выберите провайдера **FreeLLMAPI (gratis)** → модель **auto**.
   - **DeepSeek Harness:** выберите **FreeLLMAPI (gratis)** → модель **FreeLLMAPI Auto (rota solo)**.

5. Панель роутера — **http://127.0.0.1:31415** (в браузере).

## Ручное управление

| Задача | Команда |
|---|---|
| Запуск из терминала | `powershell -NoProfile -ExecutionPolicy Bypass -File FreeLLMAPI-Connect.ps1` |
| Без ожидания клавиши | `powershell -NoProfile -ExecutionPolicy Bypass -File FreeLLMAPI-Connect.ps1 -SinEspera` |
| Автозапуск при входе | скопируйте `Start-FreeLLMAPI.vbs` в `Win+R` → `shell:startup` |
| Проверить API вручную | `Probar-FreeLLMAPI.mjs` (в ZIP) или `curl http://127.0.0.1:31415/api/health` |

## Какие файлы конфигурации меняются

| Что | Где (в профиле текущего пользователя) |
|---|---|
| Провайдер `freellmapi` в OpenCode | `%USERPROFILE%\.config\opencode\opencode.json` |
| Маршрут `freellmapi` в DeepSeek Harness | `%USERPROFILE%\.dsh\profiles\desktop\cordis.patch.yml` |
| Учётные данные DeepSeek Harness | `%USERPROFILE%\.dsh\.credentials.yaml` → `FREELLMAPI_API_KEY` |

Перед изменением каждый файл сохраняется как `<файл>.bak-freellmapi-<дата>`.

Ключ API этот репозиторий не содержит: он читается во время запуска из локальной базы
FreeLLMAPI — `%APPDATA%\FreeLLMAPI\freeapi.db`, таблица `settings`, ключ `unified_api_key`.

## Частые вопросы

**Выключил компьютер и включил снова — что делать?**
Настройки провайдера остаются. Нужно только снова запустить сервер FreeLLMAPI: двойной
щелчок по `Arrancar-FreeLLMAPI.cmd` или оставьте `Start-FreeLLMAPI.vbs` в папке «Автозагрузка»,
чтобы он запускался сам при входе в систему.

**Нужен ли ключ OpenAI?**
Нет. FreeLLMAPI отвечает с первой минуты через несколько провайдеров без ключа. Для реального
объёма и скорости зарегистрируйтесь бесплатно (Google AI Studio, Groq, Cerebras, OpenRouter…)
и вставьте ключи в панели FreeLLMAPI → страница Keys.

**Что делает `auto`?**
Это модель-роутер FreeLLMAPI: выбирает доступную модель/провайдера и переходит к следующему,
если один ограничен или недоступен — это и есть автоматическая ротация.

**Цифра «10,1 млрд токенов в месяц» — правда?**
Это маркетинговое заявление самого FreeLLMAPI, этим проектом не проверено. Достигается
только суммарно по всем 87 бесплатным аккаунтам провайдеров.

**Почему не используется настольный `.exe`?**
Это Electron-приложение в трее и оно может не оставлять фоновый сервер. Эта программа
запускает собранный сервер (`server/dist/index.js`) или клонирует и собирает репозиторий —
то, что реально обслуживает `/v1`.

## Благодарности

Вся сторонняя работа принадлежит её авторам. См. таблицу в
[главном README](../README.md#credits-and-third-party-software) и лицензию каждого проекта.
Этот репозиторий — MIT.

## Лицензия

MIT — см. [LICENSE](../LICENSE).
