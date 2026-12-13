"""Sentence patterns for native quest data. Keep game labels verbatim."""

from __future__ import annotations

import sys
from types import MappingProxyType
from typing import Any, Literal

if sys.version_info >= (3, 12):
    from typing import override
else:
    from typing_extensions import override

from hints_en import En
from hints_ru import Ru

Record = dict[str, Any]


class Patterns(En):
    """Localized hints assembled from language-specific phrase templates."""

    def __init__(self, locale: str, phrases: Record) -> None:
        """Bind phrases, service names and stat labels to this locale."""
        self.locale = locale
        self.p: dict[str, str] = {k: v for k, v in phrases.items() if isinstance(v, str)}
        self.higher = self.p["higher"]
        self.factions: dict[str, str] = phrases.get("factions", {})
        self.OUTSIDE, self.PORTAL, self.TELEPORT = phrases["outside"], phrases["portal"], phrases["teleport"]
        self.SERVICE = MappingProxyType(
            dict(zip(("strider", "boat", "gondola", "guild", "travel"), phrases["services"], strict=True))
        )
        self.stats = MappingProxyType(dict(zip(STATS, phrases["stats"], strict=True)))

    @override
    def list_names(self, items: list[tuple[str, int]], limit: int = 3) -> str:
        names = [f"{n} \xd7{c}" if c > 1 else n for n, c in items]
        if len(names) > limit:
            return ", ".join(names[:limit]) + self.p["more"].format(len(names) - limit)
        if len(names) > 1:
            return ", ".join(names[:-1]) + self.p["and"] + names[-1]
        return names[0] if names else "?"

    @override
    def nearest(self, who: str) -> str:
        return self.p["nearest"].format(who)

    @override
    def spec_member(self, fname: str) -> str:
        return self.p["speaker"].format(self.faction(fname))

    def faction(self, name: str) -> str:
        """Translate a faction name when a mapping exists."""
        return self.factions.get(name.strip(), name.strip())

    @override
    def spec_class(self, cid: str, name: str) -> str:
        return self.p["class"].format(name)

    @override
    def spec_cell(self, cid: str, name: str) -> str:
        return self.p["cell"].format(name)

    @override
    def spec_race(self, rid: str, name: str) -> str:
        return self.p["race"].format(name)

    @override
    def spec_npc(self) -> str:
        return self.p["npc"]

    @override
    def persuade(self, who: str, result: str) -> str:
        return self.p["persuade"].format(who, self.p[result.split(maxsplit=1)[0]])

    def dialogue(self, action: str, topic: str | Literal[False], choice: str | Literal[False]) -> str:
        """Append the conversation topic and choice to an action."""
        parts = [action]
        if topic:
            parts.append(self.p["topic"].format(topic))
        if choice:
            parts.append(self.p["choice"].format(choice))
        return " — ".join(parts)

    @override
    def talk(self, who: str, topic: str | Literal[False], choice: str | Literal[False]) -> str:
        return self.dialogue(self.p["talk"].format(who), topic, choice)

    @override
    def bring(self, items: str, who: str, topic: str | Literal[False], choice: str | Literal[False]) -> str:
        return self.dialogue(self.p["bring"].format(items, who), topic, choice)

    @override
    def kill(self, names: str | None, count: int = 1) -> str:
        return self.p["kill"].format(names or self.p["target"]) + (f" \xd7{count}" if count > 1 else "")

    @override
    def activate(self, names: str | None) -> str:
        return self.p["activate"].format(names or self.p["object"])

    @override
    def equip(self, names: str | None) -> str:
        return self.p["equip"].format(names or self.p["object"])

    @override
    def get(self, names: str) -> str:
        return self.p["get"].format(names)

    @override
    def escort(self, names: str | None, where: str) -> str:
        return self.p["escort"].format(names or self.p["npc"]) + (" > " + where if where else "")

    @override
    def goto_cell(self, name: str) -> str:
        return self.p["goto"].format(name)

    @override
    def goto_names(self, names: str | None) -> str:
        return self.goto_cell(names or self.p["place"])

    @override
    def wait(self, days: int | None) -> str:
        return self.p["days"].format(days) if days is not None and days > 1 else self.p["day"]

    @override
    def sleep(self) -> str:
        return self.p["sleep"]

    @override
    def unknown(self, script: str) -> str:
        return self.p["script"].format(script)

    @override
    def pcspawn(self, names: str, *, plural: bool) -> str:
        return self.p["spawn"].format(names)

    @override
    def note(self) -> str:
        return self.p["note"]

    @override
    def nothing(self) -> str:
        return self.p["nothing"]

    @override
    def member_of(self, fname: str, rank: int | str | None = None) -> str:
        return self.p["member"].format(self.faction(fname)) + (
            self.p["rank"].format(rank) + self.higher if (rank is not None and rank) else ""
        )

    @override
    def region(self, n: str) -> str:
        return n

    @override
    def service_edge(self, service: str, town: str) -> str:
        return f"{service} > {town}"

    @override
    def ask_transport(self, npc: str, cell: str) -> str:
        return f"{self.TELEPORT} · {npc} > {cell}"

    @override
    def use_portal(self, obj: str, cell: str) -> str:
        return f"{obj} > {cell}"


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
        outside="à l\u2019extérieur",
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
        cell="quelqu\u2019un à « {} »",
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
        object="l\u2019objet",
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


def get(locale: str) -> En | Ru:
    """Select the sentence templates for a locale."""
    factory = {"en": En, "ru": Ru}.get(locale)
    return factory() if factory else Patterns(locale, PATTERNS[locale])
