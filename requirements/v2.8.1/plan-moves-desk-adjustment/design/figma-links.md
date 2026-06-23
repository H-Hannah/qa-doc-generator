# Figma Links

## User Provided

- Plan section: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=94100-121808&m=dev
- Plan Moves + Desk adjustment section: https://www.figma.com/design/5u9TvHh6FzxydDBW6ncDja/Edgen---%E9%96%8B%E7%99%BC%E6%96%87%E6%AA%94?node-id=94411-174938&m=dev

## MCP Nodes Re-fetched

| Purpose | Node ID | v2.8.1 Notes |
|---------|---------|--------------|
| Plan section overview | `94100:121808` | Section metadata; key frames under `94401:*` |
| Plan Moves + Desk section overview | `94411:174938` | Section metadata; scenario labels S1/S2 visible |
| Plan Activity unlocked default | `94401:132039` | Activity / Check-ups tabs, banner, natural-week calendar, completed cards |
| Plan Activity banner empty | `94401:132033` | More ways to plan + calendar list; still shows `Monthly review` pill in one review card |
| Plan Activity demo check-up | `94401:132042` | Header `Demo`; bottom card `This is just sample data` / `Start your check-up to see yours.` |
| Plan Activity upgrade lock | `94401:132041` | Header `Demo`; bottom card `This is just sample data` / `Upgrade to unlock yours.` |
| Desk tracker list | `94401:132025` | Desk list rows with status, total signals, relative time, unread dot, bottom CTA |
| Desk tracker empty | `94401:132026` | Empty state: `Give me something to watch` and 3 recommendation rows |
| Desk loading/error placeholder | `94411:165341` | `No Data Yet` / `Signal is on the way. Ed is keeping an eye on it for you` |
| Feedback popup | `94401:132027` | Still old copy: `Not landing for you?`, `Tune my preferences with Ed` |

## PRD/Figma Differences To Cover

- PRD says feedback popup should guide goal/todo review with `Want to take another look with Ed?` and `Talk it through with Ed →`; Figma still shows old preference-tuning copy. Test cases assert PRD target and mark the Figma mismatch in `01`.
- PRD says D class review card removes the `Monthly review` pill; one Figma frame still shows it. Test cases assert no `Monthly review` pill and mark the mismatch.
- PRD leaves Desk icon shape open; Figma currently uses a calendar-style icon. Test cases assert entry visibility and red dot, not the exact icon glyph.
- Figma includes demo / upgrade locked cards. v2.8.1 adds them as Figma-supplemental cases because the PRD lists this as W3 pending scope confirmation.
