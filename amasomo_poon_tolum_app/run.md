cd amasomo_poon_tolum_app

cd amassoma_dictionary_app

Step 1 — Launch an emulator:
flutter emulators --launch Pixel_3a_API_35

Step 2 — Wait for it to boot, then run the app:
flutter run




If you want to pick a specific device when multiple are connected:

flutter run -d Pixel_3a_API_35

flutter clean
flutter run


//////////// LAUNCH EMULATOR //////////////////////////////////////
cd amassoma_dictionary_app

Start-Process "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -ArgumentList "-avd", "Pixel_3a_API_35", "-dns-server", "8.8.8.8", "-no-snapshot-load"


////////////// RUN APP ////////////////////////////
cd amassoma_dictionary_app
flutter run