# Hulk Fitness - Dokumentatsioon

## 1. Arhitektuuri diagramm
Äpp järgib Clean Architecture põhimõtteid, kus UI ja andmevahetus on eraldatud.

[Kasutaja] <--> [Flutter UI (Screens)] <--> [Provider (State Management)] <--> [Firebase Service] <--> [Firebase Cloud Firestore / Auth]

- **Screens:** Login, Workout List, Workout Detail.
- **State:** Provider pakub FirebaseService'i kogu äpile.
- **Data:** Firebase Firestore tegeleb reaalajas sünkroniseerimisega ja offline-vahemäluga.

## 2. Andmemudel (Data Model)
Kasutame NoSQL struktuuri Cloud Firestore'is.

**Collection: `workouts`**
- `name`: String (Trenni pealkiri)
- `userId`: String (Omaniku Firebase UID - turvalisuse tagamiseks)
- `timestamp`: FieldValue (Serveri kellaaeg conflict resolutioni jaoks)

## 3. Tehniline väljakutse: Async Gaps
Üks peamisi väljakutseid oli Flutteri linteri hoiatus "Don't use BuildContexts across async gaps". 
**Probleem:** Kui kasutaja vajutab sisselogimise nuppu ja ootab vastust Firebase'ist, võib ta vahepeal äpist lahkuda. Kui äpp üritab seejärel näidata SnackBar'i kasutades vana Contexti, võib äpp kokku joosta.
**Lahendus:** Lisasime kontrolli `if (!context.mounted) return;` pärast igat asünkroonset `await` kutset, mis tagab, et UI-d muudetakse ainult siis, kui ekraan on veel aktiivne. See täidab nõude "App must not crash during common usage".