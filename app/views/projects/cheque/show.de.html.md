Jemandem, der keine Wallet hat, ein wenig Monero, Bitcoin oder June zu geben, wird soon zu einer Computerlektion. Unser [Scheck-Generator](https://monero-map.org/cheque) umgeht das Problem: Du druckst einen Papierscheck, steckst ihn in einen Umschlag, und die Person löst ihn ein, wann immer sie bereit ist, indem sie einen QR-Code scannt. Dieser Artikel erklärt, wie man einen vorbereitet, wie man ihn einlöst und welche Vorsichtsmaßnahmen zu treffen sind.

<p class="text-center"><%= link_to "Einen Scheck erstellen", "https://monero-map.org/cheque", class: "btn btn-primary btn-lg" %></p>

{{toc}}

## Eine auf Papier gedruckte Wallet

Das Wort "Scheck" beschreibt das Objekt gut, aber nicht, wie es funktioniert. Ein Bankscheck ist ein Versprechen: Die Bank wird das Geld später von deinem Konto abbuchen. Hier ist das Geld bereits da. Jeder Scheck ist eine brandneue [[Wallet|Wallet]] (Monero, Bitcoin oder June), an die du den Betrag sendest, bevor du ihn verschenkst.

Der rechts gedruckte QR-Code enthält die [[Seed|Wiederherstellungsphrase]] dieser Wallet. Die Wörter sind auch darunter geschrieben, falls der Code unlesbar wird. Links stehen der Betrag, das Erstellungsdatum und eine "eingelöst am"-Zeile zum Ausfüllen. Der Text auf dem Scheck ist auf Französisch.

<figure>
  <%= image_tag @record.figure, alt: "Drei Papierschecks auf einem Tisch: Monero, Bitcoin und June" %>

  <figcaption class="text-xs text-center italic mt-2">
    Illustration mit Dummy-Codes.
  </figcaption>
</figure>

## Einen Scheck vorbereiten

Wähle auf der Generator-Seite ein Design: Frankreich, die Schweiz, Armenien, die Vereinigten Staaten und Mexiko haben jeweils ihres, und Frankreich hat mehrere regionale Versionen. Wähle dann die Währung (Monero, Bitcoin oder June) und gib den Betrag ein, in dieser Währung oder in Euro. Die Umrechnung verwendet den aktuellen Kurs.

Klicke auf "Générer les chèques" und sende dann den Betrag von deiner eigenen Wallet. Um ohne Ausgaben zu üben, kannst du leere Test-Schecks erstellen. Es bleibt nur noch, die Seite auf ein gewöhnliches A4-Blatt zu drucken und auszuschneiden.

Dieses Video, auf Französisch, zeigt den ganzen Prozess:

<%= video_embed(
url: "https://www.youtube.com/embed/mK3AaPkwxSk",
title: "CRYPTO-SCHECK MONERO - Beschleunigung der Adoption, greifbar und ohne Telefon #MoneroCheque",
created_at: "2024-10-26"
) %>

## Ihn einlösen

Die Person, die den Scheck erhält, installiert eine Wallet für die Währung des Schecks auf ihrem Telefon und stellt dann die Wallet des Schecks mit dem QR-Code oder den gedruckten Wörtern wieder her. Der Betrag erscheint, sobald die Wallet synchronisiert wurde.

Rate ihr, die Gelder sofort in eine Wallet zu verschieben, die sie selbst erstellt hat. Solange das Geld in der Wallet des Schecks bleibt, kann jeder, der die Wörter gesehen hat, es ausgeben. Um ihre eigene zu erstellen: <%= article_link_to(Tutorial, "cakewallet-monero") %> (für Monero) und <%= article_link_to(Tutorial, "crash-course") %> (für Bitcoin).

> [!WARNING]
> Behandle einen Scheck wie einen Geldschein: Wer ihn hält oder ein Foto von ihm gemacht hat, kann ihn einlösen. Veröffentliche ihn niemals online oder sende ihn über eine Messaging-App.

## Wann man ihn verwendet

Der Scheck eignet sich für kleine Beträge und erste Male: einen Geburtstag, einen Einführungsworkshop, ein Dankeschön an einen Freiwilligen. Es gibt etwas zum Anfassen, und der technische Teil kann bis morgen warten.

Für eine tägliche Zahlung zwischen zwei Personen, die bereits Wallets haben, fügt er nichts hinzu. Eine direkte Überweisung ist schneller und sicherer.

## Woher die Idee kommt

Wir haben das Prinzip nicht erfunden. Wir haben es von den G-Schecks geliehen, den Papierschecks mit QR-Codes, die von der [[G1|June]]-Community gemacht wurden, und an Monero und Bitcoin angepasst.

Er schafft auch kein Geld oder Geldscheine. Der Scheck trägt einfach Geld, das bereits existiert.

## Nützliche Links

- [Der Scheck-Generator](https://monero-map.org/cheque)
- [Die Video-Demonstration](https://www.youtube.com/watch?v=mK3AaPkwxSk)
