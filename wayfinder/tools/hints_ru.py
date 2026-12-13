"""Russian sentence templates of the generated hints.

Pattern (names always stay in the NOMINATIVE, exactly as in the game data, so no declension is needed):

    <Действие>: <кто/что>[ — <уточнение>]

    Поговорить: Фаргот — тема «кольцо»                       talk (topic), + «, ответ «...»» when a dialogue choice is needed
    Принести: Гравированное кольцо исцеления → Фаргот         bring (items -> recipient) [— тема «...»]
    Убить: Пещерная крыса ×3                                  kill ("×N" repeats / count; "— всего N" for lists)
    Активировать: <объект>   Экипировать: <предмет>   Добыть: <предметы>
    Сопроводить: <NPC> → <место>
    Идти: <место>                                             goto (cell or object names)
    Ждать: ~N дн. (отдых или путешествие)   Ждать: один день   Спать: ...
    Любой член фракции «X» / Любой NPC класса «X» (ближайший)  "any member of" speakers
    Примечание: <текст>                                       steps without anything to point at

Lists: «A, B и C», «A ×2», «A, B, C (ещё N)».  Quotes are «ёлочки».
"""


class Ru:
    locale = "ru"
    higher = " или выше"
    stats = {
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
        "PCBlightDisease": "Мор",
        "PCCrimeLevel": "Уровень преступности",
    }
    VVARDENFELL = "Вварденфелл"
    OUTSIDE = "снаружи"

    def list_names(self, items, limit=3):
        n = ["%s ×%d" % (x, c) if c > 1 else x for x, c in items]
        if len(n) > limit:
            return ", ".join(n[:limit]) + " (ещё %d)" % (len(n) - limit)
        if len(n) > 1:
            return ", ".join(n[:-1]) + " и " + n[-1]
        return n[0] if n else "?"

    # ---- speakers
    def nearest(self, who):
        return "%s (ближайший)" % who

    def spec_member(self, fname):
        return "любой член фракции «%s»" % fname

    def spec_class(self, cid, name):
        return "любой NPC класса «%s»" % name

    def spec_cell(self, cid, name):
        return "кто-нибудь в «%s»" % name

    def spec_race(self, rid, name):
        return "любой NPC расы «%s»" % name

    def spec_npc(self):
        return "любой NPC"

    # ---- dialogue
    def persuade(self, who, result):
        if result == "Bribe Success":
            return f"{who} — открыть меню «Убеждение» и удачно предложить деньги."
        action = {
            "Intimidate Success": "Угрожающе",
            "Admire Success": "Вежливо",
            "Taunt Success": "Оскорбительно",
        }[result]
        return f"{who} — в меню «Убеждение» добиться успеха с помощью действия «{action}»."

    def talk(self, who, topic, choice):
        h = "Поговорить: %s" % who
        if topic:
            h += " — тема «%s»" % topic
        if choice:
            h += (", " if topic else " — ") + "ответ «%s»" % choice
        return h

    def bring(self, items, who, topic, choice):
        h = "Принести: %s → %s" % (items, who)
        if topic:
            h += " — тема «%s»" % topic
        if choice:
            h += (", " if topic else " — ") + "ответ «%s»" % choice
        return h

    # ---- script objectives
    def kill(self, names, count=1):
        if not names:
            return "Убить: цель" + (" ×%d" % count if count > 1 else "")
        if count > 1:
            simple = not any(x in names for x in (",", " и ", "×", "(ещё"))
            return "Убить: %s%s" % (names, (" ×%d" % count) if simple else (" — всего %d" % count))
        return "Убить: %s" % names

    def activate(self, names):
        return "Активировать: %s" % (names or "объект")

    def equip(self, names):
        return "Экипировать: %s" % (names or "предмет")

    def get(self, names):
        return "Добыть: %s" % names

    def escort(self, names, where):
        return "Сопроводить: %s%s" % (names or "NPC", (" → " + where) if where else "")

    def goto_cell(self, name):
        return "Идти: %s" % name

    def goto_names(self, names):
        return "Идти: %s" % (names or "место")

    def wait(self, days):
        return ("Ждать: ~%d дн. (отдых или путешествие)" % days) if days and days > 1 else "Ждать: один день"

    def sleep(self):
        return "Спать: это произойдёт во сне (отдохните в кровати)"

    def unknown(self, script):
        return "Примечание: продолжайте квест (неизвестный триггер: скрипт %s)" % script

    def pcspawn(self, names, plural):
        return "Примечание: %s %s рядом с вами (создаётся скриптом) после срабатывания триггера" % (
            names,
            "появятся" if plural else "появится",
        )

    def note(self):
        return "Примечание: продолжайте квест"

    def nothing(self):
        return "Примечание: для этого шага нечего указать (скрипт, продвигающий его, ни к чему не привязан); продолжайте игру"

    # ---- requires texts
    def stat(self, label, op, val):
        return "%s %s %s" % (label, op, val)

    def member_of(self, fname, rank=None):
        t = "Член фракции «%s»" % fname
        if rank is not None:
            t += ", ранг «%s» или выше" % rank
        return t

    # ---- world labels
    def region(self, n):
        return n  # "Район Горького Берега" stays as in the game data (genitive inside, no stripping)

    SERVICE = {
        "strider": "Силт-страйдер",
        "boat": "Лодка",
        "gondola": "Гондола",
        "guild": "Телепорт Гильдии магов",
        "travel": "Путешествие",
    }

    def service_node(self, service, npc):
        return "%s (%s)" % (service, npc)

    def service_edge(self, service, town):
        return "%s → %s" % (service, town)

    def ask_transport(self, npc, cell):
        return "Телепорт: %s → %s" % (npc, cell)

    def use_portal(self, obj, cell):
        return "Использовать: %s → %s" % (obj, cell)

    PORTAL = "портал"
    TELEPORT = "телепорт"
