test_that("detecter_exces repere une epidemie injectee", {
  set.seed(42)
  t <- 1:260
  y <- rpois(260, exp(2.5 + 0.5 * sin(2 * pi * t / 52)))
  y[220:223] <- y[220:223] + 40
  res <- detecter_exces(y, reference = t <= 208)
  expect_named(res, c("cas", "attendu", "seuil", "alerte"))
  expect_true(all(res$alerte[220:223]))
  expect_lt(mean(res$alerte[t <= 208]), 0.1)
})

test_that("detecter_exces verifie ses arguments", {
  expect_error(detecter_exces("a", TRUE), "numerique")
  expect_error(detecter_exces(1:10, rep(TRUE, 5)), "meme longueur")
  expect_error(detecter_exces(1:60, rep(TRUE, 60)), "deux cycles")
})
