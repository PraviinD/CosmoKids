# Run this from the project root on a Windows system with Flutter, Node.js 22,
# Firebase CLI and internet access. No deployment or billing change is made.
$ErrorActionPreference = 'Stop'
Write-Host '=== Flutter static checks ==='
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
flutter analyze
if ($LASTEXITCODE -ne 0) { throw 'flutter analyze failed' }
flutter test
if ($LASTEXITCODE -ne 0) { throw 'flutter test failed' }

Write-Host '=== Node backend dependency refresh ==='
Push-Location functions
try {
  npm install
  if ($LASTEXITCODE -ne 0) { throw 'npm install failed' }
  npm test
  if ($LASTEXITCODE -ne 0) { throw 'Node tests failed' }
  npm audit --omit=dev
  if ($LASTEXITCODE -ne 0) { throw 'Production dependency audit found advisories. Review before deploy.' }
} finally { Pop-Location }

Write-Host '=== Local Firestore rules tests ==='
Write-Host 'Ensure Java 21 is installed.'
firebase emulators:exec --only firestore --project cosmokids-728e1 'node --test functions/firestore-rules-check.cjs'
if ($LASTEXITCODE -ne 0) { throw 'Firestore Security Rules tests failed' }
Write-Host 'All requested local checks finished successfully.'
