import { Controller } from "@hotwired/stimulus"

// Explicitly export the controller
export default class QuizQuestionController extends Controller {
  static targets = ["typeSelect", "multipleChoiceOptions", "shortAnswerSection"]

  connect() {
    // This console log is crucial for confirming the controller is active on the page.
    console.log("QuizQuestionController connected:", this.element); 
    this.updateVisibility();
  }

  // This method is bound to the 'change' event of the typeSelect target.
  typeChanged() {
    console.log("Question type select changed.");
    this.updateVisibility();
  }

  updateVisibility() {
    // Ensure typeSelectTarget is available before accessing its value.
    if (!this.hasTypeSelectTarget) {
      console.error("typeSelect target is missing!");
      return;
    }
    const questionType = this.typeSelectTarget.value;
    console.log(`Updating visibility for question type: "${questionType}"`);

    // Default to hidden for all conditional sections.
    if (this.hasMultipleChoiceOptionsTarget) {
      this.multipleChoiceOptionsTarget.classList.add("hidden");
    } else {
      console.warn("multipleChoiceOptions target is missing!");
    }

    if (this.hasShortAnswerSectionTarget) {
      this.shortAnswerSectionTarget.classList.add("hidden");
    } else {
      console.warn("shortAnswerSection target is missing!");
    }

    // Show the relevant section.
    if (questionType === "multiple_choice") {
      if (this.hasMultipleChoiceOptionsTarget) {
        console.log("Showing multiple choice options.");
        this.multipleChoiceOptionsTarget.classList.remove("hidden");
      }
    } else if (questionType === "short_answer") {
      if (this.hasShortAnswerSectionTarget) {
        console.log("Showing short answer section.");
        this.shortAnswerSectionTarget.classList.remove("hidden");
      }
    } else {
      console.log("No specific section to show for this question type or type is blank.");
    }
  }
} 