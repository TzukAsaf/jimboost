# Jim Boost

אפליקציית אימונים שמתאימה תוכנית למתאמן, לציוד שזמין במכון ולמצב הרפואי. ה-AI בונה את התוכנית ממחקרים שפורסמו, ומסביר כל בחירה עם ציטוט וקישור.

**שלב נוכחי:** תכנון. עוד לא נכתב קוד.

## אפיון

**[האפיון המלא ב-Google Docs](https://docs.google.com/document/d/1wOXMVHS16qAZ4988Vz-ai2y1UTVBAe2yvWaqKdsIYrc/edit)** הוא המסמך הקובע: דרישות, סיפורי משתמש, API, ארכיטקטורה, ה-AI והמסכים.

## מוקאפים

פותחים את [`mockups/index.html`](mockups/index.html) בדפדפן אחרי `git clone`. לחיצה על תמונה פותחת את המסך החי. לא צריך שרת או אינטרנט.

| תיקייה | מה יש בה |
|---|---|
| `mockups/browser/` | קוד המסכים: `signup/` הרשמה, `hifi/` שאר המוקאפים, `wf/` שרטוטים |
| `mockups/png/` | תמונה של כל מסך |
| `mockups/design-tokens.css` | צבעי העיצוב |
| `mockups/fonts/`, `mockups/icons/` | הגופן Heebo (רישיון OFL) והאייקונים |

חלק מהמסכים נפתחים במצב מסוים לפי סוף הכתובת, למשל `hifi/Exercise.html#missed`.

## טכנולוגיות

React (PWA), Node.js + Express, Socket.io, ו-PostgreSQL עם `pgvector`.

> ההתאמות לפציעות הן המלצות של AI לפי מחקרים, ולא ייעוץ רפואי.
