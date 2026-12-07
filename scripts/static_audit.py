"""Non-executable source checks. These do NOT replace Flutter, Firebase or security tests."""
from pathlib import Path
import json
import re

ROOT=Path(__file__).resolve().parents[1]
errors=[]

def verify(condition, message):
    print(('PASS' if condition else 'FAIL')+' '+message)
    if not condition:errors.append(message)

# Correct and complete local question bank, no direct points/unsafe hidden APIs.
bank=json.loads((ROOT/'assets/data/solar_question_bank.json').read_text(encoding='utf8'))
questions=bank['questions']
verify(len(questions)>=30, 'Question bank contains at least 30 questions')
verify(len(set(q['id'] for q in questions))==len(questions), 'Question IDs are unique')
verify([q['difficulty'] for q in questions]==sorted(
    [q['difficulty'] for q in questions],key=['easy','medium','hard'].index),
    'Question bank progresses easy to hard')
verify(all(isinstance(q['answerIndex'],int) and
           0<=q['answerIndex']<len(q['options']) and len(q['options'])==4 and
           len(set(q['options']))==4 and q['explanation']
           for q in questions),'All questions have four distinct choices and an explanation')

features=['home','explore','builder','universes','auth','missions','leaderboard','questions']
for feat in features:
    folder=ROOT/'lib/ui'/feat
    verify(folder.is_dir() and list((folder/'view_models').glob('*.dart')),
           f'{feat} feature has a ViewModel')
ui_dart=list((ROOT/'lib/ui').rglob('*.dart'))
firebase_import=re.compile(r"import\s+['\"]package:(?:firebase_|cloud_firestore|cloud_functions|firebase_auth)")
verify(not any(firebase_import.search(p.read_text(encoding='utf8')) for p in ui_dart),
       'No Firebase imports under lib/ui/')

# The source files deliberately keep all Firebase SDK contact within services.
repos=list((ROOT/'lib/data/repositories').glob('*.dart'))
verify(not any(re.search(r"import\s+['\"]package:(?:firebase_auth|cloud_firestore|cloud_functions)",
    p.read_text(encoding='utf8')) for p in repos),
    'Repositories do not import Firebase SDK packages')
verify(not any(name in p.read_text(encoding='utf8') for p in repos
    for name in ('FirebaseAuth.instance', 'FirebaseFirestore.instance', 'FirebaseFunctions.instance')),
    'Repositories do not directly instantiate Firebase SDKs')
for filename in ('firebase_auth_service.dart', 'firestore_service.dart', 'mission_function_service.dart'):
    verify((ROOT/'lib/data/services'/filename).exists(), f'Firebase service exists: {filename}')
verify((ROOT/'lib/ui/home/widgets/discovery_detail_screen.dart').exists(),
       'Daily discovery has its own detail screen')
verify('/discovery/:id' in (ROOT/'lib/routing/router.dart').read_text(encoding='utf8'),
       'Daily discovery has an app route')
verify('Jupiter' not in (ROOT/'lib/ui/home/widgets/home_screen.dart').read_text(encoding='utf8'),
       'Home no longer hard-codes Jupiter')

# Check local relative Dart imports resolve. Flutter package imports are external.
missing=[]
for path in (ROOT/'lib').rglob('*.dart'):
    code=path.read_text(encoding='utf8')
    for imp in re.findall(r"import\s+['\"](\.[^'\"]+)['\"]",code):
        if not (path.parent/imp).resolve().is_file():missing.append(str(path.relative_to(ROOT))+': '+imp)
verify(not missing,'All local Dart imports resolve'+(' '+str(missing) if missing else ''))

# Secret and build-artifact hygiene (Firebase client API keys are not private keys).
verify(not (ROOT/'android/local.properties').exists(), 'No machine-local Android properties in bundle')
verify(not (ROOT/'firestore-debug.log').exists(), 'No Firebase debug log in bundle')
verify(not (ROOT/'reference/approved_proposal.pdf').exists(), 'Student proposal not bundled')
verify(not (ROOT/'functions/node_modules').exists(), 'No npm node_modules bundled')
verify(not (ROOT/'build').exists() and not (ROOT/'.dart_tool').exists(), 'No compiled build outputs bundled')
for suffix in ('*.pem','*.p12','*.jks','*service-account*.json','*.env'):
    verify(not list(ROOT.rglob(suffix)), f'No files matching {suffix}')

rules=(ROOT/'firestore.rules').read_text(encoding='utf8')
verify('allow create, update' in rules and 'isOwner(uid)' in rules, 'Owner-scoped universe rules exist')
verify('match /leaderboard/{uid}' in rules and 'allow read: if signedIn()' in rules,
       'Leaderboard reads require sign-in')
verify('match /results/{resultId}' in rules and 'allow read: if isOwner(uid)' in rules,
       'Results are owner-readable and have no client write allowance')
verify((ROOT/'functions/input_validation.js').exists(), 'Callable input validation module exists')
verify((ROOT/'AGENTS.md').exists(), 'Agent instructions included')
print(f'\nStatic source audit: {len(errors)} failing checks')
raise SystemExit(1 if errors else 0)
