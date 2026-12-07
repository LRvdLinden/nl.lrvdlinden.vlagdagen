#!/usr/bin/env python3
"""Bron van alle teksten van Vlagdagen BE (en, nl, fr).

python3 BE/Localization/strings.py  →  schrijft
  BE/Shared/Localizable.xcstrings
  BE/VlagdagenBE/Resources/InfoPlist.xcstrings
"""
import json
import os

# key: (en, nl, fr)
S = {
    # Algemeen
    "app.name": ("Vlagdagen BE", "Vlagdagen BE", "Vlagdagen BE"),
    "splash.country": ("Belgium", "België", "Belgique"),
    "tab.today": ("Today", "Vandaag", "Aujourd’hui"),
    "tab.agenda": ("Calendar", "Agenda", "Agenda"),
    "tab.guide": ("Guide", "Handleiding", "Guide"),
    "tab.faq": ("FAQ", "FAQ", "FAQ"),
    "tab.settings": ("Settings", "Instellingen", "Réglages"),
    "common.moreInfo": ("More info", "Meer info", "Plus d’infos"),
    "common.done": ("Done", "Klaar", "OK"),
    "common.retry": ("Try again", "Opnieuw proberen", "Réessayer"),
    "relative.today": ("Today", "Vandaag", "Aujourd’hui"),
    "relative.tomorrow": ("Tomorrow", "Morgen", "Demain"),
    "relative.inDays": ("In %lld days", "Over %lld dagen", "Dans %lld jours"),

    # Vandaag
    "today.question": ("Can the flag go out today?", "Mag de vlag vandaag uit?", "Peut-on sortir le drapeau aujourd’hui ?"),
    "today.yes": ("Yes", "Ja", "Oui"),
    "today.no": ("No", "Nee", "Non"),
    "today.regional": ("Regional", "Regionaal", "Régional"),
    "today.none": ("Today is %@. Not an official flag day.",
                   "Het is vandaag %@. Geen officiële vlagdag.",
                   "Nous sommes le %@. Pas de jour de pavoisement officiel."),
    "today.then": ("NEXT UP", "DAARNA", "ENSUITE"),
    "today.fullAgenda": ("Full calendar", "Hele agenda", "Tout l’agenda"),
    "next.header": ("NEXT FLAG DAY", "VOLGENDE VLAGDAG", "PROCHAIN JOUR DE PAVOISEMENT"),
    "countdown.days": ("days", "dagen", "jours"),
    "countdown.hours": ("hours", "uren", "heures"),
    "countdown.minutes": ("min", "min", "min"),
    "countdown.seconds": ("sec", "sec", "sec"),

    # Vlagadvies
    "advice.header": ("FLAG ADVICE", "VLAGADVIES", "CONSEIL DRAPEAU"),
    "advice.good.title": ("Good weather to fly the flag", "Goed weer om te vlaggen", "Beau temps pour pavoiser"),
    "advice.good.detail": ("A flag should fly proudly. Preferably take it in during storms, rain or at dusk.",
                           "Een vlag hoort fier in de wind. Haal hem bij storm, regen of schemering bij voorkeur binnen.",
                           "Un drapeau doit flotter fièrement. Rentrez-le de préférence en cas de tempête, de pluie ou à la tombée de la nuit."),
    "advice.caution.title": ("OK to fly, take care", "Vlaggen kan, let op", "Pavoiser est possible, prudence"),
    "advice.caution.rain": ("It is raining. A wet flag gets heavy; take it in if the rain continues.",
                            "Het regent. Een natte vlag wordt zwaar; haal hem bij aanhoudende regen binnen.",
                            "Il pleut. Un drapeau mouillé devient lourd ; rentrez-le en cas de pluie persistante."),
    "advice.caution.wind": ("Strong wind (%lld km/h). Check that the flag is securely attached.",
                            "Stevige wind (%lld km/u). Controleer of de vlag goed vastzit.",
                            "Vent soutenu (%lld km/h). Vérifiez que le drapeau est bien fixé."),
    "advice.no.title": ("Better not fly the flag", "Liever niet vlaggen", "Mieux vaut ne pas pavoiser"),
    "advice.no.thunder": ("There is a thunderstorm. Take the flag in.", "Er is onweer. Haal de vlag binnen.", "Il y a de l’orage. Rentrez le drapeau."),
    "advice.no.storm": ("Heavy gusts (%lld km/h). The flag could tear.",
                        "Zware windstoten (%lld km/u). De vlag kan scheuren.",
                        "Fortes rafales (%lld km/h). Le drapeau risque de se déchirer."),
    "advice.values": ("Wind %lld km/h · gusts %lld km/h · %lld°C",
                      "Wind %lld km/u · stoten %lld km/u · %lld °C",
                      "Vent %lld km/h · rafales %lld km/h · %lld °C"),
    "advice.failed.title": ("No weather data", "Geen weergegevens", "Pas de données météo"),
    "advice.failed.body": ("The weather could not be loaded.", "Het weer kon niet worden opgehaald.", "La météo n’a pas pu être chargée."),

    # Vlaggen
    "flag.belgium": ("Belgian flag", "Belgische vlag", "Drapeau belge"),
    "flag.belgium.short": ("Belgium", "België", "Belgique"),
    "flag.europe": ("European flag", "Europese vlag", "Drapeau européen"),
    "flag.europe.short": ("EU", "EU", "UE"),
    "flag.flanders": ("Flemish flag", "Vlaamse vlag", "Drapeau flamand"),
    "flag.flanders.short": ("Flanders", "Vlaanderen", "Flandre"),
    "flag.wallonia": ("Walloon flag", "Waalse vlag", "Drapeau wallon"),
    "flag.wallonia.short": ("Wallonia", "Wallonië", "Wallonie"),
    "flag.brussels": ("Brussels flag", "Brusselse vlag", "Drapeau bruxellois"),
    "flag.brussels.short": ("Brussels", "Brussel", "Bruxelles"),
    "flag.fwb": ("Wallonia-Brussels Federation flag", "Vlag van de Federatie Wallonië-Brussel", "Drapeau de la Fédération Wallonie-Bruxelles"),
    "flag.fwb.short": ("Wallonia-Brussels", "Wallonië-Brussel", "Wallonie-Bruxelles"),
    "flag.german": ("German-speaking Community flag", "Vlag van de Duitstalige Gemeenschap", "Drapeau de la Communauté germanophone"),
    "flag.german.short": ("German-speaking", "Duitstalig", "Germanophone"),
    "badge.halfmast": ("Half-mast", "Halfstok", "En berne"),

    # Instructies
    "instruction.halfmast": ("Flag at half-mast, in remembrance.", "Vlag halfstok, ter nagedachtenis.", "Drapeau en berne, en signe de deuil."),
    "instruction.regional": ("%@ on the public buildings of the community or region.",
                             "%@ op de openbare gebouwen van de gemeenschap of het gewest.",
                             "%@ sur les bâtiments publics de la communauté ou de la région."),
    "instruction.europeOnly": ("The European flag goes out; the Belgian flag may join it.",
                               "De Europese vlag gaat uit; de Belgische vlag mag erbij.",
                               "Le drapeau européen est hissé ; le drapeau belge peut l’accompagner."),
    "instruction.belgiumEurope": ("Belgian and European flags fully raised.", "Belgische en Europese vlag in top.", "Drapeaux belge et européen hissés."),
    "instruction.belgium": ("Belgian flag fully raised.", "Belgische vlag in top.", "Drapeau belge hissé."),

    # Regio's
    "region.all": ("All communities and regions", "Alle gemeenschappen en gewesten", "Toutes les communautés et régions"),
    "region.flanders": ("Flanders", "Vlaanderen", "Flandre"),
    "region.wallonia": ("Wallonia", "Wallonië", "Wallonie"),
    "region.brussels": ("Brussels", "Brussel", "Bruxelles"),
    "region.german": ("German-speaking Community", "Duitstalige Gemeenschap", "Communauté germanophone"),
    "region.none": ("National flag days only", "Alleen nationale vlagdagen", "Uniquement les jours nationaux"),

    # Agenda
    "agenda.rules": ("In Belgium a flag day does not move when it falls on a Sunday or public holiday. On 17 February the flag flies at half-mast. The flags of the communities and regions go out on their own holiday.",
                     "In België schuift een vlagdag niet op als hij op een zondag of feestdag valt. Op 17 februari hangt de vlag halfstok. De vlaggen van de gemeenschappen en gewesten gaan uit op hun eigen feestdag.",
                     "En Belgique, un jour de pavoisement n’est pas déplacé s’il tombe un dimanche ou un jour férié. Le 17 février, le drapeau est en berne. Les drapeaux des communautés et régions sont hissés le jour de leur fête."),
    "agenda.source": ("Source: Royal Decree of 5 July 1974 on flags on public buildings (last amended in 2015).",
                      "Bron: koninklijk besluit van 5 juli 1974 betreffende de bevlagging van de openbare gebouwen (laatst gewijzigd in 2015).",
                      "Source : arrêté royal du 5 juillet 1974 concernant le pavoisement des édifices publics (dernière modification en 2015)."),
    "agenda.search": ("Search flag days", "Zoek een vlagdag", "Rechercher un jour"),
    "agenda.showPast": ("Show past", "Toon voorbije", "Afficher les jours passés"),

    # Agenda-export
    "calendar.name": ("Belgian Flag Days", "Vlagdagen België", "Jours de pavoisement Belgique"),
    "calendar.banner.title": ("All flag days in your calendar", "Alle vlagdagen in je agenda", "Tous les jours dans votre agenda"),
    "calendar.banner.body": ("In a separate calendar, three years ahead.", "In een eigen agenda, drie jaar vooruit.", "Dans un agenda dédié, trois ans à l’avance."),
    "calendar.add": ("Add", "Toevoegen", "Ajouter"),
    "calendar.update": ("Update", "Bijwerken", "Mettre à jour"),
    "calendar.added": ("%lld flag days are now in your calendar.", "%lld vlagdagen staan nu in je agenda.", "%lld jours de pavoisement sont dans votre agenda."),
    "calendar.denied": ("No access to your calendar. Allow it in Settings › Privacy › Calendars.",
                        "Geen toegang tot je agenda. Sta dit toe in Instellingen › Privacy › Agenda’s.",
                        "Pas d’accès à votre agenda. Autorisez-le dans Réglages › Confidentialité › Calendriers."),
    "calendar.failed": ("That didn’t work: %@", "Dat lukte niet: %@", "Échec : %@"),

    # Detail
    "detail.how": ("How to fly the flag", "Zo hang je de vlag", "Comment pavoiser"),
    "detail.about": ("About this day", "Over deze dag", "À propos de ce jour"),
    "detail.who": ("Public buildings", "Openbare gebouwen", "Bâtiments publics"),
    "detail.who.national": ("The flag goes out on public buildings throughout Belgium. For individuals flying the flag is not compulsory, but it is welcome.",
                            "De vlag gaat uit op de openbare gebouwen in heel België. Voor particulieren is vlaggen niet verplicht, maar wel welkom.",
                            "Le drapeau est hissé sur les bâtiments publics dans toute la Belgique. Pour les particuliers, pavoiser n’est pas obligatoire, mais bienvenu."),
    "detail.who.regional": ("This day applies to the public buildings of the community or region. Choose your community in Settings.",
                            "Deze dag geldt voor de openbare gebouwen van de gemeenschap of het gewest. Je kiest je gemeenschap in Instellingen.",
                            "Ce jour concerne les bâtiments publics de la communauté ou de la région. Choisissez votre communauté dans les Réglages."),
    "detail.notify": ("Notify for %@", "Melding voor %@", "Notification pour %@"),
    "detail.share": ("Share this flag day", "Deel deze vlagdag", "Partager ce jour"),

    # Instellingen
    "settings.region": ("Community or region", "Gemeenschap of gewest", "Communauté ou région"),
    "settings.region.header": ("Your region", "Jouw regio", "Votre région"),
    "settings.region.footer": ("Determines which regional holidays you see and get notified about.",
                               "Bepaalt welke regionale feestdagen je ziet en voor welke je een melding krijgt.",
                               "Détermine les fêtes régionales que vous voyez et pour lesquelles vous êtes averti."),
    "settings.perDay": ("Notify per flag day", "Melding per vlagdag", "Notification par jour"),
    "settings.calendar": ("Calendar", "Agenda", "Agenda"),
    "settings.appearance": ("Appearance", "Weergave", "Apparence"),
    "appearance.system": ("Automatic", "Automatisch", "Automatique"),
    "appearance.light": ("Light", "Licht", "Clair"),
    "appearance.dark": ("Dark", "Donker", "Sombre"),
    "settings.privacy": ("Privacy policy", "Privacyverklaring", "Politique de confidentialité"),
    "settings.support": ("Website and support", "Website en support", "Site web et assistance"),
    "settings.review": ("Write a review", "Schrijf een beoordeling", "Écrire un avis"),
    "settings.whatsNew": ("What’s new", "Wat is nieuw", "Nouveautés"),
    "settings.donate": ("Support the developer", "Steun de ontwikkelaar", "Soutenir le développeur"),
    "settings.share": ("Share the app", "Deel de app", "Partager l’app"),
    "settings.share.message": ("Can the flag go out today? With Vlagdagen BE you always know.",
                               "Mag de vlag vandaag uit? Met Vlagdagen BE weet je het altijd.",
                               "Peut-on sortir le drapeau aujourd’hui ? Avec Vlagdagen BE, vous le savez toujours."),
    "settings.showWelcome": ("Show welcome screen", "Toon het welkomstscherm", "Afficher l’écran d’accueil"),
    "settings.disclaimer": ("Vlagdagen BE is not an app of the Belgian government. Source: Royal Decree of 5 July 1974 on flags on public buildings.",
                            "Vlagdagen BE is geen app van de Belgische overheid. Bron: KB van 5 juli 1974 betreffende de bevlagging van de openbare gebouwen.",
                            "Vlagdagen BE n’est pas une application des autorités belges. Source : AR du 5 juillet 1974 concernant le pavoisement des édifices publics."),
    "settings.notify.header": ("Notifications", "Meldingen", "Notifications"),
    "settings.notify.denied": ("Notifications are off for this app", "Meldingen staan uit voor deze app", "Les notifications sont désactivées pour cette app"),
    "settings.openSettings": ("Open Settings", "Open Instellingen", "Ouvrir Réglages"),
    "settings.notify.toggle": ("Morning notification on flag days", "Ochtendmelding op vlagdagen", "Notification le matin des jours de pavoisement"),
    "settings.notify.time": ("Time", "Tijdstip", "Heure"),
    "settings.notify.evening": ("Also the evening before (8 pm)", "Ook de avond ervoor (20:00)", "Aussi la veille (20 h)"),
    "settings.notify.test": ("Send a test notification", "Stuur een testmelding", "Envoyer une notification test"),
    "settings.notify.testSubtitle": ("Test notification", "Testmelding", "Notification test"),
    "settings.notify.footer": ("You automatically get a notification at %@ on every flag day, even when the app is closed.",
                               "Je krijgt om %@ automatisch een melding op elke vlagdag, ook als de app gesloten is.",
                               "Vous recevez automatiquement une notification à %@ chaque jour de pavoisement, même si l’app est fermée."),

    # Meldingen
    "notify.morning.title": ("🇧🇪 Fly the flag today", "🇧🇪 Vandaag mag de vlag uit", "🇧🇪 Aujourd’hui, on pavoise"),
    "notify.morning.halfmast.title": ("🇧🇪 Today: flag at half-mast", "🇧🇪 Vandaag: vlag halfstok", "🇧🇪 Aujourd’hui : drapeau en berne"),
    "notify.morning.halfmast.body": ("%@. First raise the flag to the top, then lower it by about a third of the mast.",
                                     "%@. Hijs de vlag eerst in top en laat hem dan zakken tot ongeveer een derde van de mast.",
                                     "%@. Hissez d’abord le drapeau tout en haut, puis descendez-le d’environ un tiers du mât."),
    "notify.evening.title": ("Tomorrow: %@", "Morgen: %@", "Demain : %@"),
    "notify.evening.body": ("Get your flag ready.", "Leg de vlag alvast klaar.", "Préparez déjà le drapeau."),
    "notify.evening.halfmast.body": ("Tomorrow the flag flies at half-mast.", "Morgen hangt de vlag halfstok.", "Demain, le drapeau sera en berne."),

    # Wat is nieuw
    "whatsnew.version": ("Version %@", "Versie %@", "Version %@"),
    "whatsnew.1": ("Completely rebuilt app with a new design", "Volledig vernieuwde app met een nieuw ontwerp", "Application entièrement repensée, avec un nouveau design"),
    "whatsnew.2": ("Morning notification at a time of your choice, also the evening before", "Ochtendmelding op een tijd naar keuze, ook de avond ervoor", "Notification le matin à l’heure de votre choix, aussi la veille"),
    "whatsnew.3": ("Add all flag days to your calendar with one tap", "Zet alle vlagdagen met één tik in je agenda", "Ajoutez tous les jours à votre agenda en un geste"),
    "whatsnew.4": ("Choose your community or region for the regional holidays", "Kies je gemeenschap of gewest voor de regionale feestdagen", "Choisissez votre communauté ou région pour les fêtes régionales"),
    "whatsnew.5": ("Always the official flag days, with half-mast on 17 February", "Altijd de officiële vlagdagen, met halfstok op 17 februari", "Toujours les jours officiels, avec drapeau en berne le 17 février"),
    "whatsnew.6": ("Widgets for the Home Screen and Lock Screen", "Widgets voor het beginscherm en het toegangsscherm", "Widgets pour l’écran d’accueil et l’écran verrouillé"),
    "whatsnew.7": ("Now in Dutch and French, and also on iPad", "Nu in het Nederlands en het Frans, en ook op iPad", "Désormais en néerlandais et en français, et aussi sur iPad"),

    # Welkomstscherm
    "onboarding.1.title": ("Can the flag go out today?", "Mag de vlag vandaag uit?", "Peut-on sortir le drapeau aujourd’hui ?"),
    "onboarding.1.body": ("Vlagdagen BE shows all official Belgian flag days and tells you how the flag should fly.",
                          "Vlagdagen BE toont alle officiële Belgische vlagdagen en vertelt je hoe de vlag hoort te hangen.",
                          "Vlagdagen BE affiche tous les jours de pavoisement officiels en Belgique et vous indique comment hisser le drapeau."),
    "onboarding.2.title": ("Never miss a flag day", "Mis geen enkele vlagdag", "Ne manquez aucun jour de pavoisement"),
    "onboarding.2.body": ("Get a reminder in the morning when the flag can go out. You choose the time.",
                          "Krijg ’s ochtends een seintje als de vlag uit mag. Je kiest zelf het tijdstip.",
                          "Recevez un rappel le matin quand on peut pavoiser. Vous choisissez l’heure."),
    "onboarding.3.title": ("Your community", "Jouw gemeenschap", "Votre communauté"),
    "onboarding.3.body": ("Choose which regional holidays you want to see. You can always change this later.",
                          "Kies welke regionale feestdagen je wilt zien. Je kunt dit later altijd aanpassen.",
                          "Choisissez les fêtes régionales que vous voulez voir. Vous pourrez toujours modifier ce choix."),
    "onboarding.next": ("Next", "Volgende", "Suivant"),
    "onboarding.notify": ("Turn on notifications", "Meldingen aanzetten", "Activer les notifications"),
    "onboarding.later": ("Later", "Later", "Plus tard"),
    "onboarding.start": ("Get started", "Aan de slag", "C’est parti"),

    # Widget
    "widget.question": ("FLAG TODAY?", "VLAG VANDAAG?", "DRAPEAU AUJOURD’HUI ?"),
    "widget.description": ("Can the flag go out today? And when is the next flag day?",
                           "Mag de vlag vandaag uit? En wanneer is de volgende vlagdag?",
                           "Peut-on pavoiser aujourd’hui ? Et quel est le prochain jour de pavoisement ?"),

    # Handleiding
    "guide.intro": ("Step by step: raising the flag, flying it at half-mast and several flags together.",
                    "Stap voor stap: de vlag hijsen, halfstok vlaggen en meerdere vlaggen naast elkaar.",
                    "Pas à pas : hisser le drapeau, le mettre en berne et pavoiser avec plusieurs drapeaux."),
    "guide.picker": ("Topic", "Onderwerp", "Sujet"),
    "guide.hoist.tab": ("Raise", "Hijsen", "Hisser"),
    "guide.halfmast.tab": ("Half-mast", "Halfstok", "En berne"),
    "guide.order.tab": ("Order", "Volgorde", "Ordre"),
    "guide.hoist.title": ("Raising the flag", "De vlag hijsen", "Hisser le drapeau"),
    "guide.halfmast.title": ("Flag at half-mast", "Halfstok vlaggen", "Drapeau en berne"),
    "guide.order.title": ("Several flags", "Meerdere vlaggen", "Plusieurs drapeaux"),
    "guide.hoist.1.title": ("Right side to the pole", "Juiste kant aan de mast", "Le bon côté contre le mât"),
    "guide.hoist.1.body": ("Black goes next to the pole, then yellow, then red. The stripes are vertical.",
                           "Zwart hoort aan de kant van de mast, dan geel, dan rood. De banen staan verticaal.",
                           "Le noir se place du côté du mât, puis le jaune, puis le rouge. Les bandes sont verticales."),
    "guide.hoist.2.title": ("Attach to the line", "Bevestig aan de lijn", "Fixez à la drisse"),
    "guide.hoist.2.body": ("Hook the flag firmly to the line so it cannot twist.",
                           "Haak de vlag stevig aan de lijn, zodat hij niet kan wegdraaien.",
                           "Accrochez solidement le drapeau à la drisse pour qu’il ne tourne pas."),
    "guide.hoist.3.title": ("Raise it to the top", "Hijs helemaal in top", "Hissez jusqu’en haut"),
    "guide.hoist.3.body": ("Pull the flag briskly up to the top of the pole and secure the line.",
                           "Trek de vlag vlot omhoog tot boven aan de mast en zet de lijn vast.",
                           "Hissez le drapeau d’un geste vif jusqu’en haut du mât et fixez la drisse."),
    "guide.hoist.4.title": ("Check the flag", "Controleer de vlag", "Vérifiez le drapeau"),
    "guide.hoist.4.body": ("The flag must fly freely and must not touch the ground. Take in a worn flag.",
                           "De vlag moet vrij kunnen wapperen en mag de grond niet raken. Haal een versleten vlag binnen.",
                           "Le drapeau doit flotter librement et ne pas toucher le sol. Rentrez un drapeau usé."),
    "guide.halfmast.1.title": ("First raise to the top", "Hijs eerst in top", "Hissez d’abord tout en haut"),
    "guide.halfmast.1.body": ("Always start by raising the flag all the way to the top.",
                              "Begin altijd door de vlag helemaal naar boven te hijsen.",
                              "Commencez toujours par hisser le drapeau tout en haut du mât."),
    "guide.halfmast.2.title": ("Lower it", "Laat zakken", "Descendez-le"),
    "guide.halfmast.2.body": ("Then lower the flag to about a third of the pole height, measured from the top.",
                              "Laat de vlag daarna zakken tot ongeveer een derde van de masthoogte, gemeten vanaf de top.",
                              "Descendez ensuite le drapeau d’environ un tiers de la hauteur du mât, mesuré depuis le sommet."),
    "guide.halfmast.3.title": ("Secure the line", "Zet de lijn vast", "Fixez la drisse"),
    "guide.halfmast.3.body": ("The flag stays at that height for as long as the mourning lasts.",
                              "De vlag blijft op die hoogte hangen zolang de rouw duurt.",
                              "Le drapeau reste à cette hauteur pendant toute la durée du deuil."),
    "guide.halfmast.4.title": ("Lowering: first back to the top", "Strijken: eerst weer in top", "Pour l’amener : d’abord en haut"),
    "guide.halfmast.4.body": ("Taking the flag in? First raise it to the top again, then lower it completely.",
                              "Haal je de vlag in? Hijs hem dan eerst weer in top en laat hem pas daarna helemaal zakken.",
                              "Vous rentrez le drapeau ? Hissez-le d’abord à nouveau tout en haut, puis descendez-le complètement."),
    "guide.order.1.title": ("The Belgian flag comes first", "De Belgische vlag gaat voor", "Le drapeau belge passe en premier"),
    "guide.order.1.body": ("With several flags, the Belgian flag takes the place of honour.",
                           "Hangen er meerdere vlaggen, dan krijgt de Belgische vlag de ereplaats.",
                           "Avec plusieurs drapeaux, le drapeau belge occupe la place d’honneur."),
    "guide.order.2.title": ("European flag", "Europese vlag", "Drapeau européen"),
    "guide.order.2.body": ("On most national flag days the European flag also goes out on public buildings.",
                           "Op de meeste nationale vlagdagen gaat ook de Europese vlag uit op de openbare gebouwen.",
                           "La plupart des jours de pavoisement nationaux, le drapeau européen est aussi hissé sur les bâtiments publics."),
    "guide.order.3.title": ("Community and region", "Gemeenschap en gewest", "Communauté et région"),
    "guide.order.3.body": ("On their own holiday the flags of the communities and regions go out, next to or instead of the Belgian flag.",
                           "Op hun eigen feestdag gaan de vlaggen van de gemeenschappen en gewesten uit, naast of in plaats van de Belgische vlag.",
                           "Le jour de leur fête, les drapeaux des communautés et régions sont hissés, à côté ou à la place du drapeau belge."),
    "guide.order.4.title": ("Follow local guidelines", "Volg de lokale richtlijnen", "Suivez les règles locales"),
    "guide.order.4.body": ("Municipalities and regions have their own protocol rules for the order. In doubt, ask your municipality.",
                           "Gemeenten en gewesten hebben eigen protocolregels voor de volgorde. Twijfel je, vraag het na bij je gemeente.",
                           "Communes et régions ont leurs propres règles de protocole pour l’ordre. En cas de doute, renseignez-vous auprès de votre commune."),

    # FAQ
    "faq.intro": ("Answers to the most frequently asked questions about the Belgian flag.",
                  "Antwoorden op de meestgestelde vragen over de Belgische vlag.",
                  "Réponses aux questions les plus fréquentes sur le drapeau belge."),
    "faq.1.q": ("Can I fly the flag as a private individual?", "Mag ik als particulier de vlag uithangen?", "Puis-je pavoiser en tant que particulier ?"),
    "faq.1.a": ("Yes, always. The flag days in this app are the days on which public buildings must fly the flag. For individuals it is not compulsory, but it is welcome.",
                "Ja, altijd. De vlagdagen in deze app zijn de dagen waarop de openbare gebouwen verplicht bevlagd worden. Voor particulieren is vlaggen niet verplicht, maar wel welkom.",
                "Oui, toujours. Les jours de cette app sont ceux où les bâtiments publics doivent être pavoisés. Pour les particuliers, ce n’est pas obligatoire, mais bienvenu."),
    "faq.2.q": ("What are the official rules?", "Wat is de officiële regeling?", "Quelle est la réglementation officielle ?"),
    "faq.2.a": ("The Royal Decree of 5 July 1974 on flags on public buildings, last amended in 2015. It sets the days on which the Belgian and European flags go out.",
                "Het koninklijk besluit van 5 juli 1974 betreffende de bevlagging van de openbare gebouwen, laatst gewijzigd in 2015. Het bepaalt op welke dagen de Belgische en de Europese vlag uitgaan.",
                "L’arrêté royal du 5 juillet 1974 concernant le pavoisement des édifices publics, modifié pour la dernière fois en 2015. Il fixe les jours où les drapeaux belge et européen sont hissés."),
    "faq.3.q": ("Does a flag day move when it falls on a Sunday?", "Schuift een vlagdag op als hij op zondag valt?", "Un jour de pavoisement est-il déplacé s’il tombe un dimanche ?"),
    "faq.3.a": ("No. In Belgium a flag day stays on the same date, even on a Sunday or public holiday.",
                "Nee. In België blijft een vlagdag op dezelfde datum, ook op een zondag of een feestdag.",
                "Non. En Belgique, un jour de pavoisement reste à la même date, même un dimanche ou un jour férié."),
    "faq.4.q": ("When does the flag fly at half-mast?", "Wanneer hangt de vlag halfstok?", "Quand le drapeau est-il en berne ?"),
    "faq.4.a": ("Every year on 17 February, in memory of the deceased members of the Royal Family. After a death or disaster the government can also issue a special instruction.",
                "Elk jaar op 17 februari, ter nagedachtenis van de overleden leden van de Koninklijke Familie. Bij een overlijden of een ramp kan de overheid ook een speciale instructie geven.",
                "Chaque année le 17 février, en mémoire des membres défunts de la Famille royale. Lors d’un décès ou d’une catastrophe, les autorités peuvent aussi donner une instruction spéciale."),
    "faq.5.q": ("Why does only the European flag go out on 9 May?", "Waarom gaat op 9 mei alleen de Europese vlag uit?", "Pourquoi seul le drapeau européen est-il hissé le 9 mai ?"),
    "faq.5.a": ("9 May is Europe Day. Only the European flag is compulsory then; the Belgian flag may join it.",
                "9 mei is de Dag van Europa. Dan is alleen de Europese vlag verplicht; de Belgische vlag mag erbij.",
                "Le 9 mai est la Journée de l’Europe. Seul le drapeau européen est alors obligatoire ; le drapeau belge peut l’accompagner."),
    "faq.6.q": ("What are the regional flag days?", "Wat zijn de regionale vlagdagen?", "Quels sont les jours de pavoisement régionaux ?"),
    "faq.6.a": ("The holidays of the communities and regions: 8 May (Brussels), 11 July (Flemish Community), the third Sunday of September (Wallonia), 27 September (Wallonia-Brussels Federation) and 15 November (German-speaking Community). Choose which ones you see in Settings.",
                "De feestdagen van de gemeenschappen en gewesten: 8 mei (Brussel), 11 juli (Vlaamse Gemeenschap), de derde zondag van september (Wallonië), 27 september (Federatie Wallonië-Brussel) en 15 november (Duitstalige Gemeenschap). Kies in Instellingen welke je wilt zien.",
                "Les fêtes des communautés et régions : 8 mai (Bruxelles), 11 juillet (Communauté flamande), le troisième dimanche de septembre (Wallonie), 27 septembre (Fédération Wallonie-Bruxelles) et 15 novembre (Communauté germanophone). Choisissez celles que vous voyez dans les Réglages."),
    "faq.7.q": ("How do I hang the Belgian flag correctly?", "Hoe hang ik de Belgische vlag goed op?", "Comment hisser correctement le drapeau belge ?"),
    "faq.7.a": ("The stripes are vertical: black next to the pole, then yellow and red. The official proportion is 13 by 15, but 2 by 3 is also common.",
                "De banen staan verticaal: zwart aan de kant van de mast, dan geel en rood. De officiële verhouding is 13 op 15, maar 2 op 3 komt ook veel voor.",
                "Les bandes sont verticales : le noir du côté du mât, puis le jaune et le rouge. La proportion officielle est de 13 sur 15, mais 2 sur 3 est aussi courant."),
    "faq.8.q": ("Can the flag stay out at night?", "Mag de vlag ’s nachts blijven hangen?", "Le drapeau peut-il rester dehors la nuit ?"),
    "faq.8.a": ("Preferably take the flag in at sunset or in bad weather, so it stays in good condition.",
                "Haal de vlag bij voorkeur binnen bij zonsondergang of slecht weer, zodat hij mooi blijft.",
                "Rentrez de préférence le drapeau au coucher du soleil ou par mauvais temps, pour qu’il reste en bon état."),
    "faq.9.q": ("Are there other occasions to fly the flag?", "Zijn er nog andere momenten om te vlaggen?", "Y a-t-il d’autres occasions de pavoiser ?"),
    "faq.9.a": ("Yes. For special events, such as a death in the Royal Family or a national disaster, the government can issue a special flag instruction. Municipalities also sometimes fly flags for local festivities.",
                "Ja. Bij bijzondere gebeurtenissen, zoals een overlijden in de Koninklijke Familie of een nationale ramp, kan de overheid een speciale vlaginstructie geven. Ook gemeenten bevlaggen soms bij lokale feesten.",
                "Oui. Lors d’événements particuliers, comme un décès dans la Famille royale ou une catastrophe nationale, les autorités peuvent donner une instruction spéciale. Les communes pavoisent aussi parfois lors de fêtes locales."),
}

# Vlagdagen: key → (title, short, about) × (en, nl, fr)
DAYS = {
    "queenMathilde": (
        ("Birthday of Queen Mathilde", "Verjaardag koningin Mathilde", "Anniversaire de la reine Mathilde"),
        ("Queen Mathilde", "Koningin Mathilde", "Reine Mathilde"),
        ("Queen Mathilde was born on 20 January 1973.", "Koningin Mathilde werd geboren op 20 januari 1973.", "La reine Mathilde est née le 20 janvier 1973."),
    ),
    "royalFamily": (
        ("Remembrance of the deceased members of the Royal Family", "Herdenking van de overleden leden van de Koninklijke Familie", "Commémoration des membres défunts de la Famille royale"),
        ("Royal Family", "Koninklijke Familie", "Famille royale"),
        ("King Albert I died on 17 February 1934. On this day all deceased members of the Royal Family are remembered; the flag flies at half-mast.",
         "Op 17 februari 1934 overleed koning Albert I. Op deze dag worden alle overleden leden van de Koninklijke Familie herdacht; de vlag hangt halfstok.",
         "Le roi Albert Ier est décédé le 17 février 1934. Ce jour-là, on rend hommage à tous les membres défunts de la Famille royale ; le drapeau est en berne."),
    ),
    "peacekeepers": (
        ("Tribute to Belgian soldiers killed on peace missions", "Hulde aan de Belgische militairen omgekomen tijdens vredesopdrachten", "Hommage aux militaires belges décédés lors de missions de paix"),
        ("Peace missions", "Vredesopdrachten", "Missions de paix"),
        ("On 7 April 1994 ten Belgian paratroopers were killed in Kigali, Rwanda. On this day all Belgian soldiers who died on peace and humanitarian missions since 1945 are honoured.",
         "Op 7 april 1994 kwamen in Kigali (Rwanda) tien Belgische para’s om het leven. Op deze dag worden alle Belgische militairen herdacht die sinds 1945 omkwamen tijdens vredes- en humanitaire opdrachten.",
         "Le 7 avril 1994, dix paras belges ont été tués à Kigali (Rwanda). Ce jour-là, on rend hommage à tous les militaires belges morts lors de missions de paix et humanitaires depuis 1945."),
    ),
    "kingPhilippe": (
        ("Birthday of King Philippe", "Verjaardag koning Filip", "Anniversaire du roi Philippe"),
        ("King Philippe", "Koning Filip", "Roi Philippe"),
        ("King Philippe was born on 15 April 1960. He has been King of the Belgians since 21 July 2013.",
         "Koning Filip werd geboren op 15 april 1960. Hij is sinds 21 juli 2013 Koning der Belgen.",
         "Le roi Philippe est né le 15 avril 1960. Il est roi des Belges depuis le 21 juillet 2013."),
    ),
    "labourDay": (
        ("Labour Day", "Feest van de Arbeid", "Fête du Travail"),
        ("Labour Day", "Feest van de Arbeid", "Fête du Travail"),
        ("International Workers’ Day, a public holiday in Belgium.", "De internationale dag van de arbeid, een wettelijke feestdag in België.", "La fête internationale des travailleurs, jour férié légal en Belgique."),
    ),
    "councilOfEurope": (
        ("Council of Europe Day", "Dag van de Raad van Europa", "Journée du Conseil de l’Europe"),
        ("Council of Europe", "Raad van Europa", "Conseil de l’Europe"),
        ("The Council of Europe was founded on 5 May 1949. Belgium is one of its founding members.",
         "De Raad van Europa werd opgericht op 5 mei 1949. België is een van de stichtende leden.",
         "Le Conseil de l’Europe a été fondé le 5 mai 1949. La Belgique est l’un de ses membres fondateurs."),
    ),
    "victoryDay": (
        ("Victory Day: end of the Second World War in Europe", "V-dag: einde van de Tweede Wereldoorlog in Europa", "Jour de la Victoire : fin de la Seconde Guerre mondiale en Europe"),
        ("Victory Day", "V-dag", "Jour de la Victoire"),
        ("On 8 May 1945 Germany surrendered and the Second World War ended in Europe. The Belgian flag goes out.",
         "Op 8 mei 1945 capituleerde Duitsland en eindigde de Tweede Wereldoorlog in Europa. De Belgische vlag gaat uit.",
         "Le 8 mai 1945, l’Allemagne a capitulé et la Seconde Guerre mondiale a pris fin en Europe. Le drapeau belge est hissé."),
    ),
    "europeDay": (
        ("Europe Day", "Dag van Europa", "Journée de l’Europe"),
        ("Europe Day", "Dag van Europa", "Journée de l’Europe"),
        ("On 9 May 1950 Robert Schuman presented his plan for European cooperation, the start of today’s European Union.",
         "Op 9 mei 1950 stelde Robert Schuman zijn plan voor Europese samenwerking voor, het begin van de huidige Europese Unie.",
         "Le 9 mai 1950, Robert Schuman a présenté son plan de coopération européenne, point de départ de l’Union européenne actuelle."),
    ),
    "kingAlbert": (
        ("Birthday of King Albert II", "Verjaardag koning Albert II", "Anniversaire du roi Albert II"),
        ("King Albert II", "Koning Albert II", "Roi Albert II"),
        ("King Albert II was born on 6 June 1934. He was King of the Belgians from 1993 to 2013.",
         "Koning Albert II werd geboren op 6 juni 1934. Hij was van 1993 tot 2013 Koning der Belgen.",
         "Le roi Albert II est né le 6 juin 1934. Il a été roi des Belges de 1993 à 2013."),
    ),
    "albertPaolaWedding": (
        ("Wedding anniversary of King Albert II and Queen Paola", "Huwelijksverjaardag van koning Albert II en koningin Paola", "Anniversaire de mariage du roi Albert II et de la reine Paola"),
        ("Albert & Paola", "Albert en Paola", "Albert et Paola"),
        ("King Albert II and Queen Paola married on 2 July 1959.", "Koning Albert II en koningin Paola trouwden op 2 juli 1959.", "Le roi Albert II et la reine Paola se sont mariés le 2 juillet 1959."),
    ),
    "nationalDay": (
        ("National Day", "Nationale feestdag", "Fête nationale"),
        ("National Day", "Nationale feestdag", "Fête nationale"),
        ("On 21 July 1831 Leopold I took the oath as the first King of the Belgians. The flag stays out on public buildings from 21 to 23 July.",
         "Op 21 juli 1831 legde Leopold I de eed af als eerste Koning der Belgen. De vlag blijft op de openbare gebouwen uit van 21 tot en met 23 juli.",
         "Le 21 juillet 1831, Léopold Ier a prêté serment comme premier roi des Belges. Le drapeau reste hissé sur les bâtiments publics du 21 au 23 juillet."),
    ),
    "nationalDay2": (
        ("National Day celebrations (day 2)", "Nationale feestdagen (dag 2)", "Fêtes nationales (2e jour)"),
        ("National Day (2)", "Nationale feestdag (2)", "Fête nationale (2)"),
        ("Under the Royal Decree the flag stays out on public buildings from 21 to 23 July.",
         "Volgens het koninklijk besluit blijft de vlag op de openbare gebouwen uit van 21 tot en met 23 juli.",
         "Selon l’arrêté royal, le drapeau reste hissé sur les bâtiments publics du 21 au 23 juillet."),
    ),
    "nationalDay3": (
        ("National Day celebrations (day 3)", "Nationale feestdagen (dag 3)", "Fêtes nationales (3e jour)"),
        ("National Day (3)", "Nationale feestdag (3)", "Fête nationale (3)"),
        ("Under the Royal Decree the flag stays out on public buildings from 21 to 23 July.",
         "Volgens het koninklijk besluit blijft de vlag op de openbare gebouwen uit van 21 tot en met 23 juli.",
         "Selon l’arrêté royal, le drapeau reste hissé sur les bâtiments publics du 21 au 23 juillet."),
    ),
    "queenPaola": (
        ("Birthday of Queen Paola", "Verjaardag koningin Paola", "Anniversaire de la reine Paola"),
        ("Queen Paola", "Koningin Paola", "Reine Paola"),
        ("Queen Paola was born on 11 September 1937.", "Koningin Paola werd geboren op 11 september 1937.", "La reine Paola est née le 11 septembre 1937."),
    ),
    "unitedNations": (
        ("United Nations Day", "Dag van de Verenigde Naties", "Journée des Nations unies"),
        ("United Nations", "Verenigde Naties", "Nations unies"),
        ("On 24 October 1945 the Charter of the United Nations entered into force.", "Op 24 oktober 1945 trad het Handvest van de Verenigde Naties in werking.", "Le 24 octobre 1945, la Charte des Nations unies est entrée en vigueur."),
    ),
    "armistice": (
        ("Armistice Day", "Wapenstilstand", "Armistice"),
        ("Armistice", "Wapenstilstand", "Armistice"),
        ("On 11 November 1918 the armistice ended the First World War. The Belgian flag goes out.",
         "Op 11 november 1918 maakte de wapenstilstand een einde aan de Eerste Wereldoorlog. De Belgische vlag gaat uit.",
         "Le 11 novembre 1918, l’armistice a mis fin à la Première Guerre mondiale. Le drapeau belge est hissé."),
    ),
    "kingsFeast": (
        ("King’s Feast", "Koningsfeest", "Fête du Roi"),
        ("King’s Feast", "Koningsfeest", "Fête du Roi"),
        ("The King’s Feast honours the King and the Royal Family, on the feast of Saint Leopold.",
         "Het Koningsfeest eert de Koning en de Koninklijke Familie, op het feest van Sint-Leopold.",
         "La Fête du Roi rend hommage au Roi et à la Famille royale, le jour de la Saint-Léopold."),
    ),
    "philippeMathildeWedding": (
        ("Wedding anniversary of King Philippe and Queen Mathilde", "Huwelijksverjaardag van koning Filip en koningin Mathilde", "Anniversaire de mariage du roi Philippe et de la reine Mathilde"),
        ("Philippe & Mathilde", "Filip en Mathilde", "Philippe et Mathilde"),
        ("King Philippe and Queen Mathilde married on 4 December 1999.", "Koning Filip en koningin Mathilde trouwden op 4 december 1999.", "Le roi Philippe et la reine Mathilde se sont mariés le 4 décembre 1999."),
    ),
    "brusselsDay": (
        ("Brussels-Capital Region Day", "Feest van het Brussels Hoofdstedelijk Gewest", "Fête de la Région de Bruxelles-Capitale"),
        ("Brussels Region", "Brussels Gewest", "Région bruxelloise"),
        ("The Brussels-Capital Region celebrates its holiday on 8 May. The Brussels flag goes out on the region’s buildings.",
         "Het Brussels Hoofdstedelijk Gewest viert zijn feestdag op 8 mei. Op de gebouwen van het gewest gaat de Brusselse vlag uit.",
         "La Région de Bruxelles-Capitale célèbre sa fête le 8 mai. Le drapeau bruxellois est hissé sur les bâtiments de la région."),
    ),
    "flemishCommunity": (
        ("Flemish Community Day", "Feest van de Vlaamse Gemeenschap", "Fête de la Communauté flamande"),
        ("Flemish Community", "Vlaamse Gemeenschap", "Communauté flamande"),
        ("On 11 July the Flemish Community commemorates the Battle of the Golden Spurs (1302).",
         "Op 11 juli herdenkt de Vlaamse Gemeenschap de Guldensporenslag (1302).",
         "Le 11 juillet, la Communauté flamande commémore la bataille des Éperons d’or (1302)."),
    ),
    "walloonRegion": (
        ("Walloon Region Day", "Feest van het Waals Gewest", "Fête de la Région wallonne"),
        ("Walloon Region", "Waals Gewest", "Région wallonne"),
        ("Wallonia celebrates its holiday on the third Sunday of September, in memory of the September Days of 1830.",
         "Wallonië viert zijn feestdag op de derde zondag van september, ter herinnering aan de Septemberdagen van 1830.",
         "La Wallonie célèbre sa fête le troisième dimanche de septembre, en souvenir des Journées de septembre 1830."),
    ),
    "frenchCommunity": (
        ("Wallonia-Brussels Federation Day", "Feest van de Federatie Wallonië-Brussel", "Fête de la Fédération Wallonie-Bruxelles"),
        ("Wallonia-Brussels Federation", "Federatie Wallonië-Brussel", "Fédération Wallonie-Bruxelles"),
        ("On 27 September the French-speaking Community commemorates the end of the September Days of 1830.",
         "Op 27 september herdenkt de Franse Gemeenschap het einde van de Septemberdagen van 1830.",
         "Le 27 septembre, la Communauté française commémore la fin des Journées de septembre 1830."),
    ),
    "germanCommunity": (
        ("German-speaking Community Day", "Feest van de Duitstalige Gemeenschap", "Fête de la Communauté germanophone"),
        ("German-speaking Community", "Duitstalige Gemeenschap", "Communauté germanophone"),
        ("On 15 November the German-speaking Community of Belgium celebrates its holiday.",
         "Op 15 november viert de Duitstalige Gemeenschap van België haar feestdag.",
         "Le 15 novembre, la Communauté germanophone de Belgique célèbre sa fête."),
    ),
}

INFOPLIST = {
    "CFBundleDisplayName": ("Vlagdagen BE", "Vlagdagen BE", "Vlagdagen BE"),
    "CFBundleName": ("Vlagdagen BE", "Vlagdagen BE", "Vlagdagen BE"),
    "NSCalendarsFullAccessUsageDescription": (
        "Vlagdagen BE adds the flag days to a separate calendar “Belgian Flag Days” on your device.",
        "Vlagdagen BE zet de vlagdagen in een eigen agenda „Vlagdagen België” op je toestel.",
        "Vlagdagen BE ajoute les jours de pavoisement dans un agenda dédié « Jours de pavoisement Belgique » sur votre appareil."),
    "NSCalendarsUsageDescription": (
        "Vlagdagen BE adds the flag days to a separate calendar on your device.",
        "Vlagdagen BE zet de vlagdagen in een eigen agenda op je toestel.",
        "Vlagdagen BE ajoute les jours de pavoisement dans un agenda dédié sur votre appareil."),
}

for kind, (title, short, about) in DAYS.items():
    S[f"day.{kind}.title"] = title
    S[f"day.{kind}.short"] = short
    S[f"day.{kind}.about"] = about


def catalog(table):
    strings = {}
    for key in sorted(table):
        en, nl, fr = table[key]
        strings[key] = {
            "extractionState": "manual",
            "localizations": {
                lang: {"stringUnit": {"state": "translated", "value": value}}
                for lang, value in (("en", en), ("nl", nl), ("fr", fr))
            },
        }
    return {"sourceLanguage": "en", "strings": strings, "version": "1.0"}


if __name__ == "__main__":
    base = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    for path, table in [("Shared/Localizable.xcstrings", S), ("VlagdagenBE/Resources/InfoPlist.xcstrings", INFOPLIST)]:
        with open(os.path.join(base, path), "w", encoding="utf-8") as f:
            json.dump(catalog(table), f, ensure_ascii=False, indent=2, sort_keys=False)
            f.write("\n")
    print(f"{len(S)} teksten, {len(INFOPLIST)} Info.plist-teksten")
