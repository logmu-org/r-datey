# Date and duration arithmetic on an annual grid for R
#
# This file is licensed to you under the MIT License.
#
# Copyright (c) Tim Gordon

# Tests that functions for vectors keep the type and do not expose the clicks.

y <- datey(c(2000, 2001.5, 1999))
d <- durationy(c(1, 2.5, -3))
interval <- datey(c(2001, 2000, 2000)) %to% datey(c(2002, 2003, 2001))
types <- list(datey = y, durationy = d, datey_interval = interval)
na_types <- list(datey = NA_datey_, durationy = NA_durationy_, datey_interval = NA_datey_interval_)

test_that("`[[`, `as.list()`, `unique()` and `length<-` keep the type", {
  for (name in names(types)) {
    x <- types[[name]]
    na <- na_types[[name]]

    expect_identical(x[[2]], x[2])
    expect_identical(as.list(x), list(x[1], x[2], x[3]))
    expect_identical(lapply(x, identity), as.list(x))
    expect_identical(do.call(c, as.list(x)), x)
    expect_identical(as.list(x[0]), list())
    expect_identical(unique(c(x, x[2:3], na, na)), c(x, na))

    shorter <- x
    length(shorter) <- 2
    expect_identical(shorter, x[1:2])
    longer <- x
    length(longer) <- 5
    expect_identical(class(longer), class(x))
    expect_identical(longer[1:3], x)
    expect_identical(is.na(longer), c(FALSE, FALSE, FALSE, TRUE, TRUE))
  }
  expect_error(y[[4]])
})

test_that("names are kept", {
  x <- datey(c(2000, 2001))
  names(x) <- c("a", "b")
  expect_named(as.list(x), c("a", "b"))
  expect_identical(x[["b"]], datey(2001))
})

test_that("`is.numeric()` is `FALSE`", {
  for (x in types) expect_false(is.numeric(x))
})

test_that("grouping functions work", {
  expect_identical(vapply(y, function(x) x > datey(2000), NA), c(FALSE, TRUE, FALSE))

  labels <- c("1999-01-01.0", "2000-01-01.0", "2001-07-02.375")
  expect_identical(levels(factor(y)), labels)
  expect_identical(as.vector(table(c(y, y[1]))), c(1L, 2L, 1L))
  expect_identical(names(table(y)), labels)
  expect_identical(split(1:3, y), stats::setNames(list(3L, 1L, 2L), labels))
  expect_identical(as.vector(tapply(1:3, y, sum)), c(3L, 1L, 2L))

  data <- data.frame(id = 1:4, date = c(y, y[1]))
  expect_identical(aggregate(id ~ date, data, sum)$id, c(3L, 5L, 2L))

  expect_identical(as.vector(table(interval)), c(1L, 1L, 1L))
})

test_that("sorting", {
  expect_identical(sort(y), y[c(3, 1, 2)])
  expect_identical(sort(d, decreasing = TRUE), d[c(2, 1, 3)])
  expect_identical(order(c(NA_datey_, y)), c(4L, 2L, 3L, 1L))
  expect_identical(median(y), datey(2000))
  expect_identical(median(d[1:2]), durationy(1.75))

  # By start and then by end
  expect_identical(sort(interval), interval[c(3, 2, 1)])
  expect_identical(order(c(NA_datey_interval_, interval)), c(4L, 3L, 2L, 1L))
  expect_identical(xtfrm(c(interval, NA_datey_interval_, interval[2])), c(3L, 2L, 1L, NA, 2L))
  expect_identical(sort(interval[0]), interval[0])
  expect_identical(xtfrm(NA_datey_interval_), NA_integer_)

  # `xtfrm()` must not fall back to ranking by pairwise comparison
  for (name in names(types)) expect_false(is.null(getS3method("xtfrm", name, optional = TRUE)))
})

test_that("`diff()` gives durations", {
  expect_identical(diff(y), durationy(c(1.5, -2.5)))
  expect_identical(diff(y, lag = 2), durationy(-1))
  expect_identical(diff(y, differences = 2), durationy(-4))
  expect_identical(diff(d), durationy(c(1.5, -5.5)))
  expect_identical(diff(c(y[1:2], NA_datey_)), c(durationy(1.5), NA_durationy_))
  expect_identical(diff(y[1]), durationy(1)[0])
  expect_identical(diff(y[0]), durationy(1)[0])
})

test_that("only the same type or `NA` can be assigned", {
  for (name in names(types)) {
    x <- types[[name]]
    na <- na_types[[name]]

    z <- x
    z[2] <- x[1]
    expect_identical(z, x[c(1, 1, 3)])
    z <- x
    z[[2]] <- x[[1]]
    expect_identical(z, x[c(1, 1, 3)])

    z <- x
    z[2] <- NA
    expect_identical(class(z), class(x))
    expect_identical(is.na(z), c(FALSE, TRUE, FALSE))
    expect_identical(z[2], na)
    z <- x
    z[[2]] <- NA
    expect_identical(is.na(z), c(FALSE, TRUE, FALSE))
    z <- x
    is.na(z) <- 2
    expect_identical(is.na(z), c(FALSE, TRUE, FALSE))
    # ggplot2 assigns `NA_real_` to points that are out of range
    for (numeric_na in list(NA_real_, NA_integer_)) {
      z <- x
      z[2] <- numeric_na
      expect_identical(z, c(x[1], na, x[3]))
    }
    # `quantile()` assigns an empty numeric to no elements
    z <- x
    z[c(FALSE, FALSE, FALSE)] <- numeric()
    expect_identical(z, x)
    expect_error({ z <- x; z[1:2] <- c(NA, 2010) }, "can be assigned")
    z <- x
    z[2:3] <- c(NA, NA)
    expect_identical(is.na(z), c(FALSE, TRUE, TRUE))

    others <- c(types[names(types) != name], list(2010, 5L, "2010-01-01", TRUE, NA_character_, as.Date("2010-01-01")))
    for (other in others) {
      expect_error({ z <- x; z[2] <- other[1] }, "can be assigned")
      expect_error({ z <- x; z[[2]] <- other[1] }, "can be assigned")
    }
  }
})

test_that("base R functions that assign elements still work", {
  expect_identical(unname(quantile(y, 0.5, type = 1)), datey(2000))
  expect_identical(pmax(y, datey(2000)), datey(c(2000, 2001.5, 2000)))
  expect_identical(replace(y, 1, datey(2010)), datey(c(2010, 2001.5, 1999)))
  merged <- merge(data.frame(id = 1:3, y = y), data.frame(id = 2:4, d = d), all = TRUE)
  expect_identical(merged$y, c(y, NA_datey_))
  expect_identical(merged$d, c(NA_durationy_, d))
  expect_identical(rbind(data.frame(y = y), data.frame(y = y))$y, c(y, y))
})
