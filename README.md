# MYOFFICE AI

**Personal Virtual Office - AI yordamchi platformasi**

## Texnologiyalar
- **Mobil:** Flutter
- **Backend:** NestJS
- **Baza:** PostgreSQL + Prisma
- **AI:** OpenAI GPT-4o

## Ishga tushirish

### 1. Baza (Docker)
```bash
docker compose up -d
```

### 2. Backend
```bash
cd apps/api
cp .env.example .env        # keyin .env ichiga OPENAI_API_KEY ni yozing
npm install
npx prisma db push
npm run start:dev
```
Tekshirish: http://localhost:3000/health

### 3. Flutter
Android/iOS papkalari repoda yo'q, ularni bir marta yarating:
```bash
cd apps/mobile
flutter create --project-name myoffice_mobile --org com.myoffice --platforms=android,ios .
git checkout -- pubspec.yaml lib test   # flutter create ustiga yozib yuborgan bo'lsa qaytarish
flutter pub get
```
Keyin `android/app/src/main/AndroidManifest.xml` ichida `<application` oldiga INTERNET ruxsatini qo'shing va `<application` ga `android:usesCleartextTraffic="true"` yozing:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<application android:usesCleartextTraffic="true" ...>
```
Ishga tushirish:
```bash
flutter run
```
Android emulyatorda API manzili `http://10.0.2.2:3000`. Haqiqiy telefonda:
```bash
flutter run --dart-define=API_URL=http://KOMPYUTER_IP:3000
```

## Eslatma
- `.env` fayli GitHub'ga yuklanmaydi. Kalitni hech qachon kodga yozmang.
- Hozircha login yo'q: har bir qurilma o'zining tasodifiy `userId` sini yaratadi.
