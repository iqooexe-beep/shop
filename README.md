# দোকানের হিসাব — Bengali Shop Hisab

Flutter/Dart ভিত্তিক বাংলা দোকান হিসাব অ্যাপ। গ্রাহক, এলাকা, বাকিতে বিক্রি, জমা ও লেনদেনের হিসাব SQLite-এ সংরক্ষণ করে।

## Android APK তৈরি (শুধু GitHub Actions)

1. ZIP extract করে GitHub repository-তে সব ফাইল upload/commit করুন।
2. GitHub → Actions → **Build Bengali Shop Hisab APK** খুলুন।
3. **Run workflow** চাপুন অথবা `main`/`master` branch-এ push করুন।
4. সফল হলে workflow artifact `dokaner-hisab-release-apk` download করুন।

Workflow Android platform files তৈরি করে; আলাদা PC-তে Android Studio setup দরকার নেই।

## হিসাবের নিয়ম

- প্রাথমিক বাকি + বাকিতে বিক্রি − জমা = বর্তমান বাকি।
- জমা বর্তমান বকির বেশি হলে সংরক্ষণ বন্ধ হবে।
- লেনদেন SQLite database transaction-এর মধ্যে লেখা হয়।
- লেনদেন থাকা গ্রাহককে সরাসরি delete করা যায় না; এতে ইতিহাস অক্ষত থাকে।
- এলাকা delete করলে গ্রাহকের area reference স্বয়ংক্রিয়ভাবে null হয়।

## গুরুত্বপূর্ণ

এই ZIP হলো নতুন, স্বতন্ত্র Flutter source project। এটি এখানে Flutter SDK দিয়ে build/run করা হয়নি; তাই প্রথম GitHub Actions run-ই হবে প্রকৃত compile ও test verification। Release APK তৈরি হওয়ার আগে অ্যাপটি বাস্তব দোকানের হিসাবের জন্য যাচাই করুন এবং নিয়মিত backup রাখুন।
