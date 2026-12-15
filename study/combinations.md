# How much support can disappear?

I tested all 2,460 combinations of retained and missing report handles across the 30 cases. Each question uses only the reports that support its centrally active reasons. The empty withdrawal and the loss of all those reports are included. I do not assign chances to these combinations.

I started from the exported native parent links. For each case, removing a set of report handles disables every reason with at least one of those ancestors. I applied the decision rule again in Python. As a check I also derived support directly from the case records for every combination. All central, relevant single-report and named family results agree with Rust. These additional combinations are an audit of the graph export. They are excluded from the native replay counts.

A minimal loss changes the letter or its strength, and no proper subset of that loss does. The table gives a shortest example per question, breaking ties by source name. The count includes all minimal losses. Removing an additional source can reverse the effect. A source can support both sides. Two handles can also describe one study. Treat correlated losses together where appropriate. Losing evidence for a claim never proves its converse.

In 25 cases losing one report suffices. In 5 cases every single withdrawal leaves the grade intact. The [complete register](subsets.tsv) preserves all unchanged results. The references in the example column give the reports removed together.

## Two different challenges

**Without numerical conditions** removes all centrally active reasons whose support includes a datum, effect or income screen. That removes 50 of 89 active reasons. The result changes on 18 questions. The column also removes logical coverage tests such as the existence of an applicant. Some surviving interpretations still draw on quantitative findings in prose. It measures reliance on the coded arithmetic and gates. Empirical evidence matters in both columns.

**Both** admits all supported rival reasons as tentative alongside the central ones. It changes 27 grades. **Rival** uses the native test that replaces the tentative central arguments. Keeping both sides visible can yield X. Some accounts are logically incompatible. I use this to test how I resolve disputes. It would be a mistake to forecast this combination.

| ID | Final | Reports | Minimal losses | Shortest example | Numerical / active | Without numerical conditions | Both | Rival |
|---|---|---|---|---|---|---|---|---|
| [072](traces/072.md) | D | 4 | 3 | [aboriginal0](<https://www.nzcer.org.nz/sites/default/files/downloads/Te%20Ahu%20o%20te%20Reo%E2%80%94Overview%20Report%20%28English%29.pdf#page=18>) → B | 0/2 | D | X | B |
| [053](traces/053.md) | B | 5 | 4 | [cit0](<https://www.govt.nz/browse/passports-citizenship-and-identity/nz-citizenship/citizenship-test/>) → X | 3/3 | X | D | D |
| [073](traces/073.md) | B | 4 | 4 | [civicroll2](<https://www.journal.mai.ac.nz/system/files/MAIJrnl_6_2_Nissen_Final.pdf#page=7>) → D | 1/2 | D | D | D |
| [022](traces/022.md) | D | 5 | 1 | [path0](<https://www.climatecommission.govt.nz/reports-and-evidence/publications/2026-monitoring-report-emissions-reduction/>) → B | 1/3 | D | D | B |
| [083](traces/083.md) | D | 6 | 2 | [empirical0](<https://www.stats.govt.nz/reports/error-notification-for-household-income-and-living-survey-hils-data-for-year-ended-june-2025/>) + [fin0](<https://valtioneuvosto.fi/en/-/1271139/perustulokokeilun-tulokset-tyollisyysvaikutukset-vahaisia-toimeentulo-ja-psyykkinen-terveys-koettiin-paremmaksi>) → B | 2/4 | D | X | B |
| [019](traces/019.md) | D | 7 | 6 | [annual0](<https://www.stats.govt.nz/information-releases/household-income-and-housing-cost-statistics-year-ended-june-2025/>) + [healthdata0](<https://www.health.govt.nz/publications/annual-update-of-key-results-202425-new-zealand-health-survey>) → B | 3/4 | B | X | B |
| [038](traces/038.md) | X | 4 | 4 | [backlog1](<https://www.publicservice.govt.nz/news/latest-workforce-data-released-2026>) → B | 1/3 | B | X | C |
| [010](traces/010.md) | B | 5 | 3 | [league0](<https://pubmed.ncbi.nlm.nih.gov/33288617/>) → A | 1/3 | B | D | D |
| [059](traces/059.md) | A | 5 | 2 | [msp0](<https://www.legislation.govt.nz/act/public/2026/66/en/latest/?active_tab=legislation_content>) → B | 3/3 | X | D | D |
| [017](traces/017.md) | D | 5 | 4 | [assessrct0](<https://nifu.brage.unit.no/nifu-xmlui/bitstream/handle/11250/3177287/s00148-025-01060-z.pdf?isAllowed=y&sequence=1#page=1>) + [quiz0](<https://www.tandfonline.com/doi/full/10.1080/13803611.2024.2363831>) → B | 2/3 | B | B | B |
| [046](traces/046.md) | D | 4 | 3 | [houses0](<https://www.hud.govt.nz/stats-and-insights/the-government-housing-dashboard/social-housing-register>) → X | 3/3 | X | X | B |
| [012](traces/012.md) | D | 2 | 2 | [edu0](<https://www.education.govt.nz/parents-and-caregivers/schools-year-0-13/parent-portal/relationships-and-sexuality-education>) → X | 0/2 | D | B | B |
| [009](traces/009.md) | C | 5 | 5 | [defencebudget0](<https://www.beehive.govt.nz/sites/default/files/2026-05/Factsheet%20-%20Budget%202026%20Defence%20Funding.pdf#page=1>) → D | 1/2 | D | D | D |
| [034](traces/034.md) | B | 4 | 2 | [cans1](<https://schoolofcities.utoronto.ca/wp-content/uploads/2026/09/SofC-Policy-Brief-6-Foreign-Buyer-Taxes-and-the-Rental-Affordability-Gap.pdf#page=1>) → D | 2/3 | B | D | D |
| [054](traces/054.md) | A | 4 | 2 | [visa0](<https://www.immigration.govt.nz/process-to-apply/applying-for-a-visa/providing-evidence-and-documents-to-support-your-visa-application/english-language-requirements/english-language-requirements-for-an-accredited-employer-work-visa/>) → D | 2/3 | A | D | D |
| [039](traces/039.md) | B | 5 | 3 | [closebooks0](<https://pubmed.ncbi.nlm.nih.gov/40577210/>) → X | 3/3 | X | X | D |
| [025](traces/025.md) | D | 5 | 3 | [biodiv0](<https://pubmed.ncbi.nlm.nih.gov/24866419/>) → B | 0/3 | D | X | B |
| [041](traces/041.md) | D | 5 | 3 | [oral0](<https://www.workandincome.govt.nz/eligibility/health-and-disability/dental-treatment>) → B | 1/3 | D | X | B |
| [087](traces/087.md) | D | 5 | 2 | [capital0](<https://www.ird.govt.nz/-/media/project/ir/home/documents/about-us/high-wealth-research-project/hwi-research-project/factsheets-supporting-hwi-report/tax-and-the-economic-income-of-the-wealthy.pdf?modified=20230420234159#page=1>) → B | 3/3 | X | B | B |
| [067](traces/067.md) | D | 4 | 2 | [case0](<https://www.courtsofnz.govt.nz/assets/cases/2018/MR-2018-NZSC-122.pdf#page=2>) + [ordinance0](<https://waitangitribunal.govt.nz/en/reports-and-documents?Sort=wai-asc&Type=reports&start=190>) → B | 2/3 | D | X | B |
| [081](traces/081.md) | D | 9 | 9 | [supp1](<https://msd.govt.nz/documents/about-msd-and-our-work/publications-resources/evaluation/family-packages/2021/2021-findings-on-accommodation-supplement.pdf#page=2>) → B | 2/3 | B | X | B |
| [014](traces/014.md) | B | 4 | 2 | [academic0](<https://web-assets.education.govt.nz/s3fs-public/2025-03/Supplementary-Analysis-Report-final-year-fees-free.pdf?VersionId=TO0LzZcoh_hszm.pvSZDlXP9ORMymZZL#page=9>) → D | 1/3 | D | X | D |
| [051](traces/051.md) | X | 5 | 5 | [imm0](<https://www.treasury.govt.nz/sites/default/files/2024-05/pc-inq-is-overview-immigration-fit-for-the-future.pdf#page=1>) → D | 2/3 | B | X | D |
| [064](traces/064.md) | B | 4 | 2 | [pun1](<https://www.ojp.gov/library/publications/juvenile-transfer-and-specific-deterrence-hypothesis-systematic-review-and>) + [yso1](<https://www.legislation.govt.nz/act/public/1989/0024/latest/DLM150486.html>) → D | 1/3 | B | X | D |
| [055](traces/055.md) | D | 6 | 3 | [deal0](<https://www.employment.govt.nz/news-and-updates/employment-relations-act-changes-take-effect-today>) → X | 2/4 | X | B | B |
| [090](traces/090.md) | B | 7 | 5 | [capnz1](<https://www.legislation.govt.nz/bill/government/2026/340/en/latest/>) → D | 1/3 | D | D | D |
| [058](traces/058.md) | D | 9 | 5 | [diff0](<https://www.aeaweb.org/conference/2018/preliminary/paper/DSbE66Rs#page=1>) → C | 2/3 | D | B | B |
| [061](traces/061.md) | D | 5 | 3 | [banmodel0](<https://tobaccocontrol.bmj.com/content/tobaccocontrol/33/e2/e173.full.pdf#page=7>) → A | 2/3 | A | X | A |
| [048](traces/048.md) | D | 3 | 2 | [rent0](<https://www.tenancy.govt.nz/rent-bond-and-bills/rent/increasing-rent/>) → B | 2/3 | B | B | B |
| [095](traces/095.md) | B | 9 | 7 | [bus0](<https://nzta.govt.nz/assets/resources/public-transport-quarterly-insights-report/Public-transport-quarterly-insights-December-2025-update.pdf#page=9>) → D | 1/3 | C | D | D |

## Where the single losses mislead

For [the income floor](traces/083.md), loss of the corrected NZ figures leaves a separate care argument intact. Loss of the Finnish trial leaves the hardship argument intact. Removing both changes D to B. Losing the US transfer estimate alongside the Finnish trial does the same. These are the only two minimal sets for this question.

For [school meals](traces/019.md), withdrawing the meal records alone can still leave the case against relying on an income screen. That safeguard disappears with the household evidence. For [assessments](traces/017.md), removing both the Norwegian comparison and the pooled classroom evidence gives B. Removing the Norwegian comparison and the teacher development trial instead gives X because the cost objection also loses support.

For [Te Tiriti](traces/067.md) the concession example and the separate argument for collective redress can each support more explicit duties. Losing the case and the Tribunal record together gives B. For [youth sanctions](traces/064.md) a defence of individual proportionality survives loss of the overseas studies. Taking away that reason and the evidence on later harm together leaves the claim for immediate protection. That B becomes D. It still does not establish the marginal value of harsher sentences.

## Why two strong answers can reverse

[Work visas](traces/054.md) and [move-on orders](traces/059.md) both go from A to D under the combined test. That is a warning about the meaning of strong. In the former case the challenger promotes a serious risk in some jobs to an argument for compulsory examination of every applicant. It has to show why equivalent evidence fails even for someone already educated in English. In the latter the challenger assumes safe placement for every affected sleeper in acute danger. The wording and current conditions give no such assurance. I retain the strong objections given the actual scope. The rule would overstate my confidence if read as a prediction across possible designs.

In [dentistry](traces/041.md) the displacement of urgent treatment is possible under the intended design. Accepting a severe version of it alongside the clinical benefit changes D to X. I would check urgent wait times and completion before scaling up. In [climate policy](traces/022.md) the result stays D when I merely add the leakage risk at the care level. If leakage really cancels the reductions, the higher-level harm argument also fails. Replacing the central assumptions in the rival test then gives B. These are different challenges.

[Decisions](guide.md) · [Audit](audit.md) · [Full local register](subsets.tsv)
