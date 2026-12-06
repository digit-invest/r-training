/* Correction instantanée des quiz créés avec outils/quiz.R */
document.addEventListener("DOMContentLoaded", function () {
  var champs = document.querySelectorAll("select.quiz-qcm, input.quiz-libre");
  var score = document.createElement("div");
  score.id = "quiz-score";
  document.body.appendChild(score);
  function majScore() {
    score.textContent = "Score : " + document.querySelectorAll(".quiz-juste").length +
      " / " + champs.length;
  }
  function marquer(el, juste) {
    el.classList.remove("quiz-juste", "quiz-faux");
    if (juste !== null) el.classList.add(juste ? "quiz-juste" : "quiz-faux");
    majScore();
  }
  document.querySelectorAll("select.quiz-qcm").forEach(function (s) {
    s.addEventListener("change", function () {
      marquer(s, s.value === "" ? null : s.value === "1");
    });
  });
  document.querySelectorAll("input.quiz-libre").forEach(function (i) {
    i.setAttribute("autocomplete", "off");
    i.addEventListener("input", function () {
      var v = i.value.trim().toLowerCase();
      var attendu = JSON.parse(i.dataset.reponses);
      marquer(i, v === "" ? null : attendu.indexOf(v) >= 0);
    });
  });
  majScore();
});
