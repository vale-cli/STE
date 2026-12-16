# STE

[Vale](https://vale.sh) styles for Simplified Technical English, the
controlled language of maintenance documentation that
[ASD-STE100](https://www.asd-ste100.org) specifies. The package checks the
parts of the specification that a linter can read: sentence and paragraph
limits with the specification's own way to count words, tenses, the
passive voice, -ing forms, noun clusters, the form of a step, notes,
warnings and cautions, and, with a word list that you supply, every word
and its part of speech.

It reads [Markdown](https://docs.vale.sh/formats/markdown),
[AsciiDoc](https://docs.vale.sh/formats/asciidoc),
[reStructuredText](https://docs.vale.sh/formats/restructuredtext),
[HTML](https://docs.vale.sh/formats/html),
[Org](https://docs.vale.sh/formats/org) and
[plain text](https://docs.vale.sh/formats/text), and it tells a procedure
from descriptive text by the markup: a numbered list is a procedure, and
the specification's limits for one apply there.

This package is not affiliated with, approved by, or endorsed by ASD, and
it contains no part of the specification or of its dictionary. See
[NOTICE](NOTICE).

## Install

Requires Vale 3.32.0 or later.

```ini
StylesPath = styles
Packages = https://github.com/vale-cli/STE/releases/latest/download/STE.zip

[*.md]
BasedOnStyles = STE
```

```console
$ vale sync
```

| Style | What it checks |
| ----- | -------------- |
| `STE` | The rules on sentences, verbs, procedures, safety instructions and punctuation. Needs nothing but the package. |
| `STEDictionary` | Every word against the dictionary, and each approved word against its part of speech. Needs [your word list](#the-dictionary). |

## Rules

A rule's comment names the writing rule of ASD-STE100 Issue 9 that it helps
with, by number, so that you can read the rule itself in your own copy.

### Words

| Rule | Writing rule | What it reports |
| ---- | ------------ | --------------- |
| `STEDictionary.Approved` | 1.1, 1.4 | A word, or a form of a word, that is not in your word list or your vocabulary. Gives the approved alternative when the list has one. |
| `STEDictionary.PartOfSpeech` | 1.2 | An approved word used as another part of speech: "test the system" when "test" is a noun only. |
| `AmericanSpelling` | 1.14 | British spellings, with the American one as a fix. |
| `NounClusters` | 2.1 | More than three nouns in a row. |
| `PhrasalVerbs` | 9.3 | "Carry out", "find out", "run out of". |

### Verbs

| Rule | Writing rule | What it reports |
| ---- | ------------ | --------------- |
| `Tenses` | 3.2, 3.4 | Perfect and progressive tenses: "has removed", "is turning". |
| `Modals` | 1.1, 3.2 | "May", "might", "should", "could", "would", "shall". The list is a parameter. |
| `IngForms` | 3.5 | An -ing form of a verb that is not part of a technical name. |
| `Passive` | 3.6 | A passive with its agent or after a helping verb: "is closed by the operator", "must be replaced". A state ("the valve is closed") is left alone, as rule 3.3 allows. |
| `StepPassive` | 3.6 | Any passive in a step, where the active voice is required. A state that the step tests is left alone. |
| `ActionNouns` | 3.7 | An action given as a noun: "make an adjustment to", "gives an indication of". |

### Sentences

| Rule | Writing rule | What it reports |
| ---- | ------------ | --------------- |
| `Contractions` | 4.2 | "Don't", "isn't", "it's", with the full form as a fix. |
| `Articles` | 4.5 | A step that drops the article: "Remove cover". |
| `SentenceLength` | 6.3, 8.4 to 8.7 | A descriptive sentence of more than 25 words. |
| `ParagraphLength` | 6.6 | A paragraph of more than six sentences. |
| `Semicolons` | 8.1 | A semicolon. |
| `Repetition` | | A word written twice in a row. |

Words are counted as the specification counts them: text in parentheses
is one word, and so is a number or a hyphenated word.

### Procedures

These read the items of a numbered list.

| Rule | Writing rule | What it reports |
| ---- | ------------ | --------------- |
| `StepLength` | 5.1, 8.4 to 8.7 | A sentence of more than 20 words. |
| `OneInstruction` | 5.2 | Two commands in one sentence, unless they occur "at the same time". |
| `Imperative` | 5.3 | "You must remove", "Please close", with the command as a fix. |
| `ConditionFirst` | 5.4 | A command with "if" or "when" after it. |
| `Notes`, `NoteBlocks` | 5.5 | A command inside a note. |

### Safety instructions

| Rule | Writing rule | What it reports |
| ---- | ------------ | --------------- |
| `Safety`, `WarningBlocks`, `CautionBlocks` | 7.1 | A caution that gives a risk to people, or a warning that gives a risk to equipment only. |
| | 7.2 | A warning or caution that starts with a statement and not with a command or a condition. |
| | 7.3 | A warning or caution that gives no risk. |

`Notes` and `Safety` read a paragraph or a block quote that opens with
`Note:`, `WARNING:` or `CAUTION:`, in bold or not, and GitHub's `[!NOTE]`,
`[!WARNING]` and `[!CAUTION]`. `NoteBlocks`, `WarningBlocks` and
`CautionBlocks` read the admonitions of AsciiDoc and reStructuredText.

## The dictionary

The specification's dictionary is ASD's property, and this package does
not include it. `STEDictionary` reads a word list that you make from your
own copy. The specification is a free download:

1. Get `ASD-STE100_ISSUE9.pdf` from <https://www.asd-ste100.org>.
2. Write the word list from it, then the module the rules read. Both
   scripts come with the style:

   ```console
   $ pip install pdfplumber
   $ python3 styles/STEDictionary/import.py ASD-STE100_ISSUE9.pdf > words.txt
   $ python3 styles/STEDictionary/dictionary.py words.txt \
       > styles/config/scripts/ste_words.tengo
   ```

3. Name the style in your config:

   ```ini
   [*.md]
   BasedOnStyles = STE, STEDictionary
   ```

`import.py` reads part 2 of Issue 9 and prints how many entries it found,
to compare with the counts in the dictionary's introduction. It takes each
word, its part of speech, its other forms, and the alternatives for a word
that is not approved. It does not take meanings or examples.

The specification's copyright notice permits no reproduction or
publication of it, in whole or in part, without ASD's written authority.
Keep `words.txt` and the module for your own use and out of a public
repository, unless that notice gives your organization the right to do
more.

`words.txt` is plain text, so you can add your company's words to it or
write the whole list by hand:

```text
# word, then its approved parts of speech
cover     n
clean     adj,v
remove    v
removes   v
removed   v

# a word that is not approved, and what to use
utilize   -   use
```

The parts of speech are `n`, `v`, `adj`, `adv`, `pron`, `prep`, `conj` and
`art`. Each approved form of a word has its own line, because a form that
the dictionary does not give is not approved.

Until the module is on your `StylesPath`, Vale stops with an error that
says it is missing.

Technical names and technical verbs are the words of your own products and
field. Put them in a [vocabulary](https://docs.vale.sh/keys/vocabularies),
and `Approved` accepts them:

```ini
Vocab = Aircraft
```

Words in capitals, such as an abbreviation or a part number, and text in
code spans are not checked.

## With a coding assistant

The [Vale agent tools](https://github.com/vale-cli/agent-tools) have a
skill for this package. `/vale:ste` adds the styles, makes the dictionary
from your copy of the specification, and drafts the vocabulary of technical
nouns from your own documents. After that, the tools' edit hook checks what
the assistant writes against these rules on every edit.

## Configuration

The limits are parameters, for a project whose contract sets its own:

```ini
STE.SentenceLength[max] = 25
STE.StepLength[max] = 20

# Nouns that take no article in your documents.
STE.Articles[mass] = oil, power, torque
```

For misspelled words, add Vale's own spelling rule beside the style; it
accepts the terms of your vocabulary:

```ini
BasedOnStyles = Vale, STE
```

Turn a rule off, or change its level, as with any Vale rule:

```ini
STE.AmericanSpelling = NO
STE.ConditionFirst = suggestion
```

## What it does not check

Most of the specification asks for judgment that no pattern has. This
package reports what it can find with confidence and leaves the rest to
the writer:

- Whether an approved word has its approved meaning (rule 1.3).
- Whether a technical name is a good one, or is used in one form only
  (rules 1.5 to 1.13, 2.2, 9.4).
- Whether a paragraph has one topic and a clear order (rules 6.1 to 6.5).
- Hyphens and parentheses (rules 8.2 and 8.3).

The verb, noun and command rules use Vale's part-of-speech tagger, which
is sometimes wrong. They report at `warning` for that reason, and the
limits, which are counted, report at `error`.

## Development

`./test.sh` runs each rule's own cases with `vale test --coverage`, then
checks a maintenance page in Markdown, AsciiDoc and reStructuredText
against the golden files in `testdata/` and requires the rewrite of each
in `fixtures/clean/` to pass clean. `./test.sh -u` rewrites the golden
files. The dictionary rules run against the sample list in
`fixtures/dictionary`, which holds the words the test pages use. The
AsciiDoc and reStructuredText pages need Asciidoctor and Docutils.

## License

MIT. See [NOTICE](NOTICE) for what this package is and is not.
