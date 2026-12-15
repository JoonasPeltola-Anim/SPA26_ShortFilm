# Visa bara din grupps mapp (Mac)

Projektet har en mapp för varje grupp. Det här gör att din dator bara visar och
laddar ner **din egen grupps mapp**. De andra gruppernas arbete finns kvar på
GitHub. Du tar inte bort något för någon annan.

Du behöver bara göra det här **en gång**.

## Innan du börjar

- **Stäng Unreal Engine** (Unreal Editor → Quit, eller Cmd+Q).
- Se till att du har **pullat** den senaste versionen av projektet
  (GitHub Desktop: **Fetch origin**, sedan **Pull origin**).
- Ha koll på ditt **gruppnummer**, till exempel `3`.

## Steg 1: Hitta filen

1. Öppna projektmappen i **Finder**. Det är mappen där
   `SPA26_ShortFilm.uproject` ligger.
2. Leta upp filen **`SetupGroup.command`** i samma mapp.

## Steg 2: Kör den

1. **Dubbelklicka** på `SetupGroup.command`. Ett Terminal-fönster öppnas.
2. Skriv ditt **gruppnummer** och tryck på **Retur**.
3. Vänta tills det står **"You're set up as Group …"**.
4. Tryck på **Retur** för att stänga fönstret.

Klart! Öppna Unreal igen. Nu ska du bara se din egen grupps mapp i
`Content/02_StudentWork`.

## Om den ställer en fråga

**"Delete the other groups' folders from this computer? (Y/N)"**

Det betyder att några av de andra gruppernas mappar inte gick att dölja, oftast
för att du av misstag har öppnat eller sparat något i dem.

- Titta på listan med filer som visas. Är någon av dem **ditt eget arbete**?
  - **Nej** → skriv `Y` och tryck på **Retur**.
  - **Ja** → skriv `N`, flytta ditt arbete till **din egen grupps mapp** och kör
    `SetupGroup.command` igen.

## Om något går fel

**"SetupGroup.command can't be opened" eller "Permission denied"**
Öppna **Terminal** (Cmd+Mellanslag, skriv `Terminal`, tryck på Retur). Skriv
`cd ` (med ett mellanslag efter), dra in projektmappen i Terminal-fönstret och
tryck på Retur. Skriv sedan det här och tryck på Retur:

```
bash SetupGroup.command
```

**Ett fönster vill installera "Command Line Developer Tools"**
Klicka på **Install** och vänta tills det är klart (det kan ta några minuter).
Kör sedan `SetupGroup.command` igen.

**"Unreal Editor is running"**
Spara ditt arbete, stäng Unreal och kör den igen.

**"There is no folder for Group …"**
Du skrev fel nummer. Den visar vilka grupper som finns. Kör den igen.

**GitHub Desktop visar massor av borttagna filer från andra grupper**
Committa **inte**! Högerklicka på listan och välj **Discard All Changes**, och
kör sedan `SetupGroup.command` igen. Fråga din lärare om det händer igen.

## Vill du se alla grupper igen?

Kör `SetupGroup.command` och skriv `FULL` i stället för ett gruppnummer.

## Bra att veta

- Spara och committa bara arbete **i din egen grupps mapp**.
- Använd inte assets från andra gruppers mappar i din level. De finns inte hos
  dig.
