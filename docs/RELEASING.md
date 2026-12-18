# Releasing Everfrost

CurseForge project: 1723700
Source: https://github.com/mckenna654/Everfrost

## Tag-only automatic packaging

The root `.pkgmeta` stages the repository as `Everfrost-Source`, excludes
project tooling and artwork, and moves `addon/Everfrost` into the final
`Everfrost` folder. The manual changelog and MIT license live inside the addon.
Dotfiles are automatically excluded by CurseForge.

The CurseForge Source setting must be set to package new tagged commits only.
A GitHub push webhook must notify the CurseForge package endpoint using a
CurseForge API token. Never put that token or the full webhook URL in this
repository, screenshots, release notes, or logs.

## Beta first, release on evidence

Simulated tests can't see the game, so a version goes out as a **beta** (`vX.Y.Z-beta.N`, which
CurseForge labels Beta) and is promoted to a release (`vX.Y.Z`) once it has been seen working in
the real client. Everfrost collects that evidence itself while you play:

1. Install the beta and play normally: a few fights, open bags, a vendor, the talent window, a
   group loot roll if one comes up. `/everfrost proof` shows what has been seen so far.
2. `/reload` or log out, so the game writes the saved-variables file:
   `<WoW Forever folder>/_forever_/WTF/Account/<ACCOUNT>/SavedVariables/Everfrost.lua`
   (the folder before `WTF` can differ by install).
3. `node scripts/evidence.cjs path/to/Everfrost.lua` lists what each version has seen,
   grouped by [INGAME_CHECKLIST.md](INGAME_CHECKLIST.md) item, plus any Everfrost errors and the
   spell IDs to add to `NS.baseIDs` in `Core.lua`.
4. Add `--fixture` to save the game-function census as `tests/fixtures/forever-api.json`.
   `tests/api-census.cjs` then checks every `C_*` call in the addon against the real client
   and fails if the recording is from a different interface number. Read the file before
   committing it: it should hold only the build, function names and spell IDs.
5. Promote when the checklist items the change touched have been seen, with no Everfrost errors.
   Record what was seen (the script's output) in the release notes and `docs/HANDOFF.md`.
   Items nobody has seen are named in the changelog as not seen. Releasing without evidence
   happens only when the user asks, and the notes say so.

## Before pushing a new tag

0. **Check it in the game.** Gather evidence as above, and walk through the remaining items of
   [INGAME_CHECKLIST.md](INGAME_CHECKLIST.md) by hand. A version nobody has seen in game is
   tagged as a beta, not a release.

1. Update `addon/Everfrost/Everfrost.toc`, the metadata-only root
   `Everfrost-Source.toc`, `package.json`, and lockfile versions together.
2. Update `addon/Everfrost/CHANGELOG.md` for the release.
3. Run `npm ci`, `npm test`, and `npm run build`. Node packages only
   `addon/Everfrost` on Windows, macOS and Linux. Verify the archive against
   source files. Report actual client testing separately.
4. Commit the release files and push the commit.
5. Push an annotated version tag. For example, `v0.4.1-beta.1` is a beta;
   `v0.4.1` is a release. CurseForge recognizes `alpha` and `beta` in tag names.
6. Check CurseForge processing and inspect the generated ZIP. It must contain
   `Everfrost/Everfrost.toc`, with no repository wrapper, tests, or artwork.
7. Confirm the resulting file targets WoW Forever 1.60.1 (interface 16001),
   not Retail or Classic. Do not assume the packager infers this correctly.

Normal branch commits must not create CurseForge files. For ordinary new
releases, do not move existing release tags to trigger packaging. When the user
explicitly requests a same-version replacement, refresh the existing release
asset and its source tag together, check the old tag ID with force-with-lease,
and verify the newly generated CurseForge file. The existing manually uploaded 0.4.0 ZIP is
unchanged. Native CurseForge packaging does not run `npm test`; tests must be
run before releasing.

## Setup verification

Verified on October 15, 2026 with tag `v0.4.2`, commit `03ba40a`,
CurseForge build #362675 and file #9189652. The new revision completed and
created a Release for WoW Forever 1.60.1. The downloaded ZIP contains all ten
addon files under `Everfrost/`, matching the release source (allowing newline
normalization). The excluded metadata TOC is absent. An empty
`Everfrost-Source/addon/` directory remains, containing no files.

The file was initially Processing; moderation is separate from successful
packaging and may delay public availability.

The root `Everfrost-Source.toc` supplies version/interface metadata for native
CurseForge detection before folder relocation. It is excluded from packages.
The installable source of truth remains `addon/Everfrost`.

October 20, 2026: `v0.5.0` generated CurseForge file #9262577
(`Everfrost-Source-v0.5.0.zip`) as a Release for Forever 1.60.1.
Downloaded and verified all 13 addon files, including GearProfiles.lua,
Gear.lua and GearUI.lua, against release commit 875a5f5 (allowing newline
normalization). Initial status: Processing. GitHub latest release, project
description, README heading and the public CurseForge name/description now
include gear upgrades and Need/Greed hints.

User-requested same-version guide-selector refresh: kept 0.5.0, refreshed the
existing GitHub release (ID 417916471) and v0.5.0 source tag to commit ec01835.
CurseForge generated file #9262809 for Forever 1.60.1. Downloaded and checked
all 13 files against the source, including the new title-button menu. Initial
status: Processing. The previous approved 0.5.0 file remains available while
the replacement is reviewed.

October 20, 2026: published v0.5.1 as the latest GitHub release (commit
5bfbb27), superseding the same-version refresh. CurseForge automatically
created Release file #9262832 for Forever 1.60.1. All 13 downloaded files
match the release source after newline normalization. Status: Under Review.

October 20, 2026: published v0.5.2 as the latest GitHub release (commit
5bfe11d) with complete one-hand/off-hand pair comparisons against equipped
two-handers. CurseForge automatically created Release file #9263868
(`Everfrost-Source-v0.5.2.zip`) for Forever 1.60.1. Downloaded and verified
all 13 addon files against the release source, allowing newline normalization.
Initial status: Under Review. The public project description now includes
pair comparisons and the requirement to equip both companion items.

## October 20 release consolidation

The user requested restoring the original 0.5.0 (875a5f5), consolidating the
second 0.5.0, original 0.5.1 and former 0.5.2 into 0.5.1, then publishing the
settings, gear presentation and native talent-detection fixes as 0.6.0.
Older verification entries above describe the pre-consolidation history.
Restore the original 0.5.0 asset/tag without creating a duplicate CurseForge
package, retain its first file #9262577, archive superseded files, and
re-enable tag-only packaging for the rebuilt 0.5.1 and new 0.6.0 tags.
The current CurseForge project description is maintained in docs/CURSEFORGE.md.

Consolidation verified: original 0.5.0 tag restored to 875a5f5 and GitHub
asset verified by SHA-256. Consolidated 0.5.1 is commit 093d6a4; native
CurseForge file #9264544 contains all 13 matching addon files and version
0.5.1. Latest 0.6.0 is commit ab361cd; native CurseForge file #9264545
contains all 14 matching addon files and version 0.6.0. Both target Forever
1.60.1 and are Approved. Comparisons allow only newline normalization.
CurseForge files #9262809 (second 0.5.0), #9262832 (original 0.5.1) and
#9263868 (former 0.5.2) were archived with Restore available. The first
0.5.0 file #9262577 remains approved. The GitHub 0.5.2 release/tag was
removed after consolidation; git commit history remains intact. GitHub
latest is 0.6.0, both project descriptions are updated, and tag-only
automatic packaging is enabled. No game-folder installation performed.

## 0.6.1 — October 20, 2026

Published 65b955a as GitHub latest v0.6.1 with panel opacity and native WoW
panel styling. Native CurseForge packaging generated Release file #9264703
(Everfrost-Source-v0.6.1.zip) for Forever 1.60.1. Downloaded package version
and all 14 addon files match the release source, allowing newline
normalization. GitHub asset SHA-256 matches the locally verified ZIP:
7aa62b6781e223b761067ad4d94c8e7d74b90dec44d866b123f05917fecdce13.
Initial CurseForge status: Under Review. Updated the project description
from docs/CURSEFORGE.md. Lua 5.1 syntax and simulated-client checks pass;
actual rendering of the new panel/opacity still needs client verification.

## 0.6.2 — October 20, 2026

Released the compact specialization picker at f23ed43 as GitHub latest
v0.6.2. Native CurseForge packaging generated Release file #9264796
(Everfrost-Source-v0.6.2.zip) for Forever 1.60.1. Downloaded and verified
all 14 addon files and embedded version against source, allowing newline
normalization. GitHub ZIP SHA-256 matches the verified local archive:
4eac6068dd7baf1ccb6547962dd52d2162152dbe057b3e51ae11bcf68e0b6bcf.
Initial CurseForge status: Under Review. Updated the public description
for Choose a Spec and compact rows. Lua 5.1/simulated tests pass; actual
compact-menu rendering still needs an in-game check.

## 0.6.3 — October 24, 2026

Released the code-review fixes (Subtlety Rogue Attack Power scoring, no
rescans for permanently unscored results, no item reads while gear is off,
spell-name cache) as GitHub latest v0.6.3, tag at 2a5c0cf (addon files
identical to release commit 8b5047c). GitHub Actions (luacheck globals,
npm ci/test/build) passed on main before tagging. The Claude cloud session
could not push tags, so the release and tag were created in the GitHub web
UI; that makes a lightweight tag rather than an annotated one. Release ZIP
SHA-256 matches the verified local archive:
53433e769b893b92c146056c036c44c01e13cfbe5d2324490996b3120373c2f4.
The CurseForge package webhook received the refs/tags/v0.6.3 push and
returned HTTP 200. Still to confirm in the CurseForge author console: the
generated file ID, that it targets Forever 1.60.1, and its contents.

0.6.3 outcome: CurseForge file #9305163 was rejected automatically
("Folder Everfrost-Source must contain a file named Everfrost-Source.toc")
because root CLAUDE.md was not in the .pkgmeta ignore list. The GitHub
v0.6.3 release and ZIP are correct and remain published.

## 0.6.4 — October 24, 2026

Packaging fix: .pkgmeta now ignores CLAUDE.md, and tests/check.cjs fails if
any top-level non-dot file or folder other than addon/Everfrost would be
packaged. Addon code is identical to 0.6.3. GitHub Actions passed on main
(fe1f0de) before tagging. GitHub latest v0.6.4 (lightweight tag at fe1f0de,
created in the web UI); ZIP SHA-256
2ea12779a0f52303936b0dcf7bbc08a8e93b3aa4e115a91d2a0c7270551410bc matches the
verified local archive. CurseForge generated Release file #9305197
(Everfrost-Source-v0.6.4.zip) for Forever 1.60.1; it passed automatic
validation and is Under Review. All 14 downloaded addon files match source
byte for byte; only the usual empty Everfrost-Source/addon/ directory is
extra. The public project description has not been updated for 0.6.3/0.6.4.

## 0.6.5 — November 4, 2026

Released the text and colour polish from PR #3 (one status-line format,
two grey text roles, no repeated level-10 note in scored item tooltips) as
GitHub latest v0.6.5, annotated tag at 701fc5c on main. GitHub Actions
passed on main before tagging; npm test, luacheck and npm run build passed
locally. Release ZIP SHA-256 matches the locally built archive:
36de8669a0473129c3aa950527ee2a0dded4266e5e91d25a54f992cf15de8e81.
The CurseForge package webhook received the refs/tags/v0.6.5 push and
returned HTTP 200. CurseForge generated Release file #9430703
(Everfrost-Source-v0.6.5.zip) for 1.60.1; the ID comes from its download URL.
Status when checked: Processing, not yet public. All 14 downloaded addon
files match the v0.6.5 tag, allowing newline normalization; only the usual
empty Everfrost-Source/addon/ directory is extra. Updated the public project
description from docs/CURSEFORGE.md (it had not changed since 0.6.2).

## 0.6.6 — November 5, 2026

Released the armor tie-break and green bag arrow from PR #4 as GitHub latest
v0.6.6, annotated tag at a053c22 on main. GitHub Actions passed on main before
tagging; npm test and npm run build passed locally. All 14 packaged files match
source byte for byte. Release ZIP SHA-256 matches the locally built archive:
8bf5b72a01fb129624b0bd45df14774668439bd02324b4213b774540c79b110b.
The CurseForge package webhook received the refs/tags/v0.6.6 push and returned
HTTP 200. CurseForge generated Release file #9450295
(Everfrost-Source-v0.6.6.zip) for 1.60.1. It showed Under Review, then the same
status code as the approved v0.6.5 file within minutes; the public listing was
not rechecked after that. All 14 downloaded addon files match the tag (12 byte
for byte, 2 allowing newline normalization) and the TOC reports 0.6.6; only the
usual empty Everfrost-Source/addon/ directory is extra. Updated the public
project description from docs/CURSEFORGE.md.

## 0.6.7 — November 5, 2026

Released the code review fixes from PR #5 (Need/Greed highlights on Forever's
nested roll buttons, bag Initialize arguments, roll cancellation, gear-score
fixes, Australian spelling) as GitHub latest v0.6.7, annotated tag at 29a4d87
on main. GitHub Actions passed on main before tagging; npm test, luacheck and
npm run build passed locally. Release ZIP SHA-256 matches the locally built
archive: 75012e2d931016b08fa4131cba357e50f9328ebae20822898263db6cbfb9960c.
The CurseForge webhook returned HTTP 200. CurseForge generated Release file
#9451760 (Everfrost-Source-v0.6.7.zip) for 1.60.1; the ID comes from its
download URL. Status when checked: Processing, not yet public. All 14 downloaded
addon files match the tag; only the usual empty Everfrost-Source/addon/ directory
is extra. Updated the public project description from docs/CURSEFORGE.md.

## 0.6.8 — November 5, 2026

Released the early-game gear help from PR #6 (starter priorities below level
10, quest reward and merchant marks, plain-word tooltips, empty slot reminders)
as GitHub latest v0.6.8, annotated tag at 10cdca0 on main. GitHub Actions passed
on main before tagging; npm test, luacheck and npm run build passed locally.
Release ZIP SHA-256 matches the locally built archive:
b0308c05c54089a8906635a064db923e41a6d7c821571181600f16aff95b21a9.
The CurseForge webhook returned HTTP 200. CurseForge generated Release file
#9452825 (Everfrost-Source-v0.6.8.zip) for 1.60.1; the ID comes from its download
URL. Status when checked: Processing, not yet public. All 14 downloaded addon
files match the tag; only the usual empty Everfrost-Source/addon/ directory is
extra. v0.6.7 (#9451760) had moved to Approved by then. Updated the public
project description from docs/CURSEFORGE.md.

## 0.6.9 — November 5, 2026

Released the spec menu note wording from PR #7 as GitHub latest v0.6.9, annotated
tag at 660d5ae on main. GitHub Actions passed on main before tagging; npm test,
luacheck and npm run build passed locally. Release ZIP SHA-256 matches the locally
built archive: bc26631b728765b8c3540999e649b5757563e07a25e56850ed81d6fe7a5739d3.
The CurseForge webhook returned HTTP 200. CurseForge generated Release file
#9453332 (Everfrost-Source-v0.6.9.zip) for 1.60.1; the ID comes from its download
URL. Status when checked: Processing, not yet on the signed-out files page. All 14
downloaded addon files match the tag; only the usual empty Everfrost-Source/addon/
directory is extra. Updated the public project description from docs/CURSEFORGE.md.
The author console can keep showing Processing after a file appears publicly:
v0.6.8 was on the signed-out files page while it still said so.

## 0.7.0 beta 1 — November 11, 2026

Published PR #8 (levels 31-60, armour scoring, Equip effects, tidier highlight, event
batching, key binding, account-wide look, audit fixes) as GitHub pre-release
v0.7.0-beta.1, annotated tag at c2c3088 on main. Tagged as a beta because nothing in it
has been seen in game (docs/INGAME_CHECKLIST.md). GitHub Actions passed on main before
tagging; npm test, luacheck and npm run build passed locally. Release ZIP SHA-256 matches
the locally built archive:
4a19973ddb84331fea9b0139427fe6fadf104cd815f69c861b8841015cd6248c.
The CurseForge webhook received the refs/tags/v0.7.0-beta.1 push and returned HTTP 200.
Not confirmed: the CurseForge file. It was not on the public files page a few minutes
later (v0.6.9 was still the newest), and the author console was signed out in the
browser used. Still to do in the console: check the generated file is a Beta for 1.60.1
and its contents match the tag. The public description was left as it is (it describes
0.6.9, the current Release); update it from docs/CURSEFORGE.md when 0.7.0 is promoted.

## 0.7.0 — November 11, 2026

At the user's request the beta was promoted the same day without an in-game check:
GitHub latest v0.7.0, annotated tag at 06c590c on main (addon code identical to
v0.7.0-beta.1; only the changelog heading and README links differ). GitHub Actions passed
on main before tagging; npm test, luacheck and npm run build passed locally. Release ZIP
SHA-256 matches the locally built archive:
16e05978a146f3a984af0110d3302ed5046098c88ae9b768e5d686cb4469f8db.
The CurseForge webhook received the refs/tags/v0.7.0 push and returned HTTP 200.
Not confirmed: the CurseForge files. Neither v0.7.0 nor the beta was on the public files
page minutes later (v0.6.9 still newest), and the author console was signed out in the
browser used, so the public description has not been updated from docs/CURSEFORGE.md.

0.7.0 follow-up, same day, once the user had signed in to the author console: CurseForge
built both files for 1.60.1. Everfrost-Source-v0.7.0-beta.1.zip is a Beta and Approved;
Everfrost-Source-v0.7.0.zip is a Release and Under Review. The public description was
replaced from docs/CURSEFORGE.md (Markdown mode) and shows "What's new in 0.7.0" on the
project page; the project summary now says levels 1-60 and no longer mentions Codex.
Not done: downloading the generated ZIPs to compare their contents with the tag.

Beta removed, same day, at the user's request (he wanted one version named 0.7.0 like the
others): the GitHub pre-release v0.7.0-beta.1 and its tag (was 8964370, on c2c3088) were
deleted, and CurseForge file Everfrost-Source-v0.7.0-beta.1.zip was archived (Restore
available). v0.7.0 is the only 0.7.0 file: GitHub latest, and a Release Under Review on
CurseForge. Earlier entries above mention the beta as it stood at the time.

## 0.8.0 — November 11, 2026

Released talent recommendations and the resizable panel from PR #9 as GitHub latest
v0.8.0, annotated tag at 1ad850c on main, at the user's request and without an in-game
check. (The first merge attempt failed with "Base branch was modified" and the branch was
deleted by the same command, which closed the pull request; the branch was pushed again,
the pull request reopened and merged.) GitHub Actions passed on main before tagging;
npm test, luacheck and npm run build passed locally. Release ZIP SHA-256 matches the
locally built archive: 49fcb30dbc32158e2772a4f022ab162a934d11ae2c3dccf29007c425bfa346cc.
The CurseForge webhook returned HTTP 200. The author console shows v0.8.0 as a Release for
1.60.1, status Processing when checked. The public description was updated in Markdown
mode to match docs/CURSEFORGE.md ("What's new in 0.8.0"). Not done: downloading the
generated ZIP to compare its contents with the tag.

November 24, 2026: v0.9.0 (merge 3a4133e) generated CurseForge file #9784693
(`Everfrost-Source-v0.9.0.zip`) as a Release for Forever 1.60.1, Under Review when
checked. Its file notes came from the changelog automatically. The ZIP was not downloaded
and checked this time.

## 0.10.0 — November 25, 2026

Released simulator stat weights, the upgrade percentage and the stat weights page from PR #11
as GitHub latest v0.10.0, annotated tag at 5ea44bc on main, at the user's request ("merge and
release") and without an in-game check. GitHub Actions passed on main before tagging; npm ci,
npm test, luacheck and npm run build passed locally, and all 18 packaged files match source byte
for byte. Release ZIP SHA-256 matches the locally built archive:
fc274873701c243e1a7dea5c5eab86a4b673d31f252008e21b4d352361d8b41b.
The CurseForge webhook returned HTTP 200. The author console shows v0.10.0 as a Release for
1.60.1, Under Review when checked. The public description was updated in Markdown mode to match
docs/CURSEFORGE.md (checked by SHA-256 of the editor text before saving, allowing only
CurseForge's `*   ` list bullets) and the project page shows "What's new in 0.10.0". wowsims was
rechecked before tagging: still at commit d45287b, so the weights are current. Not done:
downloading the generated ZIP to compare its contents with the tag.

## 0.10.1 — November 25, 2026

Released layout placing, the controller position fix and the bolder Need/Greed and talent marks
from PR #12 as GitHub latest v0.10.1, annotated tag at 0965b91 on main, at the user's request
("merge and push release") and without an in-game check. GitHub Actions passed on main before
tagging; npm ci, npm test, luacheck and npm run build passed locally, and all 18 packaged files
match source byte for byte. Release ZIP SHA-256 matches the locally built archive:
e9053e81dc228f884d6c55adaa189e2474cafb7dd981741a800910dde07f4514.
The CurseForge webhook returned HTTP 200. The author console shows v0.10.1 as a Release for
1.60.1, Processing when checked; v0.10.0 had moved to Approved. The public description was
updated in Markdown mode to match docs/CURSEFORGE.md (checked by SHA-256 before saving) and the
project page shows "What's new in 0.10.1". wowsims had two new commits since d45287b (now
589c7a5), none touching a spec preset or the rating constants, so the weights are current.
Not done: downloading the generated ZIP to compare its contents with the tag.

## 0.10.2 — November 25, 2026

Released the controller-safety change from PR #13 (talent highlight drawn without frames,
UISpecialFrames only appended to) as GitHub latest v0.10.2, annotated tag at 16eb98e on main, at
the user's request ("merge and publish") and without an in-game check. GitHub Actions passed on
main before tagging; npm ci, npm test, luacheck and npm run build passed locally, and all 18
packaged files match source byte for byte. Release ZIP SHA-256 matches the locally built archive:
84eec967c3edd6ce573c8e9b8dd49eea137786a1d991228808b38d7d1e0da3fa.
The CurseForge webhook returned HTTP 200. The author console shows v0.10.2 as a Release for
1.60.1, Under Review when checked; v0.10.1 had moved to Approved. The public description was
updated in Markdown mode to match docs/CURSEFORGE.md (checked by SHA-256 before saving) and the
project page shows "What's new in 0.10.2". wowsims: no spec preset or rating constant changed
since d45287b. Not done: downloading the generated ZIP to compare its contents with the tag.

## 0.11.0 — December 6, 2026

Released the December guide refresh from PR #14 (Icy Veins rotation and levelling changes, seven
talent builds including the reworked Balance tree, wowsims weights at 010d84c) as GitHub latest
v0.11.0, annotated tag at e20c1bf on main, at the user's request ("merge and release") and without
an in-game check. GitHub Actions passed on main before tagging; npm ci, npm test, luacheck and
npm run build passed locally, and all 18 packaged files match source byte for byte. The GitHub
release asset was downloaded again and its SHA-256 matches the local build:
06fc49d16f02f7e437d4c03c7436854de7c11b43283dfcbb00ec4df65418a339.
The CurseForge webhook returned HTTP 200. The author console shows v0.11.0 as a Release for
1.60.1, Processing when checked; v0.10.2 had moved to Approved. The public description was
updated in Markdown mode to match docs/CURSEFORGE.md (checked by SHA-256 before saving) and the
project page shows "What's new in 0.11.0". wowsims: no new commits since 010d84c when tagged.
Not done: downloading the generated CurseForge ZIP to compare its contents with the tag.

## 0.13.0 — 17 December 2026

Merged PR #17 and tagged `594025d` on main after GitHub Actions passed. Published the interface
update at the user's request without an in-game check, as disclosed in the release notes.
Local tests, luacheck and packaging passed. The API census skipped its missing client fixture.

Downloaded the [GitHub ZIP](https://github.com/mckenna654/Everfrost/releases/tag/v0.13.0) and
the [approved CurseForge release for 1.60.1](https://www.curseforge.com/wow/addons/everfrost/files/10380253).
Both contained exactly the 19 files in `addon/Everfrost` at the tag, with identical file contents.
The ZIPs use different packaging. Their SHA-256 checksums are

- GitHub `1f49b56f22c91b84aca35deb3df503ce1db12a4e776a33352e04216f72c86740`
- CurseForge `2ffe4cd7eb4aca5c9dadabe706f3dae48e6e5714e11f27088cc32857d52d35f0`

After reloading the CurseForge editor, the description matched `docs/CURSEFORGE.md` after
normalising Markdown bullet markers. The public page showed the new release notes. Verified
11 edited previews in the [public gallery](https://www.curseforge.com/wow/addons/everfrost/gallery?version=0.13.0)
after removing the v0.9 images. Original captures remain in the v0.12.1 tag.

## 0.12.0 — December 6, 2026

Released the evidence log, spell debuts, report box, "Likely upgrade" for estimated trees and per-tree
guide dates from PR #15 as GitHub latest v0.12.0, annotated tag at 023466c on main, at the user's
request ("publish to github and curseforge"). Published as a release, not a beta, because the user
asked to publish and nothing has been seen in game; this is the first version that records in-game
evidence itself, so the next release can follow "Beta first, release on evidence". GitHub Actions
passed on main before tagging; npm ci, npm test, luacheck and npm run build passed locally, and all
packaged files match source byte for byte. The GitHub release asset was downloaded again and its
SHA-256 matches the local build: 44c13fc81b93abbfa843ad264b8881d076142e0ad6c48514bc3c8c60448e0ff2.
CurseForge built v0.12.0 as a Release for 1.60.1, Under Review when checked; v0.11.0 is Approved.
The description was replaced in Markdown mode from docs/CURSEFORGE.md at 023466c (fetched and checked
by SHA-256, and the saved editor text compared with it after reloading). The public project page still
showed "What's new in 0.11.0" a few minutes later. Not done: downloading the generated CurseForge ZIP
to compare its contents with the tag.

## 0.12.1 — December 17, 2026

Released the December 17 Icy Veins refresh from PR #16 (Enhancement talent build; Fire, Assassination,
Combat and Enhancement rotation changes) as GitHub latest v0.12.1, annotated tag at 321658c on main, at
the user's request and without an in-game check (the notes say so). GitHub Actions passed on main
before tagging; npm ci, npm test, luacheck and npm run build passed locally, and all packaged files
match source. The GitHub release asset was downloaded again and its SHA-256 matches the local build:
06cc991ef1f5d4aa0ccb69725e76c3badcdfac8b95c7b2fbcb790ff3bcdb2b30.
CurseForge: the webhook built v0.12.1 as file 10379697, a Release for 1.60.1, already Approved when
checked a few minutes after tagging. The BrowserOS agent browser (signed in by the user) was used for
the author console. The description was replaced in Markdown mode with docs/CURSEFORGE.md at 6f57ab1:
fetched from GitHub in the page, checked by SHA-256 (ee7019ea…), set one paragraph per line, compared
line for line with the file, then saved. The public project page already listed the v0.12.1 file but
still showed "What's new in 0.12.0" right after saving, as happened with 0.12.0 (caching).
Not done: downloading the generated CurseForge ZIP to compare its contents with the tag.
