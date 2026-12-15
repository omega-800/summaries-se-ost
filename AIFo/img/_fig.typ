#import "../../lib.typ": *
#import "./_data.typ": *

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
      width: 18em,
      height: 9em,
      xlabel: xl,
      ylabel: yl,
      title: [#if raw { [no scaler] } else { [StandardScaler] }],
      lq.colormesh(
        gx,
        gy,
        z,
        map: color-cycle.slice(0, 3).map(i => i.transparentize(50%)),
        min: 0,
        max: 2,
        z-index: 1,
      ),
      lq.scatter(xs, ys, size: 3pt, color: col),
      // lq.scatter(
      //   sx,
      //   sy,
      //   size: 3.5pt,
      //   color: nei.map(i => col.at(i)),
      //   stroke: colors.red + 1pt,
      // ),
      // lq.place(qx, qy, text(size: 1.2em)[★]),
    )
  }
  grid(
    columns: (1fr, 1fr),
    align: center,
    pane(true), pane(false),
  )
}

#let fig-s25() = {
  let x0 = calc.min(..w10-ix) - 0.3
  let x1 = calc.max(..w10-ix) + 0.3
  let y0 = calc.min(..w10-iy) - 0.3
  let y1 = calc.max(..w10-iy) + 0.3
  grid(columns: (1fr, 1fr, 1fr, 1fr), align: center, ..(1, 15, 100, 150).map(
      k => {
        let (gx, gy, z) = knn-mesh(w10-pts, _irlabs, k, (x0, x1), (y0, y1), 20)
        diagram2dbx(
          width: 10em,
          height: 10em,
          title: [$k = #k$],
          lq.colormesh(
            gx,
            gy,
            z,
            map: color-cycle.slice(0, 3).map(i => i.transparentize(50%)),
            min: 0,
            max: 2,
            z-index: 1,
          ),
          lq.scatter(w10-ix, w10-iy, size: 2.5pt, color: _irlabs.map(
            l => color-cycle.at(l),
          )),
        )
      },
    ))
}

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
        map: color-cycle.slice(0, 3).map(i => i.transparentize(50%)),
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

// W11A k-means++: random vs k-means++ starting centers.
#let fig-w11-kmeansplus() = {
  let blobx = ()
  let centers = ((0, 0), (8, 8), (8, 0))
  let sizes = (90, 30, 30)
  let seeds = (1, 2, 3)
  for j in range(0, 3) {
    let (_, b) = mltyp.make-blobs(
      n-samples: sizes.at(j),
      centers: (centers.at(j),),
      cluster-std: 1.0,
      rng: suiji.gen-rng-f(seeds.at(j)),
    )
    blobx = blobx + b.x
  }
  let X = blobx
  let px = X.map(p => p.at(0))
  let py = X.map(p => p.at(1))
  let kmr = mltyp.k-means(X, 3, init: "random", rng: suiji.gen-rng-f(5)).at(1)
  let kmp = mltyp
    .k-means(X, 3, init: "k-means++", rng: suiji.gen-rng-f(6))
    .at(1)
  let mk = (km, label) => {
    let col = km.labels.map(l => color-cycle.at(l))
    let cxs = km.centers.map(c => c.at(0))
    let cys = km.centers.map(c => c.at(1))
    diagram2dbx(
      width: 20em,
      height: 10em,
      title: [#label \ $WCSS = #str(calc.round(km.inertia))$],
      lq.scatter(px, py, size: 4pt, color: col),
      lq.scatter(cxs, cys, size: 1em, color: colors.red),
    )
  }
  grid(
    columns: (1fr, 1fr),
    align: center,
    mk(kmr, [random start]), mk(kmp, [k-means++ start]),
  )
}

// W11A scaling: houses k-means unscaled vs standardized.
#let fig-w11-scaling() = {
  let (r, a0) = suiji.normal(
    suiji.gen-rng-f(30),
    loc: 2000,
    size: 100,
    scale: 150,
  )
  let (r, b0) = suiji.normal(r, loc: 3.0, size: 100, scale: 0.5)
  let (r, a1) = suiji.normal(r, loc: 2000, size: 100, scale: 150)
  let (r, b1) = suiji.normal(r, loc: 5.0, size: 100, scale: 0.5)
  let (r, a2) = suiji.normal(r, loc: 3600, size: 100, scale: 150)
  let (r, b2) = suiji.normal(r, loc: 4.0, size: 100, scale: 0.5)
  let hx = a0 + a1 + a2
  let hy = b0 + b1 + b2
  let pane = raw => {
    let (xs, ys, xl, yl) = if raw {
      (hx, hy, "living area (sqft)", "bedrooms")
    } else {
      (zscore(hx), zscore(hy), "living area (std)", "bedrooms (std)")
    }
    let km = mltyp.k-means(xs.zip(ys), 3, rng: suiji.gen-rng-f(20)).at(1)
    let col = km.labels.map(l => color-cycle.at(l))
    diagram2dbx(
      width: 18em,
      height: 10em,
      xlabel: xl,
      ylabel: yl,
      xaxis: (ticks: auto, exponent: 0),
      yaxis: (ticks: auto),
      title: [#if raw { [unscaled] } else { [standardized] }],
      lq.scatter(xs, ys, size: 3pt, color: col),
      lq.scatter(
        km.centers.map(c => c.at(0)),
        km.centers.map(c => c.at(1)),
        size: 6pt,
        color: colors.black,
      ),
    )
  }
  grid(
    columns: (1fr, 1fr),
    align: center,
    pane(true), pane(false),
  )
}

// W11B Choosing K: same iris, K=2,3,4.
#let fig-w11-choosek() = {
  let X = _irpts
  let kms = (2, 3, 4).map(k => mltyp
    .k-means(X, k, rng: suiji.gen-rng-f(40 + k))
    .at(1))
  let diag = diagram2dbx.with(
    width: 12em,
    height: 8em,
    xlabel: "petal length",
    ylabel: "petal width",
  )
  grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    ..kms
      .enumerate()
      .map(it => {
        let k = it.at(0) + 2
        let km = it.at(1)
        let col = km.labels.map(l => color-cycle.at(l))
        diag(
          title: $K = #k$,
          lq.scatter(_irisx, _irisy, size: 3pt, color: col),
        )
      }),
  )
}

// W11B Elbow vs silhouette.
#let fig-w11-elbowsil() = {
  let (_, bl) = mltyp.make-blobs(
    n-samples: 150,
    centers: ((0, 0), (5, 0), (3, 4)),
    cluster-std: (0.8, 0.8, 0.8),
    rng: suiji.gen-rng-f(71),
  )
  let X = bl.x
  let Ks = range(1, 11)
  let wv = Ks.map(k => {
    mltyp.k-means(X, k, rng: suiji.gen-rng-f(80 + k)).at(1).inertia
  })
  let sKs = range(2, 11)
  let sv = sKs.map(k => {
    let km = mltyp.k-means(X, k, rng: suiji.gen-rng-f(90 + k)).at(1)
    mltyp.silhouette-score(X, km.labels)
  })
  let wplot = diagram2d(
    width: 15em,
    height: 8em,
    xlabel: $K$,
    title: [Elbow: $K = 3$],
    ylabel: $WCSS$,
    xaxis: (ticks: auto, lim: (0, 10)),
    ylim: (0, calc.max(..wv)),
    lq.plot(Ks, wv, mark: none, stroke: colors.darkblue),
  )
  let splot = diagram2d(
    width: 15em,
    height: 8em,
    title: [Maximum: $K = 4$],
    xlabel: $K$,
    ylabel: $s$,
    xaxis: (ticks: auto, lim: (0, 10)),
    ylim: (0, 1),
    lq.plot(sKs, sv, mark: none, stroke: colors.purple),
  )
  grid(
    columns: (1fr, 1fr),
    align: center,
    wplot, splot,
  )
}

// W11B Limits of k-means: moons + unequal clouds.
#let fig-w11-limits() = {
  let n = 50
  let moons = ()
  for i in range(n) {
    let t = 3.1415926 * i / (n - 1)
    let jx = calc.sin(i * 2.3) * 0.12
    let jy = calc.cos(i * 1.7) * 0.12
    moons += ((calc.cos(t) + jx, calc.sin(t) + jy),)
    moons += ((1 - calc.cos(t) + jx, 0.5 - calc.sin(t) + jy),)
  }
  let mm = mltyp.k-means(moons, 2, rng: suiji.gen-rng-f(101)).at(1)
  let mcol = mm.labels.map(l => color-cycle.at(l))
  let mdiag = diagram2dbx(
    width: 15em,
    height: 8em,
    title: [two moons\ $K = 2$],
    xaxis: (ticks: none),
    yaxis: (ticks: none),
    lq.scatter(
      moons.map(p => p.at(0)),
      moons.map(p => p.at(1)),
      size: 3pt,
      color: mcol,
    ),
  )
  let a = mltyp
    .make-blobs(
      n-samples: 500,
      centers: ((0, 0),),
      cluster-std: 0.6,
      rng: suiji.gen-rng-f(111),
    )
    .at(1)
    .x
  let b = mltyp
    .make-blobs(
      n-samples: 30,
      centers: ((5, 5),),
      cluster-std: 0.5,
      rng: suiji.gen-rng-f(112),
    )
    .at(1)
    .x
  let c = mltyp
    .make-blobs(
      n-samples: 30,
      centers: ((5, 0),),
      cluster-std: 0.5,
      rng: suiji.gen-rng-f(113),
    )
    .at(1)
    .x
  let un = a + b + c
  let um = mltyp.k-means(un, 3, rng: suiji.gen-rng-f(114)).at(1)
  let ucol = um.labels.map(l => color-cycle.at(l))
  let udiag = diagram2dbx(
    width: 15em,
    height: 8em,
    title: [unequal clouds\ $K = 3$],
    xaxis: (ticks: none),
    yaxis: (ticks: none),
    lq.scatter(
      un.map(p => p.at(0)),
      un.map(p => p.at(1)),
      size: 3pt,
      color: ucol,
    ),
  )
  grid(
    columns: (1fr, 1fr),
    align: center,
    mdiag, udiag,
  )
}

// W12A S27: regression tree leaf predicts mean (FIFA passing vs overall).
#let fig-w12-leaf() = {
  let (r, lo) = suiji.normal(
    suiji.gen-rng-f(40),
    loc: 63.1,
    size: 120,
    scale: 2.2,
  )
  let (r, hi) = suiji.normal(r, loc: 71.3, size: 160, scale: 2.2)
  let passlo = lq.linspace(38, 61, num: 120)
  let passhi = lq.linspace(63, 98, num: 160)
  let px = passlo + passhi
  let py = lo + hi
  let reg = (mltyp.decision-tree-regressor(max-depth: 1).fit)(
    px.map(p => (p,)),
    py,
  )
  let xs = lq.linspace(30, 104, num: 100)
  let ys = xs.map(x => (reg.predict)(((x,),)).at(0))
  diagram2dbx(
    width: 14em,
    height: 9em,
    xlabel: "passing",
    ylabel: "overall",
    lq.scatter(px, py, size: 2.5pt, color: colors.comment),
    lq.plot(xs, ys, mark: none, stroke: colors.red + 1.5pt),
  )
  align(center, text(
    size: 0.8em,
  )[leaf predicts mean: $hat(y) = 1/n_("leaf") sum y_i$])
}

// W12B S14: bagging averages trees (random-forest-regressor).
#let fig-w12-rfavg() = {
  let (r, xn) = suiji.normal(
    suiji.gen-rng-f(50),
    loc: 5.0,
    size: 60,
    scale: 3.0,
  )
  let truefn = v => calc.sin(v) * 2.0 + 0.5 * v - 2.0
  let (r, noise) = suiji.normal(r, loc: 0.0, size: 60, scale: 0.4)
  let x = xn
  let y = xn.enumerate().map(((i, v)) => truefn(v) + noise.at(i))
  let rf = (
    mltyp
      .random-forest-regressor(
        n-estimators: 60,
        max-depth: 3,
        rng: suiji.gen-rng-f(1),
      )
      .fit
  )(x.map(v => (v,)), y)
  let xs = lq.linspace(-1.5, 11.5, num: 100)
  let pred = xs.map(v => (rf.predict)(((v,),)).at(0))
  let truec = xs.map(truefn)
  diagram2d(
    width: 15em,
    height: 10em,
    xlabel: "x",
    ylabel: "y",
    lq.scatter(x, y, size: 2.5pt, color: colors.comment),
    lq.plot(
      xs,
      truec,
      mark: none,
      stroke: colors.darkblue + 1.2pt,
      label: "truth",
    ),
    lq.plot(
      xs,
      pred,
      mark: none,
      stroke: colors.green + 1.5pt,
      label: "bagging",
    ),
    legend: (position: right),
  )
}

// W12B S27: AdaBoost decision-score regions with three stumps.
#let fig-w12s27() = {
  let w = (0.85, 1.30, 1.85)
  let score = (x1, x2) => (
    (if x1 < 2.5 { w.at(0) } else { -w.at(0) })
      + (if x2 > 6.5 { w.at(1) } else { -w.at(1) })
      + (if x1 < 7.75 { w.at(2) } else { -w.at(2) })
  )
  let zf = (xi, yi) => if score(xi, yi) > 0 { 1.0 } else { 0.0 }
  diagram2dbx(
    width: 12em,
    height: 10em,
    xlabel: "$x_1$",
    ylabel: "$x_2$",
    xaxis: (lim: (0, 10), ticks: auto),
    yaxis: (lim: (0, 10), ticks: auto),
    lq.colormesh(
      lq.linspace(0, 10, num: 60),
      lq.linspace(0, 10, num: 60),
      zf,
      map: (
        colors.green.transparentize(55%),
        colors.purple.transparentize(55%),
      ),
      min: 0,
      max: 1,
      z-index: 1,
    ),
    lq.line((2.5, 0), (2.5, 10), stroke: colors.red + 1pt),
    lq.line((0, 6.5), (10, 6.5), stroke: colors.red + 1pt),
    lq.line((7.75, 0), (7.75, 10), stroke: colors.red + 1pt),
    lq.place(1.2, 3.0, text(size: 0.7em)[+4.00]),
    lq.place(1.2, 8.5, text(size: 0.7em)[+1.40]),
    lq.place(5.0, 3.0, text(size: 0.7em)[-0.30]),
    lq.place(5.0, 8.5, text(size: 0.7em)[+2.30]),
    lq.place(8.8, 3.0, text(size: 0.7em)[-4.00]),
    lq.place(8.8, 8.5, text(size: 0.7em)[-1.40]),
    lq.place(5.0, 8.0, text(size: 1.2em)[★]),
  )
  align(center, text(
    size: 0.8em,
  )[decision score = #text(colors.purple)[triangle] − #text(colors.green)[square]; ★ → triangle (+2.30)])
}

// W11B Elbow: squares K=5 scatter + WCSS elbow curve.
#let fig-w11-elbow() = {
  let sq = _squares
  let px = sq.map(p => p.at(0))
  let py = sq.map(p => p.at(1))
  let km5 = mltyp.k-means(sq, 5, rng: suiji.gen-rng-f(55)).at(1)
  let col5 = km5.labels.map(l => color-cycle.at(l))
  let Ks = range(1, 6)
  let wv = Ks.map(k => {
    mltyp.k-means(sq, k, rng: suiji.gen-rng-f(60 + k)).at(1).inertia
  })
  let left = diagram2dbx(
    width: 10em,
    height: 10em,
    title: $K=5$,
    xaxis: (lim: (-1, 7), ticks: range(7), subticks: none, label: $x_1$),
    yaxis: (lim: (-1, 6), ticks: range(6), subticks: none, label: $x_2$),
    lq.scatter(px, py, size: 1em, color: col5),
  )
  let right = diagram2d(
    width: 20em,
    height: 12em,
    xlabel: $K$,
    ylabel: $WCSS$,
    xaxis: (lim: (0, 5.5), ticks: auto),
    lq.plot(Ks, wv, stroke: colors.darkblue),
    lq.scatter(
      (3,),
      (wv.at(2),),
      label: [elbow],
      color: colors.red,
      size: 1em,
    ),
  )
  v(1em)
  grid(
    columns: (1fr, 2fr),
    align: center,
    left, right,
  )
}
