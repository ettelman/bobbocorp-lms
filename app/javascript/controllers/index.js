// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "controllers/application"
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"
eagerLoadControllersFrom("controllers", application)
import CodeCopyController from "controllers/code_copy_controller"
application.register("code-copy", CodeCopyController)

// Quiz controllers
import QuizQuestionController from "controllers/quiz_question_controller"
application.register("quiz-question", QuizQuestionController)

// Register the markdown editor controller
// import MarkdownEditorController from "controllers/markdown_editor_controller"
// application.register("markdown-editor", MarkdownEditorController)

import { MarksmithController, ListContinuationController } from "@avo-hq/marksmith"

application.register("marksmith",          MarksmithController)
application.register("list-continuation",  ListContinuationController)