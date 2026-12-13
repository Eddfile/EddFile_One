# EDDFILE ONE

EDDFILE ONE reunește într-un singur punct de intrare cele nouă aplicații Eddfile. Interfața principală oferă navigare comună, iar fiecare proiect este păstrat ca modul separat în directorul `modules/`.

## Aplicații incluse

| Modul | Director |
|---|---|
| ADMINISTRA | `modules/administra/` |
| TRENDING-FLASH | `modules/trending/` |
| ROMÂNIA ÎN TRAFIC | `modules/trafic/` |
| AEYA MANAGEMENT | `modules/aeya/` |
| JOBPILOT ROMÂNIA | `modules/jobpilot/` |
| ROMÂNIA ÎN CIFRE | `modules/cifre/` |
| FILME | `modules/filme/` |
| TOALETE | `modules/toalete/` |
| RECICLARE | `modules/reciclare/` |

## Publicare pe GitHub Pages

1. În repository, deschide **Settings → Pages**.
2. La **Build and deployment**, selectează **Deploy from a branch**.
3. Alege ramura **main** și folderul **/(root)**, apoi apasă **Save**.
4. După finalizarea publicării, aplicația va fi disponibilă la:

   https://eddfile.github.io/EddFile_One/

## Note importante

- Această versiune inițială este un hub static: aplicațiile originale sunt încărcate în iframe-uri locale, fără a le rescrie logica.
- Repository-urile originale nu au fost modificate.
- Datele salvate de aplicații în `localStorage` rămân locale browserului/dispozitivului. Nu există sincronizare cloud automată.
- GitHub Pages nu oferă un backend, autentificare sau stocare privată. Pentru sincronizare între dispozitive, conturi și date comerciale reale este necesar un backend securizat.
- Unele funcții depind de servicii externe, RSS, API-uri sau permisiuni ale browserului; disponibilitatea lor poate varia.
- JobPilot este marcat în proiectul original ca prototip cu date demonstrative și stocare locală.
- Nu introduce chei API, parole sau date sensibile în fișierele publice. Cheile care trebuie păstrate se gestionează într-un backend, nu în HTML/JavaScript public.
- Pentru datele existente în browser, fă backup din fiecare aplicație înainte de migrare, curățarea datelor browserului sau schimbarea domeniului.

## Structură

```
index.html
modules/
  administra/index.html
  trending/index.html
  trending/versiunea-2.html
  trafic/index.html
  aeya/index.html
  jobpilot/index.html
  jobpilot/schema.sql
  cifre/index.html
  filme/index.html
  toalete/index.html
  reciclare/index.html
```
