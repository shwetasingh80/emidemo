# EMI Locker - Complete Setup Guide

## Real EMI Locker Flow (Market Jaise)

### User Experience:
- User ko **kuch nahi karna** - bas phone use karo
- EMI band karo → Phone lock ho jaata hai
- EMI do → Admin unlock karta hai → Phone normal

---

## Setup (Ek Baar - Shop Pe)

### Step 1: Phone Prepare Karo
```bash
# Naya phone ya factory reset kiya hua phone lo
# Google account SKIP karo (setup wizard mein)
```

### Step 2: App Install Karo
```bash
cd d:\Shweta\emi_locker
flutter build apk --release
flutter install
```

### Step 3: Device Owner Set Karo (ADB se)
```bash
# Phone ko USB se connect karo
# USB Debugging ON karo (Developer Options)

adb devices
# Output: device dikhna chahiye

# Device Owner set karo
adb shell dpm set-device-owner com.emi_locker.emi_locker/.EmiDeviceAdminReceiver

# Success message:
# "Success: Device owner set to package com.emi_locker.emi_locker"
```

### Step 4: Verify Karo
```bash
adb shell dpm list-owners
# Output: com.emi_locker.emi_locker dikhna chahiye
```

**Ab Google account add kar sakte ho - device owner set ho gaya hai permanently!**

---

## Testing - Admin Dashboard Se

### 1. App Open Karo
- Home screen dikhega (device unlocked hai)
- "Admin Panel" button tap karo

### 2. Admin Dashboard
- Top right mein **QR icon** (red) - naye device ke liye provisioning QR
- Neeche device list - Lock/Unlock/Details buttons

### 3. Device Lock Test
- Kisi device pe "Lock" button tap karo
- Confirm karo
- **Phone turant lock ho jaayega:**
  - Home button kaam nahi karega
  - Back button kaam nahi karega
  - Status bar nahi khulegi
  - Sab apps suspend ho jayenge (sirf calls chalega)
  - Lock screen dikhega - sirf "EMI Bharo" aur "Call" button

### 4. Device Unlock Test
- Admin dashboard mein "Unlock" button tap karo
- Confirm karo
- **Phone unlock ho jaayega:**
  - Sab apps wapas chalu
  - Home/Back button kaam karega
  - Normal phone jaise

---

## User Side - Lock Screen

Jab device locked hai:

### Kya Dikhta Hai:
- EMI details (total, paid, due)
- Progress bar
- Due date aur amount
- "Abhi EMI Bharo" button (payment link khulta hai)
- "Finance company se baat karo" button (call karta hai)

### Kya Nahi Kar Sakte:
- ❌ Home button - kaam nahi karega
- ❌ Back button - kaam nahi karega
- ❌ Settings - nahi khul sakta
- ❌ Other apps - suspend hain
- ❌ Factory reset - nahi kar sakte (device owner protected)
- ❌ Uninstall app - nahi kar sakte

### Kya Kar Sakte:
- ✅ Calls receive/make kar sakte hain
- ✅ Emergency calls
- ✅ Payment link se EMI bhar sakte hain

---

## Reboot Test

```bash
# Phone restart karo
adb reboot

# Phone on hone ke baad:
# - Agar locked tha → wapas lock screen dikhega
# - Agar unlocked tha → normal home screen
```

User restart karke bypass nahi kar sakta!

---

## Production Deployment

### Server Setup (Backend)
Ye app ko ek backend chahiye jo:
1. Device registration handle kare
2. EMI status track kare
3. Lock/Unlock commands bheje (FCM se)
4. Payment verification kare

`lib/api.dart` mein API endpoints hain - apna server URL update karo:
```dart
static const String _baseUrl = 'https://your-server.com/api/v1';
```

### FCM Setup (Optional - Remote Lock/Unlock ke liye)
Agar admin dashboard se remotely lock/unlock karna hai:
1. Firebase project banao
2. `google-services.json` add karo
3. FCM token server pe bhejo
4. Server se push notification bhejo → device lock/unlock hoga

---

## Troubleshooting

### "Device owner nahi hai" error
```bash
# Check karo:
adb shell dpm list-owners

# Agar empty hai to:
# 1. Google account remove karo
# 2. Phir se set karo:
adb shell dpm set-device-owner com.emi_locker.emi_locker/.EmiDeviceAdminReceiver
```

### Lock kaam nahi kar raha
```bash
# Logs dekho:
adb logcat | findstr "EmiDpcManager"

# Device owner verify karo:
adb shell dumpsys device_policy | findstr "Device Owner"
```

### Apps suspend nahi ho rahe
- Device Owner set hai ya nahi check karo
- System apps suspend nahi hote (by design)
- Calls app kabhi suspend nahi hoga (essential app)

---

## Important Notes

### Security:
- Device Owner ek baar set hone ke baad user nahi hata sakta
- Factory reset bhi protected hai (wipeData permission)
- Uninstall nahi kar sakte

### User Privacy:
- Sirf lock/unlock control hai
- Koi data collect nahi hota
- Calls aur emergency services hamesha available

### Legal:
- Customer ko agreement sign karwao
- Device Owner permissions explain karo
- EMI complete hone pe `releaseDevice()` call karo

---

## Files Structure

```
android/app/src/main/kotlin/com/emi_locker/emi_locker/
├── MainActivity.kt           # Flutter ↔ Native bridge
├── EmiDpcManager.kt          # Lock/Unlock logic
├── EmiDeviceAdminReceiver.kt # Device Admin receiver
├── BootReceiver.kt           # Reboot pe lock reapply
└── EmiCheckWorker.kt         # Background EMI check

lib/
├── main.dart                 # App entry + splash
├── lock_screen.dart          # User lock screen
├── admin.dart                # Admin dashboard
├── dpc_service.dart          # Native calls
├── emi_model.dart            # EMI data model
├── api.dart                  # Server API
└── provisioning_screen.dart  # QR provisioning
```

---

## Next Steps

1. ✅ App build ho gaya - `app-debug.apk`
2. ✅ Device Owner setup karo (ADB se)
3. ✅ Admin dashboard se lock/unlock test karo
4. ⏳ Backend API banao (optional - abhi mock data se chalega)
5. ⏳ FCM setup karo (optional - remote control ke liye)

---

**Kaam kaise hota hai:**
- Admin button dabata hai → Native code call hota hai → Device lock/unlock
- User kuch nahi kar sakta - sirf EMI bharne ka option
- Reboot karne se bhi lock nahi hatega
- Real EMI locker apps jaise exact same behavior! 🎯
