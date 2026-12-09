// Figure-rendering functions for AIFo's heavy (kNN/ML colormesh) diagrams.
// Each is compiled in its OWN typst process to isolate RAM, then embedded in
// doc.typ via `image()`. Thin per-figure wrappers (sNN.typ) set the page size
// and call one of these.
// NOTE: must NOT import ../shared.typ (importing executes its whole body ~13GB).
// All data + helpers live in the light ./_data.typ (let-definitions only).
#import "../../lib.typ": *
#import "./_data.typ": *

// W10B S8: three one-vs-rest kNN decision regions.
#let fig-s8() = {
  let sx = w10-ix
  let sy = w10-iy
  let sl = _irlabs
  let sc = sl.map(l => color-cycle.at(l))
  let species = ("setosa", "versicolor", "virginica")
  let k = 15
  grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    ..range(3).map(pos => {
      let ybin = sl.map(l => if l == pos { 1.0 } else { 0.0 })
      let (gx, gy, z) = knn-mesh(w10-pts, ybin, k, (0.5, 7.2), (0.0, 2.8), 20)
      diagram2dbx(
        width: 11em,
        height: 9em,
        xlabel: "petal length (cm)",
        ylabel: "petal width (cm)",
        title: [#species.at(pos) vs rest],
        lq.colormesh(
          gx,
          gy,
          z,
          map: (
            colors.comment.transparentize(80%),
            colors.red.transparentize(80%),
          ),
          min: 0,
          max: 1,
          z-index: 1,
        ),
        lq.scatter(sx, sy, size: 3.5pt, color: sc),
      )
    }),
  )
}

// W10B S23: scaling changes the 5 nearest neighbours (no scaler vs StandardScaler).
#let fig-s23() = {
  let xmm = w10-sepl.map(x => x * 10)
  let ycm = w10-pw
  let labs = _irlabs
  let col = labs.map(l => color-cycle.at(l))
  let sm = xmm.sum() / xmm.len()
  let ss = calc.sqrt(xmm.map(x => (x - sm) * (x - sm)).sum() / xmm.len())
  let pm = ycm.sum() / ycm.len()
  let ps = calc.sqrt(ycm.map(x => (x - pm) * (x - pm)).sum() / ycm.len())
  let star = (62.0, 0.3)
  let stz = ((62.0 - sm) / ss, (0.3 - pm) / ps)
  let rawn = _nearest-idx(xmm.zip(ycm), star, 5)
  let scn = _nearest-idx(zscore(xmm).zip(zscore(ycm)), stz, 5)
  let pane = raw => {
    let (xs, ys, nei, qx, qy, xl, yl) = if raw {
      (
        xmm,
        ycm,
        rawn,
        star.at(0),
        star.at(1),
        "sepal length (mm)",
        "petal width (cm)",
      )
    } else {
      (
        zscore(xmm),
        zscore(ycm),
        scn,
        stz.at(0),
        stz.at(1),
        "sepal length (std)",
        "petal width (std)",
      )
    }
    let sx = nei.map(i => xs.at(i))
    let sy = nei.map(i => ys.at(i))
    let gxr = (calc.min(..xs) - 0.2, calc.max(..xs) + 0.2)
    let gyr = (calc.min(..ys) - 0.2, calc.max(..ys) + 0.2)
    let (gx, gy, z) = knn-mesh(xs.zip(ys), labs, 5, gxr, gyr, 20)
    diagram2dbx(
      width: 11em,
      height: 9em,
      xlabel: xl,
      ylabel: yl,
      title: [#if raw { [no scaler] } else { [StandardScaler] }],
      lq.colormesh(
        gx,
        gy,
        z,
        map: (color-cycle.at(0), color-cycle.at(1), color-cycle.at(2)),
        min: 0,
        max: 2,
        z-index: 1,
      ),
      lq.scatter(xs, ys, size: 3pt, color: col),
      lq.scatter(
        sx,
        sy,
        size: 3.5pt,
        color: nei.map(i => col.at(i)),
        stroke: colors.red + 1pt,
      ),
      lq.place(qx, qy, text(size: 1.2em)[★]),
    )
  }
  grid(
    columns: (1fr, 1fr),
    align: center,
    pane(true), pane(false),
  )
}

// W10B S25..30: how k shapes the decision regions (k = 1, 5, 15, 99).
#let fig-s25() = {
  let x0 = calc.min(..w10-ix) - 0.3
  let x1 = calc.max(..w10-ix) + 0.3
  let y0 = calc.min(..w10-iy) - 0.3
  let y1 = calc.max(..w10-iy) + 0.3
  grid(columns: (1fr, 1fr, 1fr, 1fr), ..(1, 5, 15, 99).map(k => {
      let (gx, gy, z) = knn-mesh(w10-pts, _irlabs, k, (x0, x1), (y0, y1), 20)
      diagram2dbx(
        width: 10em,
        height: 10em,
        title: [$k = #k$],
        lq.colormesh(
          gx,
          gy,
          z,
          map: (color-cycle.at(0), color-cycle.at(1), color-cycle.at(2)),
          min: 0,
          max: 2,
          z-index: 1,
        ),
        lq.scatter(w10-ix, w10-iy, size: 2.5pt, color: _irlabs.map(
          l => color-cycle.at(l),
        )),
      )
    }))
}

// W12A S32: three unlimited-depth trees on bootstrap samples.
#let fig-s32() = {
  let pane = seed => {
    let idx = suiji
      .integers(suiji.gen-rng-f(seed), low: 0, high: 150, size: 150)
      .at(1)
    let Xb = idx.map(i => _i2pts.at(i))
    let yb = idx.map(i => _i2labs.at(i))
    let uniq = ()
    for i in idx { if not uniq.contains(i) { uniq.push(i) } }
    let seen = uniq.len()
    let fitted = (mltyp.decision-tree-classifier(max-depth: none).fit)(Xb, yb)
    let (gx, gy, z) = meshgrid(fitted, (0.5, 7.2), (0.0, 2.8), 30)
    diagram2dbx(
      width: 10.5em,
      height: 8.5em,
      title: [$n$ = #seen / 150 drawn],
      lq.colormesh(
        gx,
        gy,
        z,
        map: (color-cycle.at(0), color-cycle.at(1), color-cycle.at(2)),
        min: 0,
        max: 2,
        z-index: 1,
      ),
      lq.scatter(
        Xb.map(p => p.at(0)),
        Xb.map(p => p.at(1)),
        size: 3pt,
        color: yb.map(l => color-cycle.at(l)),
      ),
    )
  }
  grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    pane(1), pane(2), pane(3),
  )
}

// W12A S9: single depth-3 decision tree.
#let fig-s9() = {
  w12-class-pane(
    mltyp.decision-tree-classifier(max-depth: 3),
    _i2x,
    _i2y,
    [decision tree, depth $3$],
    "petal length (cm)",
    "petal width (cm)",
    (0.5, 7.2),
    (0.0, 2.8),
  )
}

// W12A S25: comparing decision boundaries (tree / logistic / kNN).
#let fig-s25w12() = {
  grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    w12-class-pane(
      mltyp.decision-tree-classifier(max-depth: 3),
      _i2x,
      _i2y,
      [decision tree],
      "petal length",
      "petal width",
      (0.5, 7.2),
      (0.0, 2.8),
    ),
    w12-ovr-pane(
      _i2x,
      _i2y,
      [logistic regression],
      "petal length",
      "petal width",
      (0.5, 7.2),
      (0.0, 2.8),
    ),
    w12-knn-pane(
      _i2x,
      _i2y,
      [$k$NN, $k = 15$],
      "petal length",
      "petal width",
      (0.5, 7.2),
      (0.0, 2.8),
      15,
    ),
  )
}

// W12B S17: bagging (all features) vs random forest (sqrt).
#let fig-s17() = {
  grid(
    columns: (1fr, 1fr),
    align: center,
    w12-class-pane(
      mltyp.random-forest-classifier(
        n-estimators: 30,
        max-features: "all",
        max-depth: 4,
        rng: suiji.gen-rng-f(1),
      ),
      _i2x,
      _i2y,
      [bagging],
      "petal length",
      "petal width",
      (0.5, 7.2),
      (0.0, 2.8),
    ),
    w12-class-pane(
      mltyp.random-forest-classifier(
        n-estimators: 30,
        max-features: "sqrt",
        max-depth: 4,
        rng: suiji.gen-rng-f(1),
      ),
      _i2x,
      _i2y,
      [random forest],
      "petal length",
      "petal width",
      (0.5, 7.2),
      (0.0, 2.8),
    ),
  )
}
