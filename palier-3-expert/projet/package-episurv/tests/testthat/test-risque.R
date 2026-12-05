test_that("risque_relatif : valeur connue", {
  r <- risque_relatif(20, 80, 10, 90)
  expect_equal(r$rr, 2)
  expect_true(r$ic_bas < 2 && r$ic_haut > 2)
})

test_that("risque_relatif : RR = 1 sans association", {
  expect_equal(risque_relatif(10, 90, 10, 90)$rr, 1)
})

test_that("risque_relatif : cas limites", {
  expect_warning(r <- risque_relatif(0, 10, 5, 5), "non estimable")
  expect_true(is.na(r$rr))
  expect_error(risque_relatif(-1, 1, 1, 1), "positifs")
})
