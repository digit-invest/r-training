test_that("seuil_epidemique : quantile et moyenne + k ET", {
  x <- 1:10
  expect_equal(seuil_epidemique(x, quantile = 0.5), 5.5)
  expect_equal(seuil_epidemique(x, methode = "moyenne_et", k = 0), 5.5)
  expect_error(seuil_epidemique(1:2), "au moins 3")
})

test_that("alerte_consecutive detecte les series", {
  x <- c(100, 190, 200, 210, 150, 185)
  expect_equal(alerte_consecutive(x, 180, 2), c(FALSE, FALSE, TRUE, TRUE, FALSE, FALSE))
  expect_equal(alerte_consecutive(c(NA, 200), 180, 1), c(FALSE, TRUE))
})
