Ein Verein muss sein nächstes Projekt wählen, die Eigentümer eines Gebäudes sind zwischen zwei Angeboten hin- und hergerissen, ein Team möchte das Datum seiner nächsten Sitzung festlegen. Menschen stimmen oft durch Handzeichen ab, vor allen, oder mit einer Online-Umfrage, ohne zu wissen, was sie aufzeichnet. Mit [Vox Populi](https://vote.libre-market.com), dem Abstimmungswerkzeug von Bank-Exit, kannst du eine anonyme Abstimmung organisieren, an der jeder von seinem Telefon aus teilnimmt, ohne ein Konto zu erstellen. Dieser Artikel behandelt, wie es funktioniert, was es garantiert und wann eine Pappwahlurne immer noch die bessere Wahl ist.

<p class="text-center"><%= link_to "Vox Populi öffnen", "https://vote.libre-market.com", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Im Raum oder aus der Ferne

Bei einer Sitzung projiziert der Organisator die Frage auf einen Bildschirm. Die Teilnehmer scannen einen QR-Code, stimmen auf ihrem Telefon ab, und die Ergebnisse erscheinen live. Es gibt keine App zu installieren.

Aus der Ferne reicht ein Link. Jeder stimmt ab, wann er kann, bis die Abstimmung geschlossen wird. Das funktioniert gut für tägliche Angelegenheiten, wenn alle zusammenzubringen zu viel wäre.

Wir haben es für Vereine, Miteigentumsgemeinschaften, lokale Räte, Genossenschaften, Gewerkschaften und Schulen entwickelt, aber nichts hindert dich daran, es zu verwenden, um ein Restaurant auszuwählen.

<%= image_tag @record.figure, alt: "Ein Tablet zeigt die Live-Ergebnisse einer Abstimmung, neben den Telefonen von zwei Teilnehmern" %>

## Eine Abstimmung organisieren

Nur der Organisator braucht ein Konto. Ein Spitzname, eine E-Mail-Adresse und ein Passwort reichen. Er schreibt die Frage, wählt die Abstimmungsmethode und teilt dann den Link oder den QR-Code. Um zu kontrollieren, wer teilnimmt, kann er Einladungscodes austeilen, die nur einmal funktionieren.

Wenn die Abstimmung geschlossen wird, erstellt Vox Populi einen Bericht zusammen mit seinem [[Hash|Fingerabdruck]]. Wenn jemand das Dokument später ändert, stimmt der Fingerabdruck nicht mehr überein.

## Die richtige Abstimmungsweise wählen

Wie Stimmen gezählt werden, ändert manchmal das Ergebnis. Vox Populi bietet daher vier Methoden:

- **Mehrheitsabstimmung** ist die bekannteste: eine Person, eine Wahl.
- **Zustimmungsabstimmung** lässt dich jede Option ankreuzen, die dir passt. Sie ist praktisch, um sich auf ein Datum zu einigen.
- **Mehrheitsurteil** bedeutet, jedem Vorschlag eine Note zu geben.
- **Punkteabstimmung** bedeutet, jedem Vorschlag Punkte zu geben.

Die letzten beiden helfen, den Vorschlag zu finden, der den meisten Menschen passt, wenn die Meinungen geteilt sind.

In jedem Fall werden leere Stimmen separat gezählt.

## Wie Anonymität geschützt wird

Eine Online-Abstimmung muss einen Widerspruch auflösen: zu überprüfen, dass du stimmberechtigt bist, ohne zu wissen, wie du abgestimmt hast. Vox Populi verwendet dazu blinde Signaturen. Stell dir einen Umschlag vor, der mit Kohlepapier ausgekleidet ist: Er wird gestempelt, ohne geöffnet zu werden, und der Stempel druckt sich auf den Stimmzettel durch. Der Server validiert deinen Stimmzettel auf die gleiche Weise, ohne ihn mit dir verknüpfen zu können. Die Technik folgt einem öffentlichen Standard, [RFC 9474](https://www.rfc-editor.org/rfc/rfc9474).

Wir zeichnen auch keine [[IP]]-Adressen auf, und die Website verwendet keine Tracker.

## Offener Code

Der [Quellcode](https://gitlab.com/bank_exit/vox-populi) ist öffentlich, unter der freien AGPL-3.0-Lizenz. Eine Organisation, die von niemandem abhängen möchte, kann [[Self-hosting|Vox Populi auf ihrem eigenen Server installieren]].

Der Dienst ist kostenlos und wird durch Spenden in Kryptowährung finanziert. Die Anzahl der verfügbaren Plätze ist jedoch begrenzt.

## Was man vor der Verwendung wissen sollte

Vox Populi ist immer noch eine Testversion. Bei einer Abstimmung, die für jeden mit dem Link offen ist, garantiert nichts bisher, dass eine Person nur einmal abstimmt. Wenn dir das wichtig ist, verwende die Einladungscodes. Ein öffentliches Register der Stimmzettel, das jedem ermöglichen würde, die Stimmen nachzuzählen, ist geplant, aber noch nicht verfügbar.

> [!WARNING]
> Für eine entscheidende Entscheidung empfehlen wir selbst eine physische Wahlurne und eine Zählung von Hand.

## Weiter gehen

Der beste Weg zu beginnen ist mit einer Abstimmung, bei der nichts auf dem Spiel steht, wie wo man die nächste Mahlzeit einnimmt. Du wirst soon sehen, ob das Werkzeug zu deiner Gruppe passt, und dein Feedback wird uns helfen, während das Projekt getestet wird.

## Nützliche Links

- [Vox Populi](https://vote.libre-market.com)
- [Die Prinzipien des Projekts](https://vote.libre-market.com/principes)
- [Für wen ist es?](https://vote.libre-market.com/pour-qui)
- [Unterstütze das Projekt](https://vote.libre-market.com/soutenir)
- [Quellcode](https://gitlab.com/bank_exit/vox-populi)
