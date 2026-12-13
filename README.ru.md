<div align="center">

# OpenMW Mods

Lua-моды для [OpenMW](https://openmw.org) — открытого движка *The Elder Scrolls III: Morrowind*.

[English](README.md) · **Русский**

[![CI](https://github.com/volcmen/openmw-mods/actions/workflows/ci.yml/badge.svg)](https://github.com/volcmen/openmw-mods/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

</div>

## Моды

| Мод | Что делает | Версия | Скачать |
| --- | --- | --- | --- |
| [**Wayfinder**](wayfinder/README.ru.md) | Журнал, компас и маршруты по Вварденфеллу и материку. Есть отдельные сборки для Tamriel Rebuilt. | 2.1.0 | [Релизы](https://github.com/volcmen/openmw-mods/releases/tag/wayfinder-v2.1.0) |

<p align="center">
  <a href="wayfinder/README.ru.md"><img src="wayfinder/docs/media/cover.webp" alt="Wayfinder" width="820"></a>
</p>

### Языки Wayfinder

Во всех трёх архивах есть пять языков интерфейса. Язык подсказок и маршрутов зависит от игровых данных.

| Язык | [Base](wayfinder/README.ru.md#поддерживаемые-языки) | Задания TR и TR-Factions |
| --- | --- | --- |
| English | Английское издание | Да |
| Русский | Издание 1С | Да |
| Deutsch | Немецкое издание | — |
| Français | Французское издание | — |
| Italiano | Перевод на основе английских данных | — |

## Установка

Каждый мод — обычная папка данных OpenMW. Скачай zip из релиза мода, распакуй куда угодно, затем

- **Лаунчер:** *Каталоги данных* → добавить распакованную папку → *Файлы данных* → отметить `.omwscripts` мода, или
- **openmw.cfg:** добавить две строки (путь и имя файла — в README мода):

  ```ini
  data="/путь/к/Wayfinder"
  content=wayfinder.omwscripts
  ```

## Устройство репозитория

```
<мод>/
  mod/          то, что ставит игрок (папка данных OpenMW)
  tools/        офлайн-генераторы, если мод строит данные из файлов игры
  tests/        тесты чистой Lua-логики (LuaJIT)
  docs/         скриншоты, заметки по устройству
  README.md  README.ru.md  CHANGELOG.md
tools/          общие скрипты: package.sh (zip релиза), changelog.sh
```

Релизы помечаются тегом мода — `wayfinder-v1.0.0` — и собираются [GitHub Actions](.github/workflows/release.yml).

[Участие в разработке и переводе](CONTRIBUTING.md) · [Сообщить о проблеме](https://github.com/volcmen/openmw-mods/issues/new/choose) · [Безопасность](SECURITY.md)

## Примечания

- Код: [MIT](LICENSE). Сообщения об ошибках и pull request'ы приветствуются; для крупных изменений сначала открой [issue](https://github.com/volcmen/openmw-mods/issues).
- Моды пишутся с помощью ИИ-ассистента (Claude) и проверяются автором в игре.
- *The Elder Scrolls* и *Morrowind* — товарные знаки ZeniMax Media Inc. Проект не связан с Bethesda Softworks и ZeniMax и не
  одобрен ими. Игровые ресурсы не включены: моды, которым нужны данные игры, строят их из **твоих** файлов игры или содержат
  только короткие производные ссылки (id записей, имена, координаты).
