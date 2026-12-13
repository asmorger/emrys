//// The text of a brief for a test: a brief with each section of both parts
//// written, and only the facts that a test changes. A test names what it
//// depends on, and not the 30 lines around it.
////
////     brief_text.written() |> brief_text.at("accepted") |> brief_text.file

/// A brief "x" with each section written.
pub opaque type BriefText {
  BriefText(status: String, feature: String, architecture: Bool)
}

/// A draft of no feature ("Feature: none"), with "Architecture: no".
pub fn written() -> BriefText {
  BriefText(status: "draft", feature: "none", architecture: False)
}

/// The brief at this status.
pub fn at(brief: BriefText, status: String) -> BriefText {
  BriefText(..brief, status:)
}

/// The brief of this feature.
pub fn of_feature(brief: BriefText, id: String) -> BriefText {
  BriefText(..brief, feature: id)
}

/// The brief with "Architecture: yes".
pub fn with_architecture(brief: BriefText) -> BriefText {
  BriefText(..brief, architecture: True)
}

/// The text of the brief.
pub fn text(brief: BriefText) -> String {
  "# Brief: t\n\nStatus: "
  <> brief.status
  <> "\nFeature: "
  <> brief.feature
  <> "\n\n## Why\nx\n\n## Done when\nx\n\n## Goals\n- g\n\n## Non-goals\n- n\n\n## Examples from the domain\n| S | I |\n|---|---|\n| s | i |\n\n## Verified facts\n| F | H |\n|---|---|\n| f | c |\n\n## Stacks\n- Engine: yes\n- Contract: no\n- Client: no\n\n## Review triggers\n- Architecture: "
  <> case brief.architecture {
    True -> "yes"
    False -> "no"
  }
  <> "\n- Breaking: no\n"
}

/// The file of the brief: its path, docs/briefs/x.md, and its text.
pub fn file(brief: BriefText) -> #(String, String) {
  #("docs/briefs/x.md", text(brief))
}
