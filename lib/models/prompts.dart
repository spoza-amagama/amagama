/// Spoken instructions, so a child who can't read yet can use every screen.
/// The wording lives in assets/data/prompts.json; the clips are made by
/// tool/make_prompt_audio.py. Pure Dart so tests can check both.
enum Prompt {
  home,
  locked,
  learn,
  learnNudge,
  learnReady,
  quiz,
  tryAgain,
  hint,
  storyNew,
  storyYourTurn,
  storyDone,
  storybook,
}
