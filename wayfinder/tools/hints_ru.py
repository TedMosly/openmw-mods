"""Russian sentence templates of the generated hints.

Pattern (names always stay in the NOMINATIVE, exactly as in the game data, so no declension is needed):

    <Действие>: <кто/что>[ — <уточнение>]

    Поговорить: Фаргот — тема «кольцо»                       talk (topic), + «, ответ «...»» when a
    dialogue choice is needed
    Принести: Гравированное кольцо исцеления → Фаргот         bring (items -> recipient) [— тема «...»]
    Убить: Пещерная крыса x3                                  kill ("xN" repeats / count; "— всего N" for
    lists)
    Активировать: <объект>   Экипировать: <предмет>   Добыть: <предметы>
    Сопроводить: <NPC> → <место>
    Идти: <место>                                             goto (cell or object names)
    Ждать: ~N дн. (отдых или путешествие)   Ждать: один день   Спать: ...
    Любой член фракции «X» / Любой NPC класса «X» (ближайший)  "any member of" speakers
    Примечание: <текст>                                       steps without anything to point at

Lists: «A, B и C», «A x2», «A, B, C (ещё N)».  Quotes are «ёлочки».
"""

from __future__ import annotations

from types import MappingProxyType
from typing import Literal


class Ru:
    """Russian quest and navigation wording."""

    locale = "ru"
    higher = " или выше"
    stats = MappingProxyType(
        {
            "PCHealth": "Здоровье",
            "PCHealthPercent": "Здоровье %",
            "PCMagicka": "Магия",
            "PCFatigue": "Запас сил",
            "PCGender": "Пол",
            "PCExpelled": "Изгнан",
            "PCVampire": "Вампир",
            "PCWerewolf": "Оборотень",
            "PCCorprus": "Корпрус",
            "PCCommonDisease": "Обычная болезнь",
            "PCBlightDisease": "\u041c\u043e\u0440",
            "PCCrimeLevel": "Уровень преступности",
        }
    )
    VVARDENFELL = "Вварденфелл"
    OUTSIDE = "снаружи"

    def list_names(self, items: list[tuple[str, int]], limit: int = 3) -> str:
        """Format counted targets with a limit on visible names."""
        n = [f"{x!s} \xd7{int(c)}" if c > 1 else x for x, c in items]
        if len(n) > limit:
            return ", ".join(n[:limit]) + f" (ещё {len(n) - limit})"
        if len(n) > 1:
            return ", ".join(n[:-1]) + " и " + n[-1]
        return n[0] if n else "?"

    # ---- speakers
    def nearest(self, who: str) -> str:
        """Mark the closest matching target."""
        return f"{who} (ближайший)"

    def spec_member(self, fname: str) -> str:
        """Describe a speaker by faction membership."""
        return f"любой член фракции «{fname}»"

    def spec_class(self, _cid: str, name: str, /) -> str:
        """Describe a speaker by class."""
        return f"любой NPC класса «{name}»"

    def spec_cell(self, _cid: str, name: str, /) -> str:
        """Describe a speaker by location."""
        return f"кто-нибудь в «{name}»"

    def spec_race(self, _rid: str, name: str, /) -> str:
        """Describe a speaker by race."""
        return f"любой NPC расы «{name}»"

    def spec_npc(self) -> str:
        """Describe a speaker without identifying details."""
        return "любой NPC"

    # ---- dialogue
    def persuade(self, who: str, result: str) -> str:
        """Format a persuasion action."""
        if result == "Bribe Success":
            return f"{who} — открыть меню «Убеждение» и удачно предложить деньги."
        action = {
            "Intimidate Success": "Угрожающе",
            "Admire Success": "Вежливо",
            "Taunt Success": "Оскорбительно",
        }[result]
        return f"{who} — в меню «Убеждение» добиться успеха \u0441 помощью действия «{action}»."

    def talk(self, who: str, topic: str | Literal[False], choice: str | Literal[False]) -> str:
        """Format a conversation with its topic and response."""
        h = f"Поговорить: {who}"
        if topic:
            h += f" — тема «{topic}»"
        if choice:
            h += (", " if topic else " — ") + f"ответ «{choice}»"
        return h

    def bring(self, items: str, who: str, topic: str | Literal[False], choice: str | Literal[False]) -> str:
        """Describe an item delivery and the following dialogue."""
        h = f"Принести: {items} → {who}"
        if topic:
            h += f" — тема «{topic}»"
        if choice:
            h += (", " if topic else " — ") + f"ответ «{choice}»"
        return h

    # ---- script objectives
    def kill(self, names: str | None, count: int = 1) -> str:
        """Describe a kill objective with its target count."""
        if not (names is not None and names):
            return "Убить: цель" + (f" \xd7{int(count)}" if count > 1 else "")
        if count > 1:
            simple = not any(x in names for x in (",", " и ", "\xd7", "(ещё"))
            return "Убить: {}{}".format(
                names, (f" \xd7{int(count)}") if simple else (f" — всего {int(count)}")
            )
        return f"Убить: {names}"

    def activate(self, names: str | None) -> str:
        """Describe an activation objective."""
        return "Активировать: {!s}".format(names or "объект")

    def equip(self, names: str | None) -> str:
        """Describe an equipment requirement."""
        return "Экипировать: {!s}".format(names or "предмет")

    def get(self, names: str) -> str:
        """Describe an item collection objective."""
        return f"Добыть: {names}"

    def escort(self, names: str | None, where: str) -> str:
        """Format an escort and its destination."""
        return "Сопроводить: {}{}".format(names or "NPC", (" → " + where) if where else "")

    def goto_cell(self, name: str) -> str:
        """Direct the player to a cell."""
        return f"Идти: {name}"

    def goto_names(self, names: str | None) -> str:
        """Format a destination from target names."""
        return "Идти: {!s}".format(names or "место")

    def wait(self, days: int | None) -> str:
        """Describe a delay in game days."""
        return (
            (f"Ждать: ~{int(days)} дн. (отдых или путешествие)")
            if days is not None and days > 1
            else "Ждать: один день"
        )

    def sleep(self) -> str:
        """Prompt the player to rest."""
        return "Спать: это произойдёт во сне (отдохните в кровати)"

    def unknown(self, script: str) -> str:
        """Identify a script whose trigger could not be inferred."""
        return f"Примечание: продолжайте квест (неизвестный триггер: скрипт {script})"

    def pcspawn(self, names: str, *, plural: bool) -> str:
        """Describe targets that appear next to the player."""
        return "Примечание: {} {} рядом \u0441 вами (создаётся скриптом) после срабатывания триггера".format(
            names,
            "появятся" if plural else "появится",
        )

    def note(self) -> str:
        """Prompt the player to continue the quest."""
        return "Примечание: продолжайте квест"

    def nothing(self) -> str:
        """Explain why the current step has no location."""
        return (
            "Примечание: для этого шага нечего указать (скрипт, продвигающий "
            "\u0435\u0433\u043e, ни к чему не привязан); продолжайте игру"
        )

    # ---- requires texts
    def stat(self, label: str, op: str, val: float) -> str:
        """Format a stat comparison."""
        return f"{label} {op} {val}"

    def member_of(self, fname: str, rank: int | str | None = None) -> str:
        """Describe a faction and optional minimum rank."""
        t = f"Член фракции «{fname}»"
        if rank is not None:
            t += f", ранг «{rank}» или выше"
        return t

    # ---- world labels
    def region(self, n: str) -> str:
        """Format a region label."""
        return n  # "Район Горького Берега" stays as in the game data (genitive inside, no stripping)

    SERVICE = MappingProxyType(
        {
            "strider": "Силт-страйдер",
            "boat": "Лодка",
            "gondola": "Гондола",
            "guild": "Телепорт Гильдии магов",
            "travel": "Путешествие",
        }
    )

    def service_node(self, service: str, npc: str) -> str:
        """Label a transport stop."""
        return f"{service} ({npc})"

    def service_edge(self, service: str, town: str) -> str:
        """Label a transport connection."""
        return f"{service} → {town}"

    def ask_transport(self, npc: str, cell: str) -> str:
        """Describe a journey arranged through an NPC."""
        return f"Телепорт: {npc} → {cell}"

    def use_portal(self, obj: str, cell: str) -> str:
        """Describe a portal and its destination."""
        return f"Использовать: {obj} → {cell}"

    PORTAL = "портал"
    TELEPORT = "телепорт"
