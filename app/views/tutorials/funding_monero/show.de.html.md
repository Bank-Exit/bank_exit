Crowdfunding-Plattformen wie Leetchi oder GoFundMe gehören privaten Unternehmen. Sie können eine Spendenaktion, die ihnen nicht gefällt, aussetzen, Nachweise verlangen oder den Zugang zu den Geldern blockieren, und sie haben dies bereits für völlig legale Zwecke getan. Eine Monero-Spendenaktion vermeidet dieses Risiko: Spenden gehen direkt an deine Wallet, ohne dass ein Finanzvermittler sie zurückhalten kann. Dieses Tutorial zeigt dir, wie du eine mit **Kuno** erstellst, einer dedizierten Open-Source-Plattform.

<%= video_embed(
url: "https://youtube.com/embed/76vxvYrFar4",
title: "Erstelle eine UNSTAUBARE Spendenaktion in 10 Minuten mit Monero und KUNO!",
created_at: "2024-08-07"
) %>

{{toc}}

## Warum eine Monero-Spendenaktion?

Bei einer Monero-Spendenaktion ist jede Spende eine Transaktion, die direkt an deine Adresse gesendet wird. Einmal bestätigt, kann sie weder rückgängig gemacht noch blockiert werden, und kein Unternehmen hält das Geld in deinem Namen. Kuno präsentiert nur das Projekt und zeigt die erhaltenen Spenden an: Wenn die Website ausfiele, würden die bereits gesammelten Gelder in deiner Wallet bleiben, und deine Unterstützer könnten weiterhin Spenden an dieselbe Adresse senden.

Zusätzlich zu dieser Zensurresistenz hält Monero seine Transaktionen privat. Spender bleiben anonym, doch du kannst die erhaltenen Beträge und ihre Daten nachweisen, was dir ermöglicht, rechenschaftspflichtig zu bleiben, ohne jemanden zu exponieren.

## Entdecke Kuno

[Kuno](https://kuno.anne.media) hostet alle Arten von Spendenaktionen: Dokumentarfilme, künstlerische Projekte, Bürgerinitiativen, humanitäre Hilfe, Übersetzungen oder Community-Projekte. Jede Seite präsentiert das Projekt und seinen Organisator, das Finanzierungsziel, die Monero-Empfangsadresse mit ihrem QR-Code und den Spendenverlauf. Um beizutragen, muss ein Spender nur den QR-Code scannen oder die Adresse aus seiner eigenen Wallet kopieren.

Die erste Spendenaktion des Kollektivs, eingerichtet zur Unterstützung von Landwirten, ist ein gutes Beispiel. Sie sammelte mehr als 5,65 [[XMR]] von etwa dreißig Beitragenden, mehrere hundert Euro zu der Zeit. Ihre Seite detalliert, wie die Gelder verwendet werden sollen, mit Fotos, und jeder kann dort den Spendenverlauf verfolgen.

## Bereite deine Monero-Wallet vor

Kuno benötigt zwei Informationen aus deiner Wallet: deine primäre Adresse, um die Spenden zu empfangen, und deinen privaten View-Key, um sie anzuzeigen. Wenn du noch keine Wallet hast, folge zuerst dem Tutorial <%= article_link_to(Tutorial, "cakewallet-monero") %>. Idealerweise erstelle eine Wallet, die der Spendenaktion gewidmet ist, getrennt von der, die du täglich verwendest.

### Hole deine primäre Adresse

Tippe in Cake Wallet auf **Empfangen** auf dem Hauptbildschirm und kopiere deine Adresse. Stelle sicher, dass es die primäre Adresse ist, die mit `4` beginnt, und nicht eine Subadresse, die mit `8` beginnt: Kuno kann Spenden nur mit der primären Adresse verfolgen.

### Hole deinen privaten View-Key

Der private View-Key lässt dich die von einer Wallet empfangenen Zahlungen sehen, aber nicht ausgeben. Er ist es, der Kuno ermöglicht, Spenden zu erkennen und den gesammelten Betrag zu berechnen, ohne jemals deine Gelder berühren zu können.

Um ihn in Cake Wallet anzuzeigen, öffne die Einstellungen, gehe zu **Sicherheit und Backup**, wähle **Seed und Keys anzeigen** und gib deinen PIN-Code ein. Scrolle nach unten zur Zeile `Secret view key` und kopiere nur diesen Key.

> [!CAUTION]
> Teile niemals deine [[Seed|Wiederherstellungsphrase]] oder deinen privaten Spend-Key (`Secret spend key`) mit Kuno oder jemand anderem: Sie geben vollen Zugang zu deinen Geldern.

## Erstelle die Spendenaktion

Gehe zu [Kuno](https://kuno.anne.media) und klicke auf **Eine Kuno starten**. Beginne mit dem Titel, dann der Beschreibung, die dir das meiste Vertrauen der Spender einbringen wird. Erkläre, wer du bist, warum du diese Spendenaktion startest, wie das Geld verwendet wird und was du erreichen hoffe. Sage auch, wie man dich kontaktieren oder deine Identität überprüfen kann, zum Beispiel durch Verlinkung zu deiner Website oder sozialen Netzwerken, wenn du bereits eine Community hast. Bilder, Tags und Kontaktlinks vervollständigen die Seite.

Setze dann das Ziel, in Monero. Ein realistischer Betrag ist am besten: Eine erste Spendenaktion, die ihr Ziel erreicht, beruhigt Beitragende und gibt Schwung für die nächsten.

Gib schließlich deine Monero-Adresse, deinen privaten View-Key und ein Passwort ein. Die E-Mail-Adresse ist optional, aber sie wird dir ermöglichen, die Spendenaktion später zu bearbeiten und eine Benachrichtigung für jede Spende zu erhalten. Klicke auf **Starten**: Deine Spendenaktion ist online.

## Empfange und verfolge Spenden

Deine Seite zeigt jetzt den QR-Code, die Adresse, das Ziel und den Fortschritt der Spendenaktion an. Um zu spenden, öffnen deine Unterstützer ihre Monero-Wallet, scannen den QR-Code, wählen einen Betrag und senden die Transaktion. Dank des privaten View-Keys erscheint jede Spende automatisch auf der Spendenaktion.

Kuno sieht jedoch nur eingehende Zahlungen: Was du von dieser Wallet ausgibst, bleibt privat. Wenn du berichten möchtest, wie die Gelder verwendet werden, poste selbst Updates über das Projekt in der Beschreibung.

## Best Practices

Eine erfolgreiche Spendenaktion beruht auf Vertrauen. Halte deine Wiederherstellungsphrase offline, verwende eine Wallet, die der Spendenaktion gewidmet ist, erkläre klar, wie die Gelder verwendet werden, und gib Beitragenden Möglichkeiten, zu überprüfen, wer du bist. Du nimmst die Kontrolle darüber zurück, wie deine Projekte finanziert werden, ohne dass ein Vermittler sie stoppen kann.
