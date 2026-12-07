#!/usr/bin/env python3
"""Schrijft de App Store-metadata van Vlagdagen BE 2.0.0 (nl-NL, fr-FR, en-US) en controleert de limieten."""
import os
BASE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "metadata")

COMMON = {
    "copyright.txt": "© 2026 Léon van der Linden",
    "primary_category.txt": "LIFESTYLE",
    "secondary_category.txt": "REFERENCE",
}

L = {}
L["nl-NL"] = {
    "name": "VlagDagen BE",
    "subtitle": "Mag de vlag vandaag uit?",
    "promotional_text": "Nieuw: VlagDagen BE 2.0! Een ochtendmelding op elke vlagdag, alle vlagdagen in je agenda, widgets en de feestdagen van jouw gemeenschap. In het Nederlands en het Frans.",
    "keywords": "vlaggen,belgië,belgische,halfstok,koningsfeest,nationale feestdag,wapenstilstand,bevlagging",
    "description": """Mag de vlag vandaag uit? Met VlagDagen BE weet je het altijd. De app toont alle officiële Belgische vlagdagen volgens het koninklijk besluit van 5 juli 1974 en geeft je op de ochtend van elke vlagdag een seintje.

JA OF NEE, IN ÉÉN OOGOPSLAG
Open de app en je ziet het meteen: Ja. of Nee. Is het een vlagdag, dan zie je ook welke vlaggen uitgaan (de Belgische, de Europese of die van je gemeenschap) en of de vlag halfstok hangt.

AUTOMATISCH EEN MELDING
• Ochtendmelding op elke vlagdag, op een tijd die jij kiest
• Optioneel ook een seintje de avond ervoor
• Per vlagdag aan of uit te zetten
• Werkt ook als de app gesloten is

ALLE VLAGDAGEN IN JE AGENDA
Met één tik zet de app alle vlagdagen, drie jaar vooruit, in een eigen agenda op je iPhone of iPad.

JOUW GEMEENSCHAP OF GEWEST
Kies Vlaanderen, Wallonië, Brussel of de Duitstalige Gemeenschap, en zie ook de regionale feestdagen: 11 juli, 27 september, de derde zondag van september, 8 mei en 15 november.

NOG MEER
• Aftelklok tot de volgende vlagdag
• Vlagadvies op basis van het actuele weer
• Handleiding: hijsen, halfstok en meerdere vlaggen
• Veelgestelde vragen over de Belgische vlag
• Widgets voor het beginscherm en het toegangsscherm
• Lichte en donkere weergave, ook op iPad
• In het Nederlands en het Frans

PRIVACY
VlagDagen BE verzamelt geen persoonsgegevens. Meldingen en agenda-items worden op je eigen toestel ingepland.

VlagDagen BE is geen app van de Belgische overheid. Meer apps van de ontwikkelaar: lrvdlinden.app""",
    "release_notes": """VlagDagen BE 2.0 is een volledig nieuwe app!

• Nieuw ontwerp met een geanimeerd openingsscherm
• Groot Ja. of Nee. en welke vlaggen vandaag uitgaan
• Ochtendmelding op een tijd naar keuze, ook de avond ervoor
• Zet alle vlagdagen met één tik in je agenda
• Kies je gemeenschap of gewest voor de regionale feestdagen
• Aftelklok, vlagadvies en een handleiding
• Widgets voor het beginscherm en het toegangsscherm
• Nu in het Nederlands en het Frans, en ook op iPad""",
}
L["fr-FR"] = {
    "name": "VlagDagen BE",
    "subtitle": "Peut-on pavoiser aujourd’hui ?",
    "promotional_text": "Nouveau : VlagDagen BE 2.0 ! Une notification le matin de chaque jour de pavoisement, tous les jours dans votre agenda, des widgets et les fêtes de votre communauté.",
    "keywords": "drapeau,pavoisement,belgique,berne,fête nationale,fête du roi,armistice,drapeau belge,jour férié",
    "description": """Peut-on sortir le drapeau aujourd’hui ? Avec VlagDagen BE, vous le savez toujours. L’app affiche tous les jours de pavoisement officiels en Belgique selon l’arrêté royal du 5 juillet 1974 et vous prévient le matin de chaque jour de pavoisement.

OUI OU NON, EN UN COUP D’ŒIL
Ouvrez l’app et vous le voyez tout de suite : Oui. ou Non. Si c’est un jour de pavoisement, vous voyez aussi quels drapeaux sont hissés (belge, européen ou celui de votre communauté) et si le drapeau est en berne.

UNE NOTIFICATION AUTOMATIQUE
• Notification le matin de chaque jour de pavoisement, à l’heure de votre choix
• En option, aussi un rappel la veille
• À activer ou désactiver par jour
• Fonctionne même lorsque l’app est fermée

TOUS LES JOURS DANS VOTRE AGENDA
En un geste, l’app ajoute tous les jours de pavoisement, trois ans à l’avance, dans un agenda dédié sur votre iPhone ou iPad.

VOTRE COMMUNAUTÉ OU RÉGION
Choisissez la Flandre, la Wallonie, Bruxelles ou la Communauté germanophone, et voyez aussi les fêtes régionales : 11 juillet, 27 septembre, troisième dimanche de septembre, 8 mai et 15 novembre.

ET AUSSI
• Compte à rebours jusqu’au prochain jour de pavoisement
• Conseil drapeau selon la météo actuelle
• Guide : hisser, mettre en berne, plusieurs drapeaux
• Questions fréquentes sur le drapeau belge
• Widgets pour l’écran d’accueil et l’écran verrouillé
• Apparence claire et sombre, aussi sur iPad
• En français et en néerlandais

CONFIDENTIALITÉ
VlagDagen BE ne collecte aucune donnée personnelle. Les notifications et les rendez-vous sont planifiés sur votre propre appareil.

VlagDagen BE n’est pas une application des autorités belges. Plus d’apps du développeur : lrvdlinden.app""",
    "release_notes": """VlagDagen BE 2.0 est une toute nouvelle application !

• Nouveau design avec un écran d’ouverture animé
• Un grand Oui. ou Non. et les drapeaux hissés aujourd’hui
• Notification le matin à l’heure de votre choix, aussi la veille
• Ajoutez tous les jours à votre agenda en un geste
• Choisissez votre communauté ou région pour les fêtes régionales
• Compte à rebours, conseil drapeau et guide
• Widgets pour l’écran d’accueil et l’écran verrouillé
• Désormais en français et en néerlandais, et aussi sur iPad""",
}
L["en-US"] = {
    "name": "VlagDagen BE",
    "subtitle": "Can the flag go out today?",
    "promotional_text": "New: VlagDagen BE 2.0! A morning notification on every Belgian flag day, all flag days in your calendar, widgets and your community’s holidays. In Dutch and French.",
    "keywords": "belgium,flag days,flagpole,half-mast,national day,king's feast,armistice,belgian flag,holidays",
    "description": """Can the Belgian flag go out today? With VlagDagen BE you always know. The app shows all official Belgian flag days under the Royal Decree of 5 July 1974 and notifies you on the morning of every flag day.

The app itself is available in Dutch and French.

YES OR NO AT A GLANCE
Open the app and you see it right away. On a flag day you also see which flags go out (Belgian, European or your community’s) and whether the flag flies at half-mast.

AUTOMATIC NOTIFICATIONS
• Morning notification on every flag day, at a time you choose
• Optionally also a reminder the evening before
• Turn notifications on or off per flag day

ALL FLAG DAYS IN YOUR CALENDAR
With one tap the app adds all flag days, three years ahead, to a separate calendar on your iPhone or iPad.

YOUR COMMUNITY OR REGION
Choose Flanders, Wallonia, Brussels or the German-speaking Community to also see the regional holidays.

MORE
• Countdown to the next flag day
• Flag advice based on the current weather
• Guide and FAQ about the Belgian flag
• Widgets for the Home Screen and Lock Screen
• Light and dark appearance, also on iPad

PRIVACY
VlagDagen BE collects no personal data.

VlagDagen BE is not an app of the Belgian government. More apps by the developer: lrvdlinden.app""",
    "release_notes": """VlagDagen BE 2.0 is a completely new app!

• New design with an animated launch screen
• A big Yes or No, plus which flags go out today
• Morning notification at a time of your choice, also the evening before
• Add all flag days to your calendar with one tap
• Choose your community or region for the regional holidays
• Countdown, flag advice and a guide
• Widgets for the Home Screen and Lock Screen
• Now in Dutch and French, and also on iPad""",
}
URLS = {"support_url": "https://vlagdagen.be", "marketing_url": "https://vlagdagen.be", "privacy_url": "https://lrvdlinden.app/privacy"}
LIMITS = {"name": 30, "subtitle": 30, "promotional_text": 170, "description": 4000, "release_notes": 4000}

os.makedirs(BASE, exist_ok=True)
for f, v in COMMON.items():
    open(os.path.join(BASE, f), "w").write(v + "\n")
ok = True
for loc, fields in L.items():
    d = os.path.join(BASE, loc); os.makedirs(d, exist_ok=True)
    for k, v in {**fields, **URLS}.items():
        open(os.path.join(d, f"{k}.txt"), "w").write(v + "\n")
        if k in LIMITS and len(v) > LIMITS[k]:
            ok = False; print(f"TE LANG {loc}/{k}: {len(v)} > {LIMITS[k]}")
    kb = len(fields["keywords"].encode())
    if kb > 100: ok = False; print(f"TE LANG {loc}/keywords: {kb} bytes")
    print(f"{loc}: naam {len(fields['name'])}, ondertitel {len(fields['subtitle'])}, promo {len(fields['promotional_text'])}, keywords {kb} B, beschrijving {len(fields['description'])}")
print("OK" if ok else "FOUTEN")
