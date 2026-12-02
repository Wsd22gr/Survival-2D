# Survival 2D

Survival 2D to jednoosobowa gra survivalowa 2D z widokiem z boku, proceduralnie generowanym, przewijanym światem, walką, rzemiosłem i budowaniem. Świat jest podzielony na zapisywane fragmenty: podczas eksploracji nowe tereny powstają na bieżąco, a odwiedzone miejsca zachowują swój stan.

## Uruchamianie

1. Zainstaluj Godot 4.5 lub nowszy.
2. Otwórz `project.godot` w Godot albo zaimportuj ten katalog jako projekt.
3. Uruchom projekt klawiszem **F6/F5** lub przyciskiem ▶ w edytorze.

Zapis gry jest przechowywany lokalnie w `user://survival_save.json`. Postać, ekwipunek, potrzeby, odwiedzone fragmenty świata, pokonani bossowie, punkty kontrolne i własne konstrukcje są zachowywane między uruchomieniami.

## Sterowanie

| Klawisz | Działanie |
| --- | --- |
| **A / D** lub **← / →** | Ruch |
| **Spacja** | Skok |
| **W / S** lub **↑ / ↓** | Wspinaj się w górę lub w dół po drabinie |
| **J** lub **lewy przycisk myszy** | Atak wręcz; wyposażony łuk wystrzeliwuje strzałę |
| **F** | Strzał z wyposażonego łuku |
| **E** | Otwórz skrzynię, zapisz punkt kontrolny lub wejdź na drabinę |
| **1–8** | Wybierz przedmiot na pasku szybkiego dostępu |
| **Q** | Użyj wybranego jedzenia/mikstury albo załóż wybraną zbroję |
| **I** | Ekwipunek |
| **C** | Rzemiosło |
| **G** | Postaw wybrany drewniany lub kamienny blok |

Kliknięcie broni w ekwipunku od razu ją zakłada. Zbroja nie zakłada się automatycznie: kliknij jej slot, a następnie naciśnij **Q**. Kliknięcie jedzenia, mikstury lub zasobu jedynie wybiera slot; przedmioty użytkowe zużywa się klawiszem **Q**. Przepisy rzemieślnicze w panelu **C** pokazują wymagane składniki i są nieaktywne, gdy brakuje materiałów albo miejsca w plecaku.

## Świat i przetrwanie

- Teren generuje się z ziarna zapisywanego z grą. Powierzchnia ma zróżnicowane wysokości i dwie skakalne półki. Co pewien dystans można znaleźć zejście do dwóch podziemnych poziomów z tunelami, stalaktytami, kryształami, własnymi półkami, skrzyniami i potworami.
- Biomy mają własne kolory nieba, ziemi i roślinności: łąki, las, pustynia, bagna, śnieżne pustkowia, kraina sakury i obszary wulkaniczne. Biom wpływa także na napotykane stworzenia. Krajobraz uzupełniają kamienie, powalone gałęzie i ławki, a charakterystyczne drzewa, kwiaty, kaktusy, świątynne bramy i szczeliny lawowe zmieniają się wraz z biomem.
- Skrzynie, pułapki, drzewa, potwory i ogniska są rozmieszczane proceduralnie. Pułapki zadają obrażenia przy kontakcie; ogniska zapisują punkt odrodzenia.
- Drzewa zmieniają wygląd zależnie od klimatu: rosną tu m.in. kwitnące drzewa sakury, ośnieżone sosny, bagienne konary i kaktusy. Drzewa i część stworzeń mają delikatną animację.
- Głód i pragnienie spadają wolniej niż wcześniej. Gdy jedno z nich osiągnie zero, postać traci zdrowie. Jedzenie, woda i mikstury uzupełniają odpowiednie potrzeby lub leczą.
- Ogniska-punkty kontrolne generują się co 100 kratek. Naciśnij przy nich **E**, aby ustawić miejsce odrodzenia; po utracie całego zdrowia postać wraca do ostatniego zapisanego ogniska. Odrodzenie przywraca część zdrowia i minimum jedzenia oraz wody.
- Wejścia do jaskiń są oznaczone światłem przy powierzchni. Naciśnij **E** przy drabinie, a następnie używaj **W/S** lub **↑/↓**, by przejść między powierzchnią a dwoma piętrami tuneli.
- Poziomy zdobywa się za pokonywanie potworów. Poziom zwiększa moc i maksymalne zdrowie; broń i zbroja również wpływają na moc, obrażenia lub obronę.
- Boss pojawia się po przekroczeniu 1800 kratek od początku, a następne spotkania są rozmieszczone dalej w odstępach 2200 kratek. Zwycięstwo nie kończy gry.

## Walka, łupy i budowanie

Potwory mają własne zdrowie, moc, obrażenia i łupy. Oprócz szlamów, goblinów, wilków, szkieletów, osiłków i samurajów można spotkać nietoperze, dziki, skorpiony, zjawy i rzadkie smoki w biomie wulkanicznym. Smok szybuje nad ziemią, macha skrzydłami, zieje ogniem i upuszcza smocze łuski. Stworzenia mają odrębne sylwetki i detale, a ich ruch, machanie skrzydłami lub ogonem, ataki i otrzymywanie obrażeń są animowane. W tunelach czekają osobne spotkania i łupy.

Zbieraj drewno, kamień, żelazo, skórę, jedzenie i zioła, aby wytwarzać broń, zbroje, mikstury oraz bloki konstrukcyjne. Wybierz blok na pasku (klawiszem **1–8** lub kliknięciem w plecaku) i naciśnij **G**, aby postawić go przed postacią. Konstrukcje są zapisywane i odtwarzane po ponownym wczytaniu fragmentu świata.

## Projekt

- Silnik: **Godot 4.5+**
- Główna scena: `World.tscn`
- Generowanie terenu, fragmenty świata, biomy i zapis: `scripts/Game.gd`, `scripts/World.gd`, `scripts/Chunk.gd`
- Gracz, przeciwnicy, skrzynie, pułapki i budowanie: skrypty w katalogu `scripts/`
- Testy mechaniki ekwipunku, ruchu i drabin: `tests/InventoryTest.gd`, `tests/MovementTest.gd`

Uruchom testy z katalogu projektu poleceniami:

```sh
godot --headless --path . --script res://tests/InventoryTest.gd
godot --headless --path . --script res://tests/MovementTest.gd
```
