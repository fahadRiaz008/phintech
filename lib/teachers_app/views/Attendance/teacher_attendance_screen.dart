// Legacy teacher attendance screen removed on 2026-12-15.
//
// It was no longer routed anywhere: the teacher dashboard has no
// Attendance tab any more, and attendance is marked from
// Classes -> ClassStudentsScreen, where tapping a student's
// status (or Mark All Present) auto-saves for today. Keeping this
// unrouted copy only meant maintaining a second attendance UI
// (and it overflowed at 320px / large text scale in tests).
//
// The file is kept as this comment, like lib/login/signup_view.dart,
// because pushes use an explicit file manifest and a local
// deletion may not propagate to the remote repo.
