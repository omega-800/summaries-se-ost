// Lean data + helpers for the heavy AIFo figures. Imported ONLY by the figure
// files in AIFo/img/. Deliberately contains NO top-level markup: importing a
// typst module executes its whole body, and AIFo/shared.typ's body builds all
// ~59 diagrams (that is what costs ~13 GB), so figures must NOT import it.
#import "../../lib.typ": *

// ---- iris data (petal length / petal width classification) ----
#let _w10iris = mltyp.make-iris().at(1)
#let w10-ix = _w10iris.data.map(p => p.at(2))
#let w10-iy = _w10iris.data.map(p => p.at(3))
#let w10-pts = w10-ix.zip(w10-iy)
#let w10-sepl = _w10iris.data.map(p => p.at(0))
#let w10-pw = _w10iris.data.map(p => p.at(3))
#let _irlabs = _w10iris.target
#let _i2labs = _irlabs
#let _i2x = w10-ix
#let _i2y = w10-iy
#let _i2pts = w10-pts
#let _i2col = _i2labs.map(l => color-cycle.at(l))

// ---- helpers ----
#let zscore(a) = {
  let m = a.sum() / a.len()
  let s = calc.sqrt(a.map(x => (x - m) * (x - m)).sum() / a.len())
  a.map(x => (x - m) / s)
}
#let cnd = (b, t, f) => if b { t } else { f }
#let sqdist(a, b) = {
  let d = (a.at(0) - b.at(0), a.at(1) - b.at(1))
  d.at(0) * d.at(0) + d.at(1) * d.at(1)
}
#let _nearest-idx = (X, q, k) => (
  range(X.len())
    .sorted(by: (i, j) => sqdist(q, X.at(i)) < sqdist(q, X.at(j)))
    .slice(0, k)
)

// ---- batch decision-region mesh (one predict over the whole grid) ----
#let meshgrid(fitted, gxr, gyr, n) = {
  let gx = lq.linspace(gxr.at(0), gxr.at(1), num: n)
  let gy = lq.linspace(gyr.at(0), gyr.at(1), num: n)
  let pts = ()
  for y in gy {
    for x in gx { pts.push((x, y)) }
  }
  let preds = (fitted.predict)(pts)
  (gx, gy, range(n).map(j => preds.slice(j * n, (j + 1) * n)))
}

// Generic pane for tree / random-forest classifiers.
#let w12-class-pane(model, xarr, yarr, title, xl, yl, gxr, gyr) = {
  let fitted = (model.fit)(_i2pts, _i2labs)
  let (gx, gy, z) = meshgrid(fitted, gxr, gyr, 30)
  diagram2dbx(
    width: 11em,
    height: 9em,
    xlabel: xl,
    ylabel: yl,
    title: title,
    lq.colormesh(
      gx,
      gy,
      z,
      map: (color-cycle.at(0), color-cycle.at(1), color-cycle.at(2)),
      min: 0,
      max: 2,
      z-index: 1,
    ),
    lq.scatter(xarr, yarr, size: 3.5pt, color: _i2col),
  )
}

// One-vs-rest logistic mesh.
#let w12-ovr-mesh(gxr, gyr, n) = {
  let gx = lq.linspace(gxr.at(0), gxr.at(1), num: n)
  let gy = lq.linspace(gyr.at(0), gyr.at(1), num: n)
  let pts = ()
  for y in gy {
    for x in gx { pts.push((x, y)) }
  }
  let fitted = range(3).map(c => {
    let yb = _i2labs.map(v => if v == c { 1.0 } else { 0.0 })
    (mltyp.logistic-regression().fit)(_i2pts, yb)
  })
  let probas = fitted.map(m => (m.predict-proba)(pts))
  let preds = range(pts.len()).map(i => {
    let best = 0
    let bp = -1.0
    for c in range(3) {
      let p = probas.at(c).at(i)
      if p > bp {
        bp = p
        best = c
      }
    }
    best
  })
  (gx, gy, range(n).map(j => preds.slice(j * n, (j + 1) * n)))
}
#let w12-ovr-pane(xarr, yarr, title, xl, yl, gxr, gyr) = {
  let (gx, gy, z) = w12-ovr-mesh(gxr, gyr, 30)
  diagram2dbx(
    width: 11em,
    height: 9em,
    xlabel: xl,
    ylabel: yl,
    title: title,
    lq.colormesh(
      gx,
      gy,
      z,
      map: (color-cycle.at(0), color-cycle.at(1), color-cycle.at(2)),
      min: 0,
      max: 2,
      z-index: 1,
    ),
    lq.scatter(xarr, yarr, size: 3.5pt, color: _i2col),
  )
}

// ---- memory-friendly kNN (chunked, sorted(key:) on precomputed distances) ----
#let knn-predict-mesh(pts, y, k, gx, gy) = {
  let npts = pts.len()
  let meshpts = ()
  for yi in gy {
    for xi in gx { meshpts.push((xi, yi)) }
  }
  let result = ()
  let chunk = 50
  let start = 0
  while start < meshpts.len() {
    let end = calc.min(start + chunk, meshpts.len())
    for i in range(start, end) {
      let row = meshpts.at(i)
      let dists = pts.map(p => sqdist(row, p))
      let order = range(npts).sorted(key: i2 => dists.at(i2)).slice(0, k)
      let votes = (0, 0, 0)
      for j in order {
        votes = (
          votes.at(0) + cnd(y.at(j) == 0, 1, 0),
          votes.at(1) + cnd(y.at(j) == 1, 1, 0),
          votes.at(2) + cnd(y.at(j) == 2, 1, 0),
        )
      }
      result.push(
        if votes.at(0) >= votes.at(1) and votes.at(0) >= votes.at(2) {
          0
        } else if votes.at(1) >= votes.at(2) { 1 } else { 2 },
      )
    }
    start += chunk
  }
  result
}
#let knn-mesh(pts, y, k, gxr, gyr, n) = {
  let gx = lq.linspace(gxr.at(0), gxr.at(1), num: n)
  let gy = lq.linspace(gyr.at(0), gyr.at(1), num: n)
  let preds = knn-predict-mesh(pts, y, k, gx, gy)
  (gx, gy, range(n).map(j => preds.slice(j * n, (j + 1) * n)))
}
// kNN pane for W12A S25's third panel.
#let w12-knn-pane(xarr, yarr, title, xl, yl, gxr, gyr, k) = {
  let (gx, gy, z) = knn-mesh(_i2pts, _i2labs, k, gxr, gyr, 30)
  diagram2dbx(
    width: 11em,
    height: 9em,
    xlabel: xl,
    ylabel: yl,
    title: title,
    lq.colormesh(
      gx,
      gy,
      z,
      map: (color-cycle.at(0), color-cycle.at(1), color-cycle.at(2)),
      min: 0,
      max: 2,
      z-index: 1,
    ),
    lq.scatter(xarr, yarr, size: 3.5pt, color: _i2col),
  )
}
