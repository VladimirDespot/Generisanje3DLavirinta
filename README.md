# 3D Lavirint u Haskellu

Generisanje i rješavanje **trodimenzionalnih lavirinta** (više nivoa povezanih stepenicama) napisano u čistom funkcionalnom stilu u jeziku Haskell. Program nasumično generiše lavirint, bira slučajnu ciljnu ćeliju i pronalazi najkraći put do nje, a sve prikazuje u terminalu.

## Mogućnosti

- Generisanje savršenog lavirinta proizvoljnih dimenzija (širina × visina × broj nivoa)
- Prolazi između nivoa (gore / dole), uz podesivu vjerovatnoću vertikalnog kretanja
- Pronalaženje najkraćeg puta između dvije ćelije pretragom u širinu (BFS)
- Ispis lavirinta i rješenja po nivoima u terminalu, sa legendom

## Struktura projekta

| Fajl | Opis |
|------|------|
| `main.hs` | Ulazna tačka: generiše lavirint, bira slučajan cilj, rješava ga i ispisuje rezultat |
| `GenerisanjeLavirinta.hs` | Modul za generisanje lavirinta, osnovni tipovi (`Celija`, `Lavirint`, `Dimenzije`) i ispis |
| `RjesavanjeLavirinta.hs` | Modul za pronalaženje puta (BFS) i ispis rješenja |

## Kako radi

### Predstavljanje lavirinta

Lavirint je predstavljen kao **skup slobodnih ćelija** (`Data.Set`), gdje je svaka ćelija trojka koordinata `(x, y, z)`.

- Ćelije sa **neparnim** koordinatama su uvijek prohodne.
- Ćelije sa **parnim** koordinatama su zid ili prolaz, zavisno od toga da li je između dvije prohodne ćelije probijen zid.
- Nivoi se nalaze na parnim vrijednostima `z`, a ćelije na neparnim vrijednostima `z` služe kao veze (stepenice) između susjednih nivoa.

### Generisanje

Lavirint se generiše algoritmom **nasumične pretrage u dubinu (recursive backtracker)**, implementiranim rekurzivno sa eksplicitnim stekom:

1. Počinje se od ćelije `(1, 1, 0)`.
2. U svakom koraku se bira nasumični neposjećeni susjed na udaljenosti 2 i probija se zid između njih.
3. Sa vjerovatnoćom od 30 % u obzir se uzimaju i vertikalni susjedi (prelazak na drugi nivo).
4. Kada ćelija nema neposjećenih susjeda, algoritam se vraća unazad (backtracking).

Rezultat je lavirint u kojem između svake dvije ćelije postoji tačno jedan put.

### Rješavanje

`rijesiLavirint` koristi **BFS (pretraga u širinu)** sa mapom roditelja za rekonstrukciju puta, pa je pronađeni put uvijek najkraći. Funkcija vraća `Maybe [Celija]`, odnosno `Nothing` ako put ne postoji ili ako početna ili ciljna ćelija nisu u lavirintu.

## Podešavanje

Dimenzije lavirinta se mijenjaju u `main.hs`:

```haskell
let dimenzije = (91, 11, 3)   -- (širina, visina, broj nivoa)
```

Početna ćelija se zadaje u istom fajlu (`start = (1,1,0)`), a krajnja se bira nasumično pomoću `nasumicnaCelija`.

## Legenda ispisa

**Lavirint**

| Znak | Značenje |
|------|----------|
| `▓` | zid |
| ` ` (razmak) | prohodna ćelija |
| `U` | prolaz prema gore |
| `D` | prolaz prema dole |
| `B` | prolazi i prema gore i prema dole |

**Rješenje**

| Znak | Značenje |
|------|----------|
| `S` | početak |
| `K` | kraj |
| `.` | put |
| `^` / `v` | put mijenja nivo (gore / dole) |
| `\|` | put prolazi kroz oba smjera |
| `B` / `U` / `D` | veze koje nisu dio puta |

## Korištene tehnologije i koncepti

- Haskell, `Data.Set`, `Data.Map`, `System.Random`
- Čiste funkcije i rekurzija, uz `IO` samo za slučajnost i ispis
- Algoritmi: nasumični DFS (generisanje), BFS (najkraći put)
