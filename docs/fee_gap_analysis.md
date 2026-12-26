# Fee management gap analysis

**Checkpoint 1 — review required.** This document compares the complete workbook analysis with the app's current fee behavior. Statuses describe the existing app, not an approved implementation plan. No app code or database schema has been changed.

Source evidence: [excel_analysis.md](./excel_analysis.md) contains all eight sheets, all 32,511 formula cells and cached values, validation rules, names, types, layouts, and samples. Current app behavior is inventoried in [current_fee_features.md](./current_fee_features.md).

## 1. Workbook and status summary

The workbook contains eight visible sheets: `Read Me`, `Print Cards`, `Settings`, `Students`, `Bills`, `Payments`, `Monthly Bills`, and `Student Statement`. It provides a student register, monthly bill generation, a bill/payment ledger, a two-copy fee card, and a student monthly/lifetime statement. Its only formulas are in `Print Cards`, `Students`, `Bills`, `Monthly Bills`, and `Student Statement`.

| Workbook capability | Current app status | Gap |
|---|---|---|
| Student identity and admission-number register | Partly in app | Students exist, but workbook admission numbers must be mapped safely to database IDs. |
| Student monthly fee, transport, discount, opening balance | Partly in app | Fee rows and discounts exist; recurring student fee defaults and a distinct opening-balance concept do not. |
| Multi-head bills with bill-level discount | Partly in app | A fee row stores one amount/type and discount; it does not preserve the workbook's six charge columns. |
| Payments, payment date, method, notes | Partly in app | Payment records and methods exist; workbook receipt number and “For Month” do not have equivalent dedicated, constrained fields. |
| Monthly bill generation and duplicate prevention | Partly in app | Bulk generation and class selection exist, but the amount is flat rather than drawn from each student's fee/transport/discount fields. |
| Balance and arrears | Partly in app | Per-fee balances and student summaries exist; opening balance and workbook month-by-month allocation/status rules differ. |
| Parent/school monthly card and historical student statement | Partly/Missing | PDF vouchers/receipts exist; the two-copy card and 12-month/16-session statement do not. |
| Defaulters | Partly in app | Dues and overdue queries exist, but not the workbook's register filter and class/session workflow. |
| Daily/monthly collection and class summary reports | Missing | No matching fee reports were found. |
| Excel import and report export | Missing | No fee Excel import/export screen or fee-report Excel export exists. |
| Receipt/voucher immutability, unique numbers, reversal ledger | Missing/Partly | Payments can be voided with a reason, but paid fees remain editable/deletable and receipt/voucher numbers are not independently stored unique identifiers. |

## 2. Sheet-by-sheet column and feature mapping

“Already in app” means the app has substantially equivalent data/behavior. “Partly in app” means there is a related feature but its scope or semantics differ. “Missing” means no equivalent was found. Blank/spacer/instruction columns are called out but do not imply an app data field is required.

### `Read Me` — instructions, not a data table

| Excel content | Status | Mapping |
|---|---|---|
| A/B instructions: keep one student per admission number; update class/monthly fee; mark leavers; enter opening balance | Partly in app | Student records and active status exist; recurring fee defaults and opening-balance policy do not. |
| Monthly generation by copying `Monthly Bills` rows into `Bills` once | Partly in app | The app's bulk generator inserts directly and prevents duplicate student/month vouchers; it does not use the workbook's per-student head calculations. |
| Extra monthly charges entered manually | Partly in app | Manual fee records and several fee types exist, but the six workbook bill heads are not structured bill lines. |
| Payments entered with date, receipt no, admission no, month, amount; partial payments carry arrears | Partly in app | Payment capture exists; month assignment and opening-arrears behavior need policy alignment. |
| Print Cards filtered by month/class or one admission number; parent and school copies | Partly/Missing | Month-based PDF voucher printing exists; the card selectors, single-student print, month ledger, and two-copy layout are absent. |
| Student Statement from admission number; monthly/session/lifetime history | Missing | The app has summary totals and pending lines, but not this statement. |
| Filter Students by positive Balance for defaulters | Partly in app | Dues/overdue summaries exist; there is no matching class/session-filtered register report. |
| Yellow input / grey formula cells; do not delete ledger rows | Missing | These are spreadsheet operating rules; app validation and audit behavior must replace them. |

### `Settings` — key/value layout, no formal column headers

| Excel field / range | Status | Mapping |
|---|---|---|
| A:B `School Name`, `Address`, `Mobile` | Already/Partly in app | School identity is available for documents; verify exact address/phone fields are configured. |
| `Bill Date` (`B6`) | Partly in app | Existing fee forms have a due date; the workbook's generated bill date is separate from a per-fee due date. |
| `Due Date note` (`B7`) | Partly in app | The app can show dates, but this free-text deadline note is not a fee policy. |
| Session start month (`B8`), first session year (`B9`) | Missing | No equivalent configurable fee-session calendar was found. |
| Class list (`A13:A27`) | Partly in app | Classes exist in the app; class filters are not available across all fee screens/reports. |
| Column C notes | Missing as a fee setting | Explanatory text only; no operational value. |

Workbook-level names, all visible: `SchoolName` → `Settings!B3`, `SchoolAddr` → `B4`, `SchoolMob` → `B5`, `BillDate` → `B6`, `DueNote` → `B7`, `StartMonth` → `B8`, `FirstYear` → `B9`, `ClassList` → `A13:A27`, `CardMonth` → `Print Cards!L3`, `PrintClass` → `L4`, `SingleAdm` → `L5`, and `SessStart` → `L11`. School identity has app equivalents; the fee/session selectors and calendar do not.

### `Students` — row 1 headers, `A1:R1001`

| Column | Excel field and type observed | Status and mapping |
|---|---|---|
| A | Admission No (numeric in samples) | Partly in app — student admission numbers exist; import must preserve them as text to avoid losing leading zeros. |
| B | Student Name (text) | Already in app. |
| C | Father Name (text) | Already in app. |
| D | Class (text) | Already in app, though workbook class labels must map to app class IDs. |
| E | Section (text) | Already in app. |
| F | Phone (blank in both sample records) | Partly in app — student contact fields exist; source sample provides no phone values. |
| G | Admission Date (date) | Already in app. |
| H | Monthly Fee (number) | Partly in app — fee amounts exist, but no recurring default on the student record. |
| I | Transport (Monthly) (number) | Partly in app — a transport fee type exists, but no recurring transport amount is sourced from the student. |
| J | Monthly Discount (number) | Partly in app — per-fee discount exists; no recurring student/month discount rule. |
| K | Opening Balance (number) | Missing as a distinct value — app summaries have no separate opening-balance field. |
| L | Status (`Active`/`Left`) | Partly in app — student active state exists; confirm exact `Left` mapping and historical retention. |
| M | Remarks (text) | Partly in app — no fee-register remark equivalent was found in the active fee model. |
| N | Total Billed (formula) | Partly in app — student totals exist, but opening balance and charge-head aggregation need matching. |
| O | Total Paid (formula) | Partly in app — paid totals exist; app excludes voided payments, while Excel has no void concept. |
| P | Balance (formula) | Partly in app — balances exist but the opening-balance treatment differs. |
| Q | PrintSeq (formula) | Missing — class-specific active-student sequence used for card printing. |
| R | ActiveSeq (formula) | Missing as a field — helper sequence used by the spreadsheet generator; app can query active students directly. |

### `Bills` — row 1 headers, `A1:O20000`

| Column | Excel field and type observed | Status and mapping |
|---|---|---|
| A | Bill Date (date) | Partly in app — fee due/payment dates exist; no distinct generated bill-date field. |
| B | Admission No (number) | Already/Partly in app — map to `student_id` by admission number during import. |
| C | Month (date) | Partly in app — `voucher_month` exists for generated fees, but is not a general month field for every fee row. |
| D | Class (text) | Partly in app — class is available through the student; no historical class snapshot on a fee record. |
| E | Monthly Fee (number) | Partly in app — a fee record can represent this head, but not as one of several bill-line fields. |
| F | Admission Fee (number) | Partly in app — a fee type exists; no structured bill-head column. |
| G | Exam Fee (number) | Partly in app — a fee type exists; no structured bill-head column. |
| H | Transport (number) | Partly in app — a fee type exists; no structured bill-head column. |
| I | Copies (number) | Partly in app — can be represented only as a generic/manual fee. |
| J | Others (number) | Partly in app — generic fee types exist; no arbitrary per-bill head. |
| K | Discount (number) | Partly in app — discount exists per fee row, not as part of a bill's head calculation. |
| L | Total (formula) | Partly in app — current net fee is `max(amount - discount, 0)`; Excel sums E:J and subtracts K without clamping at zero. |
| M | Remarks (blank in sample) | Missing as a bill-row note in the active fee model. |
| N | Blank | No data mapping required. |
| O | Instruction text | Spreadsheet guidance only; no app field. |

### `Payments` — row 1 headers, `A1:H20000`

| Column | Excel field and type observed | Status and mapping |
|---|---|---|
| A | Payment Date (date) | Already in app. |
| B | Receipt No (numeric in samples) | Partly in app — `reference` can hold text, but no dedicated unique receipt number or sequence. |
| C | Admission No (number) | Already/Partly in app — match to student, then store the database student ID. |
| D | For Month (date) | Partly in app — a payment is linked to fee rows, but has no independent “For Month” field. |
| E | Amount Paid (number) | Already in app; app permits partial amounts and allocates payments among outstanding fee rows. |
| F | Remarks (blank in sample) | Already/Partly in app — payment remarks exist. |
| G | Blank | No data mapping required. |
| H | Instruction text | Spreadsheet guidance only; no app field. |

The workbook does not record a payment method. The app already supports methods, but the client must confirm whether to capture them as part of the replacement workflow.

### `Monthly Bills` — generator, header row 4, `A1:M1004`

| Column | Excel output | Status and mapping |
|---|---|---|
| A | Bill Date | Partly in app — generator can set a due date, but not this distinct bill-date value. |
| B | Admission No | Partly in app — generated rows select students; app stores student IDs. |
| C | Month | Partly in app — app stores `voucher_month` for bulk vouchers. |
| D | Class | Partly in app — bulk generation has a class filter. |
| E | Monthly Fee | Partly in app — current generator uses one flat amount rather than each student's monthly-fee value. |
| F | Admission Fee | Partly in app — generator emits zero; app can create an individual fee type. |
| G | Exam Fee | Partly in app — generator emits zero; app can create an individual fee type. |
| H | Transport | Partly in app — generator does not source the student's recurring transport amount. |
| I | Copies | Partly in app — generator emits zero; app has no structured head. |
| J | Others | Partly in app — generator emits zero; app has generic fee records. |
| K | Discount | Partly in app — generator does not source the student's recurring discount. |
| L | Check (`ALREADY ADDED`/`OK`) | Already/Partly in app — duplicate prevention exists, but current unique student/month rule also restricts multiple fee records for the same month. |
| M | Active-student sequence helper | Missing as a visible formula; app can select active students with a database query. |

### `Print Cards` — report/layout, row 8 display headers, `A1:L3839`

| Column | Excel content | Status and mapping |
|---|---|---|
| A | Current-month charge head labels | Partly in app — fee types exist; no card layout. |
| B | Current-month amounts by head and card totals | Partly in app — app has per-fee amounts and summaries, not this six-head/month aggregate. |
| C | Blank | No data mapping required. |
| D | Session month | Partly in app — fee month exists; configurable session calendar/report is absent. |
| E | Monthly dues | Partly in app — app computes fee balances but not the same 12-month card ledger. |
| F | Paid for month | Partly in app — payment records exist, but no standalone month aggregation matching this formula. |
| G | Running Balance | Partly in app — current balance exists; no session-start arrears plus month-by-month card balance. |
| H | Monthly Status | Partly in app — app status is fee/due-date based; workbook status compares the current month's charges and payments. |
| I | Blank | No data mapping required. |
| J | Hidden student/sequence helper | Missing as a visible feature; app can select by student/class directly. |
| K | Print instructions and session-month labels | Partly in app — PDF output exists, but not this two-copy layout or instruction block. |
| L | Hidden/visible named controls and generated session months | Partly in app — class can constrain voucher generation, but printing lacks month/class/single-admission selectors. |

### `Student Statement` — report/layout, monthly header row 11, lifetime header row 27, `A1:Z45`

| Column | Excel content | Status and mapping |
|---|---|---|
| A | Month; then Session in lifetime section | Partly in app — fee month exists; statement is absent. |
| B | Monthly Fee; then Class in lifetime section | Partly in app — fee records/student class exist, but no period statement. |
| C | Admission head | Partly in app — no per-head statement. |
| D | Exam head; then Total Charged in lifetime section | Partly in app — no per-head/session report. |
| E | Transport | Partly in app — no per-head statement. |
| F | Copies; then Total Paid in lifetime section | Partly in app — totals exist, but no year/session ledger. |
| G | Others | Partly in app — no per-head statement. |
| H | Discount; then Closing Balance in lifetime section | Partly in app — discount/balance exist, but not this session history. |
| I | Total Dues | Partly in app — a student balance summary exists. |
| J | Paid | Partly in app — payment totals exist, not this month-by-month report. |
| K | Rolling Balance | Partly in app — per-fee/student balances exist; the workbook's selected-session roll-forward is absent. |
| L | Status | Partly in app — calculated statuses exist with different semantics. |
| M:Y | Blank layout space | No data mapping required. |
| Z | Hidden admission lookup, opening arrears, and session-start helpers | Partly in app — student lookup and balances exist, but not the report helpers/session policy. |

## 3. Formula-by-formula-family mapping

All formula cell locations, exact expressions, and cached values are in the Phase 1 report. The workbook has **32,511 formula cells**: `Print Cards` 14,255; `Students` 5,000; `Bills` 16; `Monthly Bills` 13,001; `Student Statement` 239. `Read Me`, `Settings`, and `Payments` contain no formulas. The repeated row/copy formulas below are grouped by function and range; sequence-number variants and all individual cells remain recorded in `excel_analysis.md`.

The current app's core calculation is equivalent to:

```dart
final charged = (fee.amount - fee.discountAmount).clamp(0, double.infinity);
final balance = charged - nonVoidedPayments;
```

`FeeService.calculate` rounds monetary results to two decimal places and calculates Paid/Overdue/Partial/Pending. Pseudocode below is the Dart-equivalent business rule where no current app method exists; it is not an implementation proposal.

| Excel formula/range (representative formula) | Plain-language formula | App equivalent/status |
|---|---|---|
| `Bills!L2:L17`: `=SUM(Bills[[#This Row],[Monthly Fee]:[Others]])-Bills[[#This Row],[Discount]]` | Add Monthly Fee through Others, then subtract Discount for each bill row. | Partly: `FeeService.calculate` computes one `amount - discountAmount` and clamps at zero. Target multi-head equivalent: `net = bill.heads.fold(0, (sum, head) => sum + head.amount) - bill.discount`; confirm whether negative totals should be possible. |
| `Students!N2:N1001`: `=IF($A2="","",SUMIFS(Bills!$L:$L,Bills!$B:$B,$A2))` | Sum all bill totals for the admission number. | Partly: aggregate net charges for all fee rows belonging to the matched student; `sum(fees.where((f) => f.studentId == id).map((f) => charged(f)))`. Opening balance is separate in Excel and not included in this column. |
| `Students!O2:O1001`: `=IF($A2="","",SUMIFS(Payments!$E:$E,Payments!$C:$C,$A2))` | Sum all payments for the admission number. | Partly: `payments.where((p) => p.studentId == id && !p.isVoided).fold(0.0, (sum, p) => sum + p.amount)`. App's void exclusion has no workbook counterpart. |
| `Students!P2:P1001`: `=IF($A2="","",K2+N2-O2)` | Opening balance + total billed - total paid. | Partly: app can sum fee balances, but has no separate `openingBalance` value. Equivalent needs a confirmed opening-balance representation: `openingBalance + billed - paid`. |
| `Students!Q2:Q1001` and `R2:R1001` | Number active students up to this row, respectively within selected class and across all classes. | Missing as a report feature. Equivalent query: `activeStudents.where((s) => classFilter == null || s.classId == classFilter).indexOf(student) + 1`. |
| `Monthly Bills!A2` | Show selected month, active-student count, and copy range. | Partly: active students and class selection exist in bulk generation; no generated worksheet/copy range is needed in the app. |
| `Monthly Bills!A5:K1004` | For each ranked active student, emit bill date/month/class, monthly fee, zero one-off heads, transport, and monthly discount. | Partly: `generateMonthlyVouchers(month, dueDate, amount, classId)` creates a flat amount. It does not calculate the generated amount from that student's H/I/J values or store separate heads. |
| `Monthly Bills!M5:M1004`: `=IFERROR(MATCH(1,Students!$R:$R,0),"")` (rank changes by row) | Find the student row with the next ActiveSeq; return blank when none exists. | Missing as an Excel-style helper; equivalent is selecting active student records ordered by the app's chosen order. |
| `Monthly Bills!L5:L1004`: `=IF($M5="","",IF(COUNTIFS(Bills!$B:$B,B5,Bills!$C:$C,CardMonth,Bills!$E:$E,">0")>0,"ALREADY ADDED","OK"))` | If a monthly-fee bill already exists for that admission/month, flag it; otherwise allow generation. | Partly: app's unique `(student_id, voucher_month)` guard prevents duplicate monthly vouchers; however, it can also prevent multiple monthly fee-head records for one student/month. |
| `Print Cards!J1:J3` | Select one admission number or the Nth student in the selected class; find its row; calculate balance before session start from opening balance + earlier bills - earlier payments. | Partly/Missing: app looks up students and computes balances, but has no class/single-admission card selector or session-start arrears calculation. Equivalent: `openingBalance + sum(chargesBefore(sessionStart)) - sum(paymentsBefore(sessionStart))`. |
| `Print Cards!B4`, `B5`, `F4:F7`, `B6:B7` | Generate displayed card number from `yymm-admission`; show month, bill date, student/father/class, and due note. | Partly: PDFs include student/month/school information. Current voucher number is `V-<feeId>`, not this number; no monthly card PDF with parent/school copies exists. |
| `Print Cards!B9:B15` | Sum each bill head for the selected student and card month. | Partly: app stores fee type and amount on separate fee rows, but does not produce the workbook's category-by-month totals. |
| `Print Cards!B16`: `=IF($J$2="","",SUM(B9:B14)-B15)` | Sum six current-month charge heads and subtract discount. | Partly: current app net calculation handles one amount/discount, not head aggregation. |
| `Print Cards!B17`: `=IF($J$2="","",INDEX(Students!$K:$K,$J$2)+SUMIFS(Bills!$L:$L,Bills!$B:$B,$J$1,Bills!$C:$C,"<"&CardMonth)-SUMIFS(Payments!$E:$E,Payments!$C:$C,$J$1,Payments!$D:$D,"<"&CardMonth))` | Calculate all arrears before the card month, including opening balance. | Partly: the app can report due balances, but has no distinct opening balance or “For Month” payment ledger. |
| `Print Cards!B18:B20` | Total due = current total + prior arrears; sum payment for card month; remaining = total due - that payment. | Partly: current student totals exist, but payment month aggregation and this card-specific total are absent. |
| `Print Cards!A21` | Show No Dues if total ≤ 0; otherwise Paid if remaining ≤ 0; otherwise Partially Paid if any paid, else Unpaid. | Partly: current status is calculated per fee using due date and non-voided payment balance; not this card-level rule. |
| `Print Cards!L11:L24` | Compute academic-session start from CardMonth/StartMonth, generate twelve month dates, and show session year. | Missing: the app has no configurable fee session-start month/year. Equivalent: `DateTime(sessionStartYear, startMonth + monthOffset, 1)` for offsets 0–11. |
| `Print Cards!D9:H20` | For each session month up to CardMonth, show billed total, paid for that month, rolling balance, and month status. First balance includes arrears; later balances add dues and subtract payments. Status is `-` for no charge/payment, Paid if month payment ≥ month charge, Partial if positive, else Unpaid. | Partly: per-fee balances/statuses exist, but there is no month-keyed payment ledger matching this rule. Target: `due[m] = sum(bills for student/month); paid[m] = sum(payments for student/forMonth); balance[m] = balance[m-1] + due[m] - paid[m]`. |
| `Print Cards!E21:G21`, `A45`, `B28`, `F28`, `D33:H33` | Sum charges/payments, carry the last monthly balance/status, and mirror the first card's values to its second copy. | Missing as the workbook report layout; existing PDFs do not create this duplicated parent/school card. |
| `Student Statement!Z5`, `B6:J8` | Look up the student by admission number and show student, class, admission date, opening balance, and current balance. | Partly: student lookup and summary values exist, but not in a printable full statement. |
| `Student Statement!Z10:Z11`, `A12:A23`, `K24` | Compute balance before the selected session; derive its first month; generate the 12 statement months; show the opening session balance. | Partly/Missing: no session-start configuration or statement roll-forward exists. |
| `Student Statement!B12:J23` | For each student/month, sum Bills E:K by head, use Bills L as total dues, and sum Payments E by admission and For Month. | Partly: app holds fee/payment rows and aggregate totals, but does not preserve/query all workbook fee heads plus an independent payment month. |
| `Student Statement!K12:K23`: `=IF($Z$5="","",$Z$10+I12-J12)` then previous balance + current dues - current payment | Roll the opening balance forward month by month. | Partly: current fee balances are computed, but not with the workbook's per-month input grouping or opening amount. |
| `Student Statement!L12:L23` | If no monthly charge and no payment, show `-`; else Paid if payment ≥ dues, Partial if payment > 0, otherwise Unpaid. | Partly: current `FeeService` statuses are fee-level and can include Overdue; they do not implement this statement-month status. |
| `Student Statement!A28:H43` | Show 16 academic years from FirstYear: session label, last class in that year, yearly bill total, yearly payments, and closing balance including all previous history. | Missing: app summaries do not provide historical academic-year ledgers. Equivalent requires date-range sums and carried opening balance for each session. |
| `A1/A2` on `Print Cards` and `Student Statement`; `Student Statement!H5/A10` | Display school name/address/mobile and session headings using named settings. | Partly: document school settings exist; session heading/calendar is missing. |

### Representative Excel expressions for grouped families

The expressions below identify each repeated column/range family; row-relative references and rank/year offsets vary as documented in `excel_analysis.md`.

- **Students**
  - `Q2 = IF(AND($A2<>"",$L2="Active",$D2=PrintClass),COUNTIFS($A$2:$A2,"<>",$L$2:$L2,"Active",$D$2:$D2,PrintClass),"")`
  - `R2 = IF(AND($A2<>"",$L2="Active"),COUNTIFS($A$2:$A2,"<>",$L$2:$L2,"Active"),"")`
- **Monthly Bills**
  - `A5 = IF($M5="","",BillDate)`; `B5 = IF($M5="","",INDEX(Students!$A:$A,$M5))`; `C5 = IF($M5="","",CardMonth)`; `D5 = IF($M5="","",INDEX(Students!$D:$D,$M5))`
  - `E5 = IF($M5="","",N(INDEX(Students!$H:$H,$M5)))`; `H5 = IF($M5="","",N(INDEX(Students!$I:$I,$M5)))`; `K5 = IF($M5="","",N(INDEX(Students!$J:$J,$M5)))`
  - `F5 = IF($M5="","",0)`; the same zero formula is used in G, I, and J.
  - `M5 = IFERROR(MATCH(1,Students!$R:$R,0),"")`; the rank argument increments for each generated row.
- **Print Cards**
  - `J1 = IF(SingleAdm<>"",IF($J$4=1,SingleAdm,""),IFERROR(INDEX(Students!$A:$A,MATCH($J$4,Students!$Q:$Q,0)),""))`
  - `J2 = IF($J$1="","",IFERROR(MATCH($J$1,Students!$A:$A,0),""))`
  - `J3 = IF($J$2="","",INDEX(Students!$K:$K,$J$2)+SUMIFS(Bills!$L:$L,Bills!$B:$B,$J$1,Bills!$C:$C,"<"&SessStart)-SUMIFS(Payments!$E:$E,Payments!$C:$C,$J$1,Payments!$D:$D,"<"&SessStart))`
  - `B4 = IF($J$2="","",TEXT(CardMonth,"yymm")&"-"&$J$1)`; `B9 = IF($J$2="","",SUMIFS(Bills!$E:$E,Bills!$B:$B,$J$1,Bills!$C:$C,CardMonth))`; B10:B15 use source columns F:K.
  - `B18 = IF($J$2="","",B16+B17)`; `B19 = IF($J$2="","",SUMIFS(Payments!$E:$E,Payments!$C:$C,$J$1,Payments!$D:$D,CardMonth))`; `B20 = IF($J$2="","",B18-B19)`
  - `E9 = IF(OR($J$2="",$L$12>CardMonth),"",SUMIFS(Bills!$L:$L,Bills!$B:$B,$J$1,Bills!$C:$C,$L$12))`; `F9 = IF(E9="","",SUMIFS(Payments!$E:$E,Payments!$C:$C,$J$1,Payments!$D:$D,$L$12))`; `G9 = IF(E9="","",$J$3+E9-F9)`; `H9 = IF(E9="","",IF(AND(E9=0,F9=0),"-",IF(F9>=E9,"Paid",IF(F9>0,"Partial","Unpaid"))))`. Rows 10:20 use relative month/balance references.
  - `L11 = DATE(YEAR(CardMonth)-IF(MONTH(CardMonth)<StartMonth,1,0),StartMonth,1)`; `L12:L23 = EDATE(SessStart,0..11)`; `L24 = YEAR(SessStart)&"-"&RIGHT(YEAR(SessStart)+1,2)`
  - `A21 = IF($J$2="","","STATUS:  "&IF(B18<=0,"NO DUES",IF(B20<=0,"PAID",IF(B19>0,"PARTIALLY PAID","UNPAID"))))`; `B28 = IF(B4="","",B4)` mirrors the first copy into the second.
- **Student Statement**
  - `A1 = SchoolName`; `A2 = SchoolAddr&"    Mob: "&SchoolMob`; `H5 = "Session "&F5&"-"&RIGHT(F5+1,2)`; `A10 = "MONTH-WISE RECORD - SESSION "&F5&"-"&RIGHT(F5+1,2)`.
  - `Z5 = IFERROR(MATCH($B$5,Students!$A:$A,0),"")`; `Z10 = IF($Z$5="","",INDEX(Students!$K:$K,$Z$5)+SUMIFS(Bills!$L:$L,Bills!$B:$B,$B$5,Bills!$C:$C,"<"&$Z$11)-SUMIFS(Payments!$E:$E,Payments!$C:$C,$B$5,Payments!$D:$D,"<"&$Z$11))`; `Z11 = DATE($F$5,StartMonth,1)`.
  - `A12 = EDATE($Z$11,0)`; A13:A23 use offsets 1:11. `B12 = IF($Z$5="","",SUMIFS(Bills!$E:$E,Bills!$B:$B,$B$5,Bills!$C:$C,$A12))`; C12:I12 repeat this formula with source columns F,G,H,I,J,K,L respectively. `J12 = IF($Z$5="","",SUMIFS(Payments!$E:$E,Payments!$C:$C,$B$5,Payments!$D:$D,$A12))`.
  - `K12 = IF($Z$5="","",$Z$10+I12-J12)`; `K13 = IF($Z$5="","",K12+I13-J13)`; K14:K23 carry the prior balance. `L12 = IF($Z$5="","",IF(AND(I12=0,J12=0),"-",IF(J12>=I12,"Paid",IF(J12>0,"Partial","Unpaid"))))`; rows 13:23 use relative references.
  - `A28 = (FirstYear+0)&"-"&RIGHT(FirstYear+1,2)`. `B28 = IF(OR($Z$5="",N(D28)=0),"",IFERROR(LOOKUP(2,1/((Bills!$B$2:$B$20000=$B$5)*(Bills!$C$2:$C$20000>=DATE(FirstYear+0,StartMonth,1))*(Bills!$C$2:$C$20000<DATE(FirstYear+1,StartMonth,1))),Bills!$D$2:$D$20000),""))`.
  - `D28 = IF($Z$5="","",SUMIFS(Bills!$L:$L,Bills!$B:$B,$B$5,Bills!$C:$C,">="&DATE(FirstYear+0,StartMonth,1),Bills!$C:$C,"<"&DATE(FirstYear+1,StartMonth,1)))`; `F28 = IF($Z$5="","",SUMIFS(Payments!$E:$E,Payments!$C:$C,$B$5,Payments!$D:$D,">="&DATE(FirstYear+0,StartMonth,1),Payments!$D:$D,"<"&DATE(FirstYear+1,StartMonth,1)))`.
  - `H28 = IF($Z$5="","",INDEX(Students!$K:$K,$Z$5)+SUMIFS(Bills!$L:$L,Bills!$B:$B,$B$5,Bills!$C:$C,"<"&DATE(FirstYear+1,StartMonth,1))-SUMIFS(Payments!$E:$E,Payments!$C:$C,$B$5,Payments!$D:$D,"<"&DATE(FirstYear+1,StartMonth,1)))`; `H29 = IF($Z$5="","",IF(AND(N(D29)=0,N(F29)=0,DATE(FirstYear+1,StartMonth,1)>TODAY()),"",H28+D29-F29))`. Rows 29:43 increment the year offset and leave future empty session balances blank.

### Formula functions and calculation caveats

The formula families use `IF`, `IFERROR`, `SUM`, `SUMIFS`, `COUNTIFS`, `COUNTIF`, `INDEX`, `MATCH`, `LOOKUP`, `N`, `DATE`, `YEAR`, `MONTH`, `EDATE`, `TEXT`, `RIGHT`, `MAX`, `AND`, `OR`, and `TODAY`. Their equivalents are ordinary Dart conditions, aggregation/filtering, student/class lookup, and `DateTime` arithmetic; the family mapping above assigns each use to its report field.

- `N(value)` treats blank/non-numeric values as zero; import parsing must validate values and report bad amounts rather than silently coercing them.
- `IFERROR(...,"")` hides lookup failures as blanks. The app should show an actionable lookup/import error rather than use a blank as successful data.
- Excel totals subtract discount without a zero floor, while `FeeService.calculate` clamps charges to zero. This difference must be decided and tested.
- Excel month status compares the payment amount for that month with that month's charge even if the rolling balance still includes old arrears. The app's current status instead reflects per-fee balance and due date.
- The workbook's 12-month card and monthly statement are based on the session start month, not necessarily January–December.

## 4. Reports, print layout, validation, and workbook metadata

| Excel feature | Status | Notes |
|---|---|---|
| Student balance/defaulter filter | Partly in app | App dues/overdue query is related; no equivalent class/session report. |
| Monthly Bills generator | Partly in app | App has bulk generation and class selection, but not the workbook's per-student fee + transport + discount formula. |
| Bills ledger and total | Partly in app | Active fee records and balances exist; bill heads/row remarks differ. |
| Payments/receipt ledger | Partly in app | Payment history exists; workbook has receipt number and month key; app adds method/void metadata. |
| Print Cards | Partly/Missing | Workbook prints one student per page with Parent Copy and School Copy, selected month/class, optional single admission number, and a 12-month ledger. App prints batch vouchers four per A4 page and has receipt PDFs. |
| Student Statement | Missing | Includes 12 months for a selected session and 16 annual summary rows (`FirstYear` through `FirstYear + 15`); no matching app report. |
| Daily/monthly collection, class-wise summary | Missing | No matching app reports found. |
| Excel import / Excel export | Missing | No fee workbook import or fee report export found. |

Workbook layout/metadata facts that affect implementation:

- All eight sheets are visible; no hidden sheets. Hidden columns are `Print Cards!J` and `Student Statement!Z`; both contain helper formulas and are not user data.
- Data validations: `Print Cards!L4` uses `ClassList`; `Students!D2:D1001` uses `ClassList`; `Students!L2:L1001` allows `Active,Left`; `Students!A2:A1001` uses `COUNTIF` to reject duplicate admission numbers; `Bills!D2:D20000` uses `ClassList`.
- No merged cells or conditional-formatting rules were found.
- Money is formatted as whole numbers (`#,##0;-#,##0;"-"`) without a currency symbol or decimal places. Dates use `dd-mmm-yyyy`; month fields use `mmm-yyyy`.
- `Print Cards` print area is `A1:H3840`, portrait A4, fit-to-width 1, with 0.3-inch left/right/top and 0.25-inch bottom margins. `Student Statement` prints `A1:L45`, one page wide and high. These are distinct from the app's current four-vouchers-per-A4-page PDF.
- `Read Me` says the monthly fee card is due by the 10th, but `Bills` has a Bill Date, not a per-row due-date field. The exact overdue-date rule is therefore not explicit in the source data.

## 5. Data and behavior risks

1. **Likely template data, not production data.** The workbook contains only two populated student rows, both marked `EXAMPLE - delete`, 16 bill rows, and 13 payment rows. It cannot support the requested five-student comparison or a real import unless the client confirms this is the live workbook. Formula templates extend to 1,000 students and 20,000 bill/payment rows, but those empty rows are not records.
2. **Admission numbers are numeric in the samples.** Importing as numbers can remove leading zeros; app matching should normalize/retain them as text and detect duplicates.
3. **Payment vs arrears semantics need confirmation.** Sample student 1002 has an opening balance of 3,000; a May bill of 1,700 and May payment of 2,700 leave a 2,000 balance. The workbook counts the whole payment against that month's card and reduces the rolling arrears. Confirm how this should map to fee-linked payments and any overpayment/advance.
4. **Opening balance is not a normal monthly bill.** It participates in student balance, card arrears, and statement opening balance. A database representation must preserve this distinction and avoid double counting on import.
5. **No per-row due date.** The workbook has a bill date and a text instruction to pay by the 10th. The app uses due dates to calculate Overdue; migration must define a rule rather than infer one.
6. **Discount edge case.** Excel can produce a negative total if discount exceeds charges; app calculation clamps at zero. The workbook has no validation preventing that case.
7. **Fee-head data would be flattened by current records.** Bills have six charge columns plus discount. Importing them as one `Other`/generic fee loses category reports and the Print Cards/Student Statement breakdown.
8. **Month values have two meanings.** Bills' Month is the billed month; Payments' For Month is the card/month credited. Payment date can be in a different month. They must not be conflated.
9. **No payment method in the source.** Existing historical rows cannot supply one; any imported method must remain unknown rather than be guessed.
10. **Receipt numbers are numeric and manually entered.** The workbook does not document a uniqueness scope or reset policy; the app currently has no dedicated receipt-number constraint.
11. **No explicit sibling rule or fine head.** There is a monthly discount and a generic Others head, but no sibling-concession formula or separate fine column. The app separately has a discipline fine flow; it is not an Excel fee rule.
12. **Class is stored as text in bills.** App classes are relational IDs; historical class snapshots and class renames need careful matching.
13. **Workbook has no currency marker.** Whole-number formatting does not establish currency or whether decimal subunits are ever valid.
14. **Source formulas use cached values.** After any workbook edits Excel must recalculate before cached outputs are reliable; import should use source values and independently validate totals.

## 6. Client questions before schema approval

1. Is `client_fees.xlsx` the client's current live workbook or a sample/template? If it is a template, provide the current production workbook with real students, bills, payments, and receipts. The current file has only two example students, so the five-student check is blocked.
2. What is the currency, smallest unit, and rounding policy? Are all fees whole currency units, or can amounts have decimals?
3. What does Opening Balance represent (all debt before app start, or only the balance at the start of a selected academic session)? Should it be editable after import?
4. Should “For Month” remain the month selected on the fee card, with excess payment reducing older arrears as the statement formula does, or should payments be allocated to the oldest unpaid fee? Should genuine overpayments become student credit/advance?
5. Should a bill's due date be the 10th of its month (as the note suggests), another fixed day, or manually selected? How should past due dates migrate?
6. Are monthly fee, transport, and discount recurring student-specific amounts, class-specific amounts, or both? When a fee change is made, should it affect only future bills?
7. Can one student/month have multiple bill rows or fee heads? The workbook allows several heads in a row and manual extra rows; current DB uniqueness is one student per voucher month.
8. Should the named fee heads be exactly Monthly Fee, Admission Fee, Exam Fee, Transport, Copies, and Others? Can the school add/rename heads?
9. Are discounts only amounts, or are sibling concessions/rules required? Should a discount apply to one head or the whole bill?
10. Are fines required beyond the workbook's `Others` field? If so, what triggers them and how are they reversed?
11. Should new payments capture a payment mode even though Excel does not? What should happen to the method for imported historical payments?
12. What is the receipt-number format, uniqueness scope, and sequence/reset policy? Must existing numeric receipt numbers be preserved?
13. Should students marked `Left` remain in search, statements, imports, and historical balances?
14. Should the app reproduce the workbook's two-copy A4 fee card and 12-month ledger exactly, or may its PDF layout be modernized while preserving all figures?
15. Can the client provide the school logo and confirm the exact school name/address/phone and default due-date note?

## 7. Checkpoint 1 decision

**No application code or schema changes have been made.** The database schema proposal is Phase 4 and will begin only after approval of this gap analysis. Please review this document and confirm whether to proceed to Phase 4, with any corrections and answers to the blocking workbook/data questions above.
```

Applying this exact new file now. 
