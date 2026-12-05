test_that("taux_incidence calcule le bon taux", {
  r <- taux_incidence(100, 1e5)
  expect_equal(r$taux, 100)
  expect_true(r$ic_bas < r$taux && r$taux < r$ic_haut)
})

test_that("taux_incidence concorde avec poisson.test", {
  r <- taux_incidence(37, 12000, pour = 1)
  ref <- poisson.test(37, 12000)$conf.int
  expect_equal(c(r$ic_bas, r$ic_haut), as.numeric(ref), tolerance = 1e-8)
})

test_that("taux_incidence est vectorisee et gere zero cas", {
  r <- taux_incidence(c(0, 5), c(1000, 1000), pour = 1000)
  expect_equal(nrow(r), 2)
  expect_equal(r$ic_bas[1], 0)
})

test_that("taux_incidence refuse les entrees invalides", {
  expect_error(taux_incidence(1, 0), "strictement positif")
  expect_error(taux_incidence(-1, 10), "negatif")
  expect_error(taux_incidence("a", 10), "numeriques")
  expect_error(taux_incidence(1, 10, niveau = 2), "niveau")
})

test_that("taux_standardise : population de reference identique = taux brut", {
  cas <- c(10, 20); pt <- c(1000, 1000)
  r <- taux_standardise(cas, pt, pop_ref = pt)
  expect_equal(r$taux_standardise, r$taux_brut)
  expect_error(taux_standardise(cas, pt, pop_ref = 1), "par strate")
})
