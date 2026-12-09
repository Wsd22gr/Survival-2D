# Survival 2D

Survival 2D to jednoosobowa gra survivalowa 2D z widokiem z boku, proceduralnie generowanym, przewijanym światem, walką, rzemiosłem i budowaniem. Świat jest podzielony na zapisywane fragmenty: podczas eksploracji nowe tereny powstają na bieżąco, a odwiedzone miejsca zachowują swój stan.

## Uruchamianie

1. Zainstaluj Godot 4.5 lub nowszy.
2. Otwórz `project.godot` w Godot albo zaimportuj ten katalog jako projekt.
3. Uruchom projekt klawiszem **F5** lub przyciskiem ▶. Otworzy się menu główne, z którego można kontynuować zapis albo rozpocząć nową grę.

Zapis gry jest przechowywany lokalnie w `user://survival_save.json`, a poprzednia poprawna wersja jest chroniona w `user://survival_save.bak`. Zapis obejmuje pozycję, zdrowie, głód i pragnienie, poziom, broń i zbroję, ekwipunek, oswojenie smoka i aktualnie używany pojazd, odkryte fragmenty świata, stan skrzyń i potworów, bossów, checkpoint oraz konstrukcje. Plik zawiera też datę zapisu i poziom; przy błędnym JSON-ie gra próbuje odzyskać dane z kopii zapasowej zamiast ją nadpisywać.

Zapis wykonuje się automatycznie co kilka sekund i po aktywacji checkpointu. W menu pauzy można również zapisać albo wczytać stan ręcznie.

## Sterowanie

| Klawisz | Działanie |
| --- | --- |
| **A / D** lub **← / →** | Ruch; podczas lotu sterowanie poziome |
| **Spacja** | Skok |
| **W / S** lub **↑ / ↓** | Wspinaj się po drabinie; podczas lotu zmieniaj wysokość |
| **J** lub **lewy przycisk myszy** | Atak wręcz; wyposażony łuk wystrzeliwuje strzałę |
| **F** | Strzał z wyposażonego łuku |
| **C** | Otwórz listę craftingu; kliknij recepturę, aby ją wytworzyć |
| **E** | Otwórz skrzynię, zapisz punkt lub użyj drabiny; w locie rozpocznij lądowanie |
| **1–8** | Wybierz przedmiot na pasku szybkiego dostępu |
| **Q** | Użyj jedzenia/mikstury, załóż zbroję lub uruchom wybrany pojazd |
| **I** | Ekwipunek |
| **C** | Rzemiosło |
| **G** | Postaw wybrany drewniany, kamienny lub omszały blok |
| **Esc** | Otwórz pauzę; w podmenu wróć poziom wyżej |

Przedmioty na pasku i w ekwipunku mają własne, rysowane ikony, a podpowiedź pokazuje pełną nazwę i ilość. Kliknięcie broni w ekwipunku od razu ją zakłada. Zbroja nie zakłada się automatycznie: kliknij jej slot, a następnie naciśnij **Q**. Kliknięcie jedzenia, mikstury lub zasobu jedynie wybiera slot; przedmioty użytkowe zużywa się klawiszem **Q**. Rzemiosło zawiera m.in. eliksir, pieczone mięso i omszały kamień, a kryształy, grzyby, jagody i starożytne monety urozmaicają łupy.

## Menu, pauza i dźwięk

Menu główne umożliwia kontynuowanie zapisu, rozpoczęcie nowej gry z potwierdzeniem oraz wyjście. **Esc** zatrzymuje świat i otwiera animowane menu pauzy: wznowienie, zapis, wczytanie, ustawienia dźwięku, sterowanie, powrót do menu lub wyjście. Powrót i wyjście wymagają potwierdzenia, a kolejne naciśnięcie **Esc** zamyka podmenu. Suwaki głośności głównej, muzyki i efektów zapisują ustawienia lokalnie. Krótkie efekty dźwiękowe towarzyszą skokowi, lądowaniu, otwieraniu skrzyni i aktywacji ogniska.

## Świat i przetrwanie

- Teren generuje się z ziarna zapisywanego z grą. Dwie warstwy parallaxowego tła przesuwają się wolniej niż kamera. Powierzchnia ma zróżnicowane wysokości, półki, kamienie, gałęzie i ławki. Dwa podziemne poziomy otrzymały skalne uskoki, szczeliny, gruz, stalaktyty, stalagmity, świecące grzyby, kryształy i kałuże z punktowym światłem.
- Biomy mają własne kolory nieba, ziemi i roślinności: łąki, las, pustynia, bagna, śnieżne pustkowia, kraina sakury i obszary wulkaniczne. Biom wpływa także na napotykane stworzenia. Krajobraz uzupełniają kamienie, powalone gałęzie i ławki, a charakterystyczne drzewa, kwiaty, kaktusy, świątynne bramy i szczeliny lawowe zmieniają się wraz z biomem.
- Skrzynie, pułapki, drzewa, potwory i ogniska są rozmieszczane proceduralnie. Pułapki zadają obrażenia przy kontakcie; ogniska zapisują punkt odrodzenia.
- Drzewa zmieniają wygląd zależnie od klimatu: rosną tu m.in. kwitnące drzewa sakury, ośnieżone sosny, bagienne konary i kaktusy. Drzewa i część stworzeń mają delikatną animację.
- Głód i pragnienie spadają wolniej niż wcześniej. Gdy jedno z nich osiągnie zero, postać traci zdrowie. Jedzenie, woda i mikstury uzupełniają odpowiednie potrzeby lub leczą.
- Ogniska-punkty kontrolne generują się co 100 kratek i aktywują automatycznie po podejściu; **E** pozostaje ręczną interakcją. Aktywacja zapisuje pozycję, robi kopię zapisu, wyświetla komunikat, animuje płomień i odtwarza krótki dźwięk. Po śmierci postać wraca do ostatniego aktywowanego punktu, również po wczytaniu gry.
- Wejścia do jaskiń są oznaczone światłem, a przy drabinach widnieją drogowskazy do powierzchni i tuneli. Naciśnij **E** i używaj **W/S** lub **↑/↓**, by przejść między powierzchnią a dwoma piętrami. Poza zasięgiem skrzyń i innych obiektów **E** działa jako awaryjny powrót na powierzchnię, więc z jaskini można wyjść bez wspinania się i bez utraty życia.
- Na powierzchni oraz w obu poziomach jaskiń proceduralnie rozmieszczane są widoczne znajdźki: drewno, kamień, zioła, jagody, wodę, żelazo, kryształy i rzadkie monety, kamienie księżycowe lub smocze łuski. Pustynia kryje owoce kaktusa, a kraina sakury jej płatki; podziemne skrzynie mogą zawierać zupę grzybową i kryształowy miecz. Podnieś je, przechodząc obok; zebrane przedmioty zapisują się i nie odradzają się po ponownym wczytaniu.
- Rzadkie podziemne kapliczki są oznaczone pulsującą runą. Aktywacja daje doświadczenie, leczenie i materiały do późniejszych ulepszeń; każdą kapliczkę można wykorzystać tylko raz.
- Poziomy zdobywa się za pokonywanie potworów. Poziom zwiększa moc i maksymalne zdrowie; broń i zbroja również wpływają na moc, obrażenia lub obronę.
- Boss pojawia się po przekroczeniu 1800 kratek od początku, a następne spotkania są rozmieszczone dalej w odstępach 2200 kratek. Zwycięstwo nie kończy gry.

## Walka, łupy i budowanie

Potwory mają własne zdrowie, moc, obrażenia i łupy, a ich wytrzymałość i siła rosną wraz z odległością od początku świata. Oprócz szlamów, goblinów, wilków, szkieletów, osiłków i samurajów można spotkać nietoperze, dziki, skorpiony, zjawy i rzadkie smoki w biomie wulkanicznym. Smok szybuje nad ziemią, macha skrzydłami, zieje ogniem i upuszcza smocze łuski. Osłab smoka do 35% zdrowia lub mniej, podejdź blisko i użyj **Q** z wybraną uprzężą, aby go oswoić; ponowne użycie uprzęży przywoła wierzchowca. Podczas lotu **A/D** steruje poziomo, **W/S** wznoszeniem i opadaniem, a **E** rozpoczyna automatyczne lądowanie na powierzchni pod postacią. Smok może latać do 300 pikseli nad terenem; postęp oswajania i lot w toku są zapisywane. Dwupłatowiec craftuje się z drewna, żelaza i skóry; po jego uruchomieniu obowiązują te same sterowania lotem. Stworzenia mają odrębne sylwetki i detale, a ich ruch, skrzydła, ogony, ataki i otrzymywanie obrażeń są animowane. Gracz ma animacje chodzenia, wspinaczki, skoku, spadania, lądowania, obrażeń i odrodzenia; kamera płynnie wyprzedza ruch i lekko reaguje na uderzenia. Jeśli postać utknie na niskiej przeszkodzie, sterowanie automatycznie próbuje bezpiecznie wejść na nią lub przeskoczyć.

Zbieraj drewno, kamień, żelazo, skórę, kryształy, kamienie księżycowe, płatki sakury, grzyby, jagody i monety, aby wytwarzać broń, zbroje, jedzenie, eliksiry oraz bloki konstrukcyjne. Katana sakury wymaga 4 żelaza, 1 skóry i 2 płatków sakury; samuraje zawsze upuszczają 1–2 płatki. Wciśnij **C**, wybierz recepturę i kliknij ją, aby wytworzyć przedmiot; lista pokazuje posiadane i brakujące składniki, a kolor ramki oznacza rzadkość. Miecze ognia, lodu, burzy, jadu i cienia różnią się obrażeniami, szybkością i zasięgiem. Ogień i jad zadają obrażenia w czasie, lód spowalnia, burza zadaje większe obrażenia, a cień dodatkowo leczy. Ich specjalne materiały wypadają z pasujących przeciwników i są znajdowane w jaskiniach; rzadkie miecze mogą też trafić się w podziemnych skrzyniach. Uprząż smoka wymaga smoczych łusek, skóry i żelaza; dwupłatowiec — drewna, żelaza i skóry. Wózek górniczy można craftować i używać pod ziemią: **Q** wsiada, **E** wysiada. Wybierz blok na pasku (klawiszem **1–8** lub kliknięciem w plecaku) i naciśnij **G**, aby postawić go przed postacią. Konstrukcje są zapisywane i odtwarzane po ponownym wczytaniu świata.

## Projekt

- Silnik: **Godot 4.5+**
- Sceny startowa i rozgrywki: `MainMenu.tscn`, `World.tscn`
- Generowanie terenu, fragmenty świata, biomy i zapis: `scripts/Game.gd`, `scripts/World.gd`, `scripts/Chunk.gd`
- Gracz, przeciwnicy, skrzynie, pułapki i budowanie: skrypty w katalogu `scripts/`
- Testy ekwipunku, ikon, zapisu, pauzy, checkpointów, ruchu i drabin: `tests/InventoryTest.gd`, `tests/MovementTest.gd`

Uruchom testy z katalogu projektu poleceniami:

```sh
godot --headless --path . --script res://tests/InventoryTest.gd
godot --headless --path . --script res://tests/MovementTest.gd
```
