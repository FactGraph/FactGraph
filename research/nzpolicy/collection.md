# First evidence checkpoint

15 December 2026. The first 15 rows of the [request log](first-requests.csv) include five calls to plan, implement and review the rules. The other ten collected shared observations and evidence for the first nine questions in survey order. The table records the API status. The first review returned only a progress message despite its completed status. The follow-up supplied the code.

The runner reported an error at a planned spending checkpoint. All 15 requests had saved replies and usage records. No call was outstanding. We kept those replies and resumed at question 017. To leave time and money for the modelling and the independent checks, the remaining searches may use up to eight turns per question. The initial limit was twelve. Each turn can include multiple search calls. This difference in research effort could affect coverage. No answers have been scored.

## Screening before use

The first ten evidence packets contained 366 candidate records. Thirteen had no value and seven lacked an unambiguous publication date. A repeated identifier affected two more rows. These checks alone cannot establish that a claim is correct or that a cited document was available by the cutoff.

The identifier collision involved the estimated population on 30 June 2026. Questions 022 and 083 used the same identifier. Question 038 and the shared packet used two more names for the same 5,357,300 people. All four point back to [one Stats NZ estimate](https://www.stats.govt.nz/information-releases/national-population-estimates-at-30-june-2026/). Treat that estimate as one shared input. Withdrawing it should affect every calculation that depends on it.

The response hashes cover the UTF-8 text returned by the API, with a newline between successive text blocks. They let us check the research archive later. They do not authenticate the cited publications.

## After the last question

The [request log](first-requests.csv) now covers all 36 calls through the end of evidence collection. Each question has a packet and a further packet covers shared inputs. All 31 evidence calls finished. Within those calls the service recorded 529 searches, 197 page opens and 58 searches within pages. Three more attempts to open pages failed. The CSV counts completed actions only. Two failures occurred on question 053 and one on 054.

The API receipts date all 31 evidence calls to 15 December 2026 UTC. Of the 922 records that passed the first screen, 791 put 2 November in the retrieval field. That was the cutoff in UTC. It would be misleading to imply that we had seen those pages then. We preserved the responses and used the API call date in the working copies. That date tells us when the service returned a reference. It tells us nothing about when a search index cached the page.

| Check in order | Rows remaining |
| --- | ---: |
| Read the 31 packets | 1,027 |
| Require a value, a readable date within the cutoff and a unique identifier | 922 |
| Match a URL in a completed search action for the same packet | 876 |
| Set aside ten more records with uncertain dates or versions | 866 |
| Remove 26 overlapping records in favour of shared inputs | 840 |

The first screen flagged 62 missing values and 51 missing or ambiguous dates. Some rows failed both checks. Two rows shared an identifier. The URL check ignores fragments, leading www and trailing slashes. It decodes escaped paths and keeps query strings. A match can come from a search result alone. A missing match can reflect a redirect. Neither tells us whether the document supports the claim.

One candidate came close to the cutoff. The [Jobseeker Support page](https://www.workandincome.govt.nz/on-a-benefit/obligations/obligations-for-getting-jobseeker-support.html) displays 2 November 2026 and describes the usual expectation of at least 30 hours a week. It gives an exception for people whose health or disability prevents full-time work. A model treating 30 hours as universal would misread the source.

All 30 questions still have candidates. Six remain in the smallest packet. We still have to check which figures the models actually use, which reports share a source and whether each version was available in time. No answers have been scored.

A second pass set aside 38 more overlaps. One example is the median hourly wage in the minimum wage packet. The [income release](https://www.stats.govt.nz/information-releases/labour-market-statistics-income-june-2026-quarter/) already supplies that number in the shared packet. Its figure for weekly government transfers measures income from one source. Treating that amount as a household’s entire income would require a separate argument.

The Rust date check also set aside the Jobseeker page. Its timestamp lacks a time zone. The current code requires an offset or UTC time for 2 November. That leaves 801 candidates before adding the [separately checked GDP figure](denominator.md). Further review may change the list.
