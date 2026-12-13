"""Sentence patterns for native quest data. Keep game labels verbatim."""

import sys

if sys.version_info >= (3, 12):
    from typing import override
else:
    from typing_extensions import override

from hints_en import En
from hints_ru import Ru


class Patterns(En):
    def __init__(self, locale, phrases):
        self.locale = locale
        self.p = phrases
        self.OUTSIDE, self.PORTAL, self.TELEPORT = phrases["outside"], phrases["portal"], phrases["teleport"]
        self.SERVICE = dict(
            zip(("strider", "boat", "gondola", "guild", "travel"), phrases["services"], strict=True)
        )
        self.stats = dict(zip(STATS, phrases["stats"], strict=True))

    @override
    def list_names(self, items, limit=3):
        names = [f"{n} ×{c}" if c > 1 else n for n, c in items]
        if len(names) > limit:
            return ", ".join(names[:limit]) + self.p["more"].format(len(names) - limit)
        if len(names) > 1:
            return ", ".join(names[:-1]) + self.p["and"] + names[-1]
        return names[0] if names else "?"

    @override
    def nearest(self, who):
        return self.p["nearest"].format(who)

    @override
    def spec_member(self, fname):
        return self.p["speaker"].format(self.faction(fname))

    def faction(self, name):
        return self.p.get("factions", {}).get(name.strip(), name.strip())

    @override
    def spec_class(self, cid, name):
        return self.p["class"].format(name)

    @override
    def spec_cell(self, cid, name):
        return self.p["cell"].format(name)

    @override
    def spec_race(self, rid, name):
        return self.p["race"].format(name)

    @override
    def spec_npc(self):
        return self.p["npc"]

    @override
    def persuade(self, who, result):
        return self.p["persuade"].format(who, self.p[result.split()[0]])

    def dialogue(self, action, topic, choice):
        parts = [action]
        if topic:
            parts.append(self.p["topic"].format(topic))
        if choice:
            parts.append(self.p["choice"].format(choice))
        return " — ".join(parts)

    @override
    def talk(self, who, topic, choice):
        return self.dialogue(self.p["talk"].format(who), topic, choice)

    @override
    def bring(self, items, who, topic, choice):
        return self.dialogue(self.p["bring"].format(items, who), topic, choice)

    @override
    def kill(self, names, count=1):
        return self.p["kill"].format(names or self.p["target"]) + (f" ×{count}" if count > 1 else "")

    @override
    def activate(self, names):
        return self.p["activate"].format(names or self.p["object"])

    @override
    def equip(self, names):
        return self.p["equip"].format(names or self.p["object"])

    @override
    def get(self, names):
        return self.p["get"].format(names)

    @override
    def escort(self, names, where):
        return self.p["escort"].format(names or self.p["npc"]) + (" > " + where if where else "")

    @override
    def goto_cell(self, name):
        return self.p["goto"].format(name)

    @override
    def goto_names(self, names):
        return self.goto_cell(names or self.p["place"])

    @override
    def wait(self, days):
        return self.p["days"].format(days) if days and days > 1 else self.p["day"]

    @override
    def sleep(self):
        return self.p["sleep"]

    @override
    def unknown(self, script):
        return self.p["script"].format(script)

    @override
    def pcspawn(self, names, plural):
        return self.p["spawn"].format(names)

    @override
    def note(self):
        return self.p["note"]

    @override
    def nothing(self):
        return self.p["nothing"]

    @override
    def member_of(self, fname, rank=None):
        return self.p["member"].format(self.faction(fname)) + (
            self.p["rank"].format(rank) + self.higher if rank else ""
        )

    @override
    def region(self, n):
        return n

    @override
    def service_edge(self, service, town):
        return f"{service} > {town}"

    @override
    def ask_transport(self, npc, cell):
        return f"{self.TELEPORT} · {npc} > {cell}"

    @override
    def use_portal(self, obj, cell):
        return f"{obj} > {cell}"

    @property
    def higher(self):
        return self.p["higher"]


STATS = (
    "PCHealth",
    "PCHealthPercent",
    "PCMagicka",
    "PCFatigue",
    "PCGender",
    "PCExpelled",
    "PCVampire",
    "PCWerewolf",
    "PCCorprus",
    "PCCommonDisease",
    "PCBlightDisease",
    "PCCrimeLevel",
)
PATTERNS = {
    "de": dict(
        outside="draußen",
        portal="Portal",
        teleport="Teleportation",
        services=["Schlickschreiter", "Boot", "Gondel", "Magiergilde", "Reise"],
        stats=[
            "Lebensenergie",
            "Lebensenergie %",
            "Magicka",
            "Ausdauer",
            "Geschlecht",
            "Ausgeschlossen",
            "Vampir",
            "Werwolf",
            "Corprus",
            "Gewöhnliche Krankheit",
            "Pest",
            "Kopfgeld",
        ],
        more=" (+{} weitere)",
        nearest="{} (in der Nähe)",
        member="Mitglied der Fraktion „{}“",
        speaker="einem Mitglied der Fraktion „{}“",
        rank=", Rang „{}“",
        higher=" oder höher",
        npc="einer Person",
        topic="Thema „{}“",
        choice="Antwort „{}“",
        cell="jemandem in „{}“",
        race="einer Person des Volkes „{}“",
        persuade="{} erfolgreich überzeugen mit „{}“",
        Bribe="Bestechen",
        Intimidate="Drohen",
        Admire="Bewundern",
        Taunt="Spotten",
        talk="Mit {} sprechen",
        bring="„{}“ an {} übergeben",
        kill="{} töten",
        target="Ziel",
        activate="{} aktivieren",
        equip="{} ausrüsten",
        get="Beschaffen — {}",
        object="Gegenstand",
        escort="{} begleiten",
        goto="{} aufsuchen",
        place="Zielort",
        day="Einen Tag warten",
        days="Etwa {} Tage warten, rasten oder reisen",
        sleep="In einem Bett schlafen",
        script="Aufgabe fortsetzen. Auslöser im Skript „{}“ unbekannt.",
        spawn="Nach Auslösen des Skripts in der Nähe nach folgender Begegnung suchen — {}.",
        note="Aufgabe fortsetzen.",
        nothing="Kein Ziel für diesen Schritt. Die Aufgabe weiterverfolgen.",
        **{"and": " und ", "class": "einer Person der Klasse „{}“"},
    ),
    "fr": dict(
        outside="à l’extérieur",
        portal="portail",
        teleport="Téléportation",
        services=["Échassier des marais", "Bateau", "Gondole", "Guilde des Mages", "Voyage"],
        stats=[
            "Santé",
            "Santé %",
            "Magie",
            "Fatigue",
            "Sexe",
            "Exclusion",
            "Vampire",
            "Loup-garou",
            "Peste",
            "Maladie commune",
            "Fléau",
            "Prime",
        ],
        more=" (+{} autres)",
        nearest="{} (à proximité)",
        member="Membre {}",
        speaker="un membre {}",
        factions={
            "Compagnie de l'Empire oriental": "de la Compagnie de l'Empire oriental",
            "Garde Royale": "de la Garde royale",
            "Skaal": "des Skaals",
        },
        rank=", rang « {} »",
        higher=" ou supérieur",
        npc="un personnage",
        topic="sujet « {} »",
        choice="réponse « {} »",
        cell="quelqu’un à « {} »",
        race="un personnage de race « {} »",
        persuade="Convaincre {} avec « {} »",
        Bribe="Corruption",
        Intimidate="Ton intimidant",
        Admire="Ton admiratif",
        Taunt="Ton sarcastique",
        talk="Parler à {}",
        bring="Remettre « {} » à {}",
        kill="Tuer {}",
        target="la cible",
        activate="Activer {}",
        equip="Équiper {}",
        get="À récupérer — {}",
        object="l’objet",
        escort="Escorter {}",
        goto="Rejoindre {}",
        place="la destination",
        day="Attendre un jour",
        days="Attendre environ {} jours en se reposant ou en voyageant",
        sleep="Dormir dans un lit",
        script="Poursuivre la quête. Déclencheur inconnu dans le script « {} ».",
        spawn="Au déclenchement du script, chercher à proximité la cible suivante — {}.",
        note="Poursuivre la quête.",
        nothing="Aucune cible pour cette étape. Poursuivre la quête.",
        **{"and": " et ", "class": "un personnage de classe « {} »"},
    ),
}


def get(locale):
    factory = {"en": En, "ru": Ru}.get(locale)
    return factory() if factory else Patterns(locale, PATTERNS[locale])
