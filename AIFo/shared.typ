#import "../lib.typ": *
#let rng = suiji.gen-rng-f(1)

#let exbox = exbox.with(breakable: false)

#context if not is-cs.get() [
  = Machine Learning (ML)

  There are many different AI research fields and AI applications. Algorithms and
  applications where a computer learns from data are typically in the field of
  statistical machine learning (ML).

  / Computer: performs a mapping from input to output.
  / Processing: any sort of non-trivial "calculation" (mapping) or information
    processing
  / Input: any sort of data/information (sensory input, bits, mechanical
    configuration...)
  / Output: any sort of response (data, actions, new state of a system...)
  / Data Visualization: Gives intuitive understanding of structure in the data,
    helps in identifying patterns, detecting outliers and data quality. Raw data
    $->$ Information

  #todo[
    plot examples

    https://ourworldindata.org/

    https://informationisbeautiful.net/
  ]
]

= Probability

== Random Variables

A random variable $X$ is a function from the sample space to the real numbers.
$ X : S -> RR $
Random Variables come in two flavours:
/ discrete: $X$ takes any of a finite or countable set of values, e.g.
  ${-8, 1.5,
    1.5, 2.693, 5, 6.3, 10}$
/ continuous: $X$ takes any value of an uncountable range, e.g. the real numbers
  in the interval $(2, 7)$.

$Pr(X=x)$ is the probability that the random variable $X$ takes the value $x$.
It's often written as $P(x)$ or $p(x)$ or $P_X (x)$ or $PP (x)$.

#todo[MathFML explained this a lot better]

#defbox("Range", [
  The range of a random variable $X$, shown by $"Range"(X)$ or $R_X$, is the set
  of possible values of $X$.
])

== Discrete random variables

The Probability Mass Function (PMF) of a discrete random variable is a function
$P(x)$ that provides the probability for each value $x$ of a discrete random
variable $X$.

$
                                0 <= P_X (x) <= & 1 \
                       sum_(x in R_X) P_X (x) = & 1 \
  "for any set" A subset R_X, space P(X in A) = & sum_(x in A)P_X (x) \
$

#exbox(table(
  columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
  table.cell(colspan: 7)[Dice rolls],
  [Value $x$ of the random Variable $X$], $1$, $2$, $3$, $4$, $5$, $6$,
  $P(X=x)$, $1/6$, $1/6$, $1/6$, $1/6$, $1/6$, $1/6$,
))

From the PMF, we can calculate the expected value
$
  E[X] = sum_(i=1)^oo P(x_i)
  dot x_i
$

=== Multiple Random Variables

The (joint) properties of multiple random variables are defined by the _Joint
Probability Mass Function_, usually simply called Joint Probability.

For *independent* random variables, the joint probability is simply the product
of the individual probabilities
$ P(X inter Y) = P(X) dot P(Y) $

#context exbox(
  title: [Rolling two dice],
  grid(
    columns: if is-cs.get() { (1fr,) } else { (1fr, auto) },
    [
      The random experiment of rolling die 1 and die 2 together has $36$
      possible outcomes (events). The Joint Probability is:
      $
        P(X=5, Y=4) = 1/6 dot 1/6 = 1/36
      $
    ],
    table(
      columns: 7,
      table-header($$, $X=1$, $X=2$, $X=3$, $X=4$, $X=5$, $X=6$),
      emph[$Y=1$],
      $1/36$,
      $1/36$,
      $1/36$,
      $1/36$,
      $1/36$,

      $1/36$, emph[$Y=2$], $1/36$, $1/36$, $1/36$, $1/36$, $1/36$,
      $1/36$, emph[$Y=3$], $1/36$, $1/36$, $1/36$, $1/36$, $1/36$,
      $1/36$, emph[$Y=4$], $1/36$, $1/36$, $1/36$, $1/36$, $1/36$,
      $1/36$, emph[$Y=5$], $1/36$, $1/36$, $1/36$, $1/36$, $1/36$,
      $1/36$, emph[$Y=6$], $1/36$, $1/36$, $1/36$, $1/36$, $1/36$,
      $1/36$,
    ),
  ),
)

== Conditional Probability

For *dependent* random variables we use the conditional probability of $X$ given
$Y$ defined as
$
  P(X|Y) = P(X inter Y)/P(Y), space "when" P(Y) > 0
$

#todo[
  $
             P(X inter Y) = & P(X|Y) dot P(Y) \
    X inter Y = emptyset => & P(X|Y) = 0 \
              Y subset X => & P(X|Y) = 1 \
              X subset Y => & P(X|Y) = P(X)/P(Y) \
             P(X inter Y) = & P(X) P(Y|X) = P(Y) P(X|Y) \
  $
]

/ Independence: Two events $X$ and $Y$ are independent iff $P(X inter Y) = P(X)
  P(Y)$
/ Law of Total Probability: If $Y_1,Y_2,Y_3,...$ is a partition of the sample
  space $S$, then for any event $X$ we have
  $ P(X) = sum_i P(X inter Y_i) = sum_i P(X|Y_i)P(Y_i) $
/ Bayes' Rule: For any two Events $X$ and $Y$, where $P(X) != 0$, we have
  $
    P(Y|X) = & (P(X|Y) dot P(Y))/(P(X)) \
    "Interpretation: " quad "Posterior" = & ("Likelihood" times "Prior")/"Normalizer"
  $
/ Conditional independence: Two events $X$ and $Y$ are conditionally independent
  given an event $Z$ with $P(Z) > 0$ if
  $
       P(X inter Y|Z) = & P(X|Z)P(Y|Z) \
    => P(X|Y inter Z) = & P(X|Z)
  $
/ Marginal distribution: Given a known joint distribution of two discrete random variables $X$ and
  $Y$, the marginal distribution of $X$ is
  the probability distribution of $X$ when the values of $Y$ are not taken into
  consideration. This can be calculated by summing the joint probability
  distribution over all values of $Y$ (called _marginalizing_ over $Y$).

#context exbox(title: "Chance of rain", grid(
  columns: if is-cs.get() { 1 } else { 2 },
  [
    Let $X$ be the event to observe clouds (0=no clouds, 1=small clouds, 2=big
    clouds) and $Y$ the event that it rains (0=no rain, 1=light rain, 2=moderate
    rain, 3=heavy rain)

    $
      P(X) = & sum_Y P(X,Y) quad && ("marginalizing over" Y) \
      P(Y) = & sum_X P(X,Y)      && ("marginalizing over" X) \
    $
  ],
  table(
    columns: 4,
    table-header($$, $X=0$, $X=1$, $X=2$), emph[$Y=0$], $0.35$, $0.21$,
    $0.03$, emph[$Y=1$], $0.10$, $0.07$,
    $0.04$, emph[$Y=2$], $0.00$, $0.05$,
    $0.05$, emph[$Y=3$], $0.00$, $0.02$,
    $0.08$,
  ),
))

== Continuous random variables

For a continuous random variable $X$ following holds:

$
  P(-oo < x < oo) = & 1 \
     P(a < x < b) = & integral_a^b f(x) dif x \
             P(x) = & 0 \
$

#shared.unifdef

#shared.cdfdef

#shared.pdfdef

#shared.cdfex

== Distributions

=== Univariate normal distribution

#shared.univariate-normal-def

#shared.rule-68-95-99

=== Bernoulli distribution

A random variable $X$ is said to be a Bernoulli random variable with parameter
$p$, shown as $X ∼ "Bernoulli"(p)$, if its PMF is given by
$
  P_X (x) = cases(p & "for" x = 1, 1 - p quad & "for" x = 0, 0 & "otherwise")
$
where $0<p<1$

A Bernoulli random variable is associated with a certain event $A$. If event $A$
occurs, then $X=1$; otherwise $X=0$. For this reason the Bernoulli random
variable is also called the indicator random variable. The indicator random
variable $I_A$ for an event $A$ is defined by
$ I_A=cases(1 quad & "if" A "occurs", 0 & "otherwise") $
The indicator random variable for an event $A$ has Bernoulli distribution with
parameter $p=P(A)$, so we can write $I_A∼"Bernoulli"(P(A))$.

#todo[https://www.probabilitycourse.com/chapter3/3_1_5_special_discrete_distr.php]

= Tree Diagrams and sequential events

A _probabilistic model_ that explains how data is generated (_generative
model_). Generative Models connect domain knowledge with data.

The 2-step model captures the causality of observable events.

- Step 1 lists all our _hypotheses_ (mutually exclusive, exhaustive) that could
  have caused an outcome. (Example: $U_1, U_2$)
- Step 2 is an enumeration of all possible observable _consequences_ (Example:
  $W, S$)

#exbox(title: "Urns: Tree Diagram", [
  There are two urns, $U_1$ and $U_2$. Urn $U_1$ contains 5 silver and 5 white
  balls, and urn $U_2$ contains 9 silver and 1 white ball. The probability of
  drawing a ball from $U_1$ or $U_2$ is equal (50/50). What is the probability
  of drawing a white ball?

  We can visualize the probabilities using a _tree diagram_:

  #shared.urndiag

  The probability of drawing a white ball is therefore $30\%$, assuming that
  each urn is chosen with equal probability.
])

We can use Bayes' theorem to "go backwards" and start with the observation and
deduce the cause.
$
  P("Hypothesis"|"Evidence") = & (P("Evidence"|"Hypothesis") dot P("Hypothesis"))/(P("Evidence")) \
$

_Bayesian inference_ is the statistical method that uses Bayes' theorem to
update the probability of a hypothesis after seeing new data. It starts with a
_prior probability_ (belief before the evidence) and combines it with a
likelihood to produce a _posterior probability_ (updated belief).

#exbox(title: "Urns: Bayesian inference", [
  We have seen that the choice of urns yield following probabilities (prior):

  $
    P(U_1) & = 0.5 \
    P(U_2) & = 0.5 \
  $

  If we observe the drawing of a white ball, we can deduce which urn was more
  likely to be chosen from (posterior):
  $
    P(U_1|W) = & (P(W|U_1) dot P(U_1))/(P(W)) = (0.5 dot 0.5) / 0.3 = 0.8overline(3) \
    P(U_2|W) = & (P(W|U_2) dot P(U_2))/(P(W)) = (0.1 dot 0.5) / 0.3 = 0.1overline(6) \
  $

  Thus the _prior distribution_ of equally distributed probabilities changes to
  the _posterior distribution_ favoring $U_1$ when provided with the observed
  data.
])

Given multiple observed results we can use _Recursive Bayesian estimation_ (also
called _Bayesian filtering_), which is a general probabilistic approach for
estimating an unknown PDF recursively.

$
  p(x_0, ..., x_k, z_1, ..., z_k) = p(x_0) product_(i=1)^k p(z_i|x_i) p(x_i|x_(i-1))
$

#exbox(title: "Urns: Recursive Bayesian estimation", [
  Given the observed outcomes of white, silver, white (${ W, S, W }$), we can
  construct our posterior distribution recursively. We start with the prior
  $P(U_1) = 0.5$ and $P(U_2) = 0.5$.

  + After the first white ball ($W$):
    $
      P(U_1|W) approx & 0.833 \
      P(U_2|W) approx & 0.167
    $
  + Using these as the new priors, we observe a silver ball ($S$):
    $
      P(U_1|W, S) = (P(S|U_1) dot 0.833) / P(S) = (0.5 dot 0.833) / (0.5 dot 0.833 + 0.9 dot 0.167) approx 0.73 \
      P(U_2|W, S) = (P(S|U_2) dot 0.167) / P(S) = (0.9 dot 0.167) / (0.5 dot 0.833 + 0.9 dot 0.167) approx 0.27
    $
  + Using these as the new priors, we observe another white ball ($W$):
    $
      P(U_1|W, S, W) = (0.5 dot 0.73) / (0.5 dot 0.73 + 0.1 dot 0.27) approx 0.93 \
      P(U_2|W, S, W) = (0.1 dot 0.27) / (0.5 dot 0.73 + 0.1 dot 0.27) approx 0.07
    $

  The evidence of two white balls strongly overwhelms the single silver ball,
  significantly increasing our confidence that the balls have been drawn from
  $U_1$.
])

#todo[
  Kahneman & Tversky
]

== Vocab for human experiments

/ Prevalence: Proportion of a population who have a specific characteristic in a
  given time period.
/ Specificity: Percentage of people who test negative for a specific condition
  among a group of people who do not have the condition. No test is 100%
  specific because some people who do not have the condition will test positive
  for it (false positive).
/ Sensitivity: How well a test can detect a specific condition in people who
  actually have condition. No test has 100% sensitivity because some people who
  have the condition will not be identified by the test (false-negative test
  result).

= Linear Regression

Linear Models are the most simple model to explain a relationship between
"Input" and "Output". Linear Regression is a standard method to find an optimal
linear model

== Ingredients of Machine Learning

=== The 4 main ones

/ Data: The dataset we are given plus the pre-processing pipe-line including
  cleansing, feature-engineering, data- augmentation etc.
/ Cost-Function (Loss): A formal (mathematical) expression for "good" and "bad".
  Mean Squared Error (MSE) is commonly used.
/ Model: As simple as a two parameter, linear model
  $accent(y, hat)_i = m x_i + b$ or as complicated as a million-parameter Neural
  Network. Different tasks require different models (e.g. regression,
  decision-tree, ...)
/ Optimization Procedure: An algorithm that changes the parameters of the model
  such that the cost-function is minimized. (e.g. Stochastic Gradient Descent
  (SGD), ADAM, ...)

=== Others

Sounds like generic slop ngl

/ DevOps/MLOps Versioning. Reproducability:
  Building efficient pipe-lines is difficult. Following tool-specific
  recommendations and reference- implementations helps.
/ Visualization and evaluation of the learning Process: Learning curves,
  Performance measures, Tensorboard
/ Cross-Validation & Regularization:
  The goal is to train models that generalize well to unseen data (and get an
  estimate of the generalization error)
/ Baselines and Performance Monitoring:
  Implement a trivial baseline model. Every advanced model you train should beat
  it. Define what "better" means, and keep track of the performance evaluations.
  Deployed models need monitoring.

#todo[CySec confusion matrix, ground truth, model prediction]

== Linear Regression

Linear Regression is a simple method to analyse data and quantify a relationship
between variables. It has countless applications, most of them fall in one of
two categories:

/ Interpretation: We want to understand if some input has an effect on the
  output. E.g. Is there a relationship between smoking cigaretts and the risk of
  lung cancer?
/ Prediction: Given a new "x" (e.g. Smoking rate), use the model to predict
  (estimate) the "y" (e.g Death rate)

In ML, linear regression falls into the category of _supervised learning_: we
are given both input data (X) and labels (Y). The ML algorithm learns a linear
relationship between X and Y.

=== Residual sum of square

Residual sum of square (RSS) is a statistical method that helps identify the
level of discrepancy in a dataset not predicted by a regression model. Thus, it
measures the variance in the value of the observed data when compared to its
predicted value as per the regression model.

#context shared.rss-def
#block(breakable: false, [#context shared.rss-ex])

=== Model

In ML, we use the term _model_ for any mathematical function that "explains the
data". More formally:
$
  y_i approx & f(x_i) \
       y_i = & f(x_i) + epsilon_i
$
Where $epsilon_i$ is "unexplained noise". It is often assumed that $epsilon_i$
follows a normal distribution.

The function $f$ can be anything from a constant up to a multi-million parameter
deep neural network. The goal of ML is to find the model which explains the data
as good as possible. Instead of approximating $y_i$, we calculate an estimate
$accent(y, hat)_i$ of the (usually unknown) $y_i$
$ accent(y, hat)_i approx & f(x_i) $
In linear regression, we decide to only consider a linear relationship between
the inputs and outputs. That is, before starting any learning algorithm, we
constrain the model space to the family of linear functions. Such a design
decision imposes an inductive bias on the model

In the simplest case, $m$ and $b$ are scalars and the linear model therefore has
only two free parameters . The goal is to identify $m$ and $b$ for which the
linear model "best explains the data"
$
  accent(y, hat)_i = m x_i + b
$
$m$ is usually called _slope_, $b$ the _intercept_ (aka _bias_). Often $w$ for
"weights" is used: $accent(y, hat)_i = w_1 x_i + w_0$

#notbox(title: [Is $y$ a linear function of $x$ in this model? Can you use
  linear regression then?])[
  $ y = a x^2 + b x + c $

  No. But the model is linear in the parameters $a,b,c$. Linear regression only
  needs this second property.

  We can apply linear regression to arbitrarily complex models, as long as the
  model is linear in the unknowns.
]

=== Mean squared error

Mean squared error (MSE) is the average of the squares of the errors. It is
usually divided by 2, which does not change the location of the minimum. It
cancels the factor 2 that appears when we take the derivative of the square.
This simplifies the gradient.
$
  MSE = & RSS/(2N)
          = & 1/(2N) sum_(i=1)^N e_i^2
$
where
$
               e_i = & y_i - accent(y, hat)_i \
  accent(y, hat)_i = & m x_i + b \
$
and $e_i$ (the difference) is called the _residual_.

=== Correlation and causality

Correlation refers to the degree to which a pair of variables are linearly
related. It can be quantified using the _Pearson correlation coefficient_.
Showing correlation is not hard, convincingly identifying causality on the other
hand is.

==== Pearson correlation coefficient

The Pearson correlation coefficient (PCC) is a correlation coefficient that
measures linear correlation between two sets of data. It is the ratio between
the covariance of two variables and the product of their standard deviations.
Thus, it is essentially a normalized measurement of the covariance, such that
the result always has a value between $−1$ and $1$.

$
  "PCC"_(X, Y) = (
  sum_(i=1)^N (x_i - overline(x)) (y_i - overline(y))
  )/(
  sqrt(sum_(i=1)^N (x_i - overline(x))^2)
  sqrt(sum_(i=1)^N (y_i - overline(y))^2)
  )
$
- $1$ shows a perfect positive correlation where both variables increase /
  decrease together at a constant rate
- $-1$ shows a perfect negative correlation where one variable increases as the
  other decreases proportionally
- $0$ shows no linear relationship, meaning changes in one variable do not
  predict changes in the other

#context shared.corrdiags

=== Multiple linear regression

Same concept but with more factors and weights:
$
  accent(y, hat)_i = beta_1 x_(1 i) + beta_2 x_(2 i) + ... + beta_N x_(N i) + alpha_i
$
where
- $y_i$ is an observed/measured quantity. Example: blood pressure
- $x_(1 i) ... x_(N i)$ are "factors". Examples: $x_(1 i) : "age", x_(2 i) :
  "weight", x_(3 i) : "sex", x_(4 i) : "drug_dosage", ...$
- $beta_1 ... beta_N$ are weights. How much does each factor $x$ explain the
  outcome $y$?

==== Matrix notation

The dataset can be written as $N$ points $(x,y)$, where $x$ is a vector with $p$
features.
$ accent(y, hat) = X beta + alpha $
where
$
  X = mat(
    x_(1 1), x_(1 2), ..., x_(1 p);
    x_(2 1), x_(2 2), ..., x_(2 p);
    dots.v, dots.v, dots.down, dots.v;
    x_(N 1), x_(N 2), ..., x_(N p);
  ), quad beta = vec(beta_1, beta_2, dots.v, beta_N), quad y = vec(y_1, y_2, dots.v, y_N)
$

// #todo[W4 S18,20]

#todo[scikit-learn]

= Optimization

Optimization is the problem of finding a set of inputs to an objective function
that results in a maximum or minimum function evaluation. In our applications
the objective is to minimize the loss function.

== Partial derivative and gradient

#shared.pd-gradient

== Gradient Descent

#shared.gradientdescent

The standard gradient descent is also called _batch gradient descent_.

=== Stochastic Gradient Descent (SGD)

Batch Gradient Descent computes the gradient of the cost function using the
entire training dataset for each iteration. This approach ensures that the
computed gradient is precise, but it can be computationally expensive when
dealing with very large datasets ($O(n)$).

$
  x_(i+1) = & x_i - gamma dot gradient f(x_i) \
          = & x_i - gamma 1/n sum_(j=1)^n gradient f_j (x_i) \
$

The idea behind SGD is that we do not need the exact gradient to find a
trajectory toward the minimum. Instead, at each iteration we can randomly pick a
single training example at $j$ and use it to calculate an approximation of the
gradient:

$
  x_(i+1) = & x_i - gamma dot gradient f_j_i (x_i) \
$

Where $j_i$ is the index of the randomly chosen example at iteration $i$. This
brings our complexity down to $O(1)$. Due to the estimate being noisy (as it's
based on one sample) we can average $m$ samples to get $O(m)$ with a less noisy
result. This method is called _mini-batch SGD_.

$
  x_(i+1) = & x_i - gamma 1/m sum_(i in m_i) gradient f_j (x_i) \
$

#todo[batch diagrams]

#exbox(title: "Linear regression", [
  Let
  $
    l(a, b) = 1/(2 N) sum_(i=1)^N (y_i - (a dot x_i + b))^2
  $
  be our loss function. We can now optimize $a, b$ using gradient descent:

  $
    vec(a, b)_(i+1) = & vec(a, b)_i - gamma dot subst(
                          vec(
                            (partial l)/(partial a),
                            (partial l)/(partial b),
                          ), vec(a, b)_i
                        ) \
                    = & vec(a, b)_i - gamma dot subst(
                          vec(
                            1/N sum_(j=1)^N (y_j - (a dot x_j + b))(- x_j),
                            1/N sum_(j=1)^N (y_j - (a dot x_j + b))(-1),
                          ), vec(a, b)_i
                        ) \
                    = & vec(a, b)_i + gamma dot 1/N sum_(j=1)^N (y_j - (a_i dot x_j + b_i))
                        vec(x_j, 1) \
                    = & w_i + gamma/N sum_(j=1)^N (y_j - w^top_i accent(
                            x,
                            tilde
                          )_j) accent(x, tilde)_j \
  $
  where
  $
    w_i = & vec(a_i, b_i) quad
            accent(x, tilde)_j = & vec(x_j, 1) \
  $
  For the stochastic gradient descent we just choose a random $j in {1,2,...,N}$
  for each $i$:
  $
    w_(i+1) = w_i + (y_j - w^top_i accent(x, tilde)_j) accent(x, tilde)_j \
  $
])

==== Annealing

For a fixed learning rate $gamma$, SGD does not converge. Instead, the algorithm
keeps fluctuating around the minimum. One can set $gamma$ to a very small value,
in which case the fluctuations are smaller and SGD stays "close enough" to the
minimum during the "late iterations".

During the "early iterations", the situation is different: There is no benefit
staying close to the optimal trajectory. As long as SGD moves roughly in the
direction toward the minimum, fluctuations (even relatively large ones) around
the "optimal" trajectory are acceptable. One would therefore choose a large
$gamma$ in order to improve the speed of the algorithm.

_Annealing_ solves this apparent contradiction by adapting the learning rate. It
starts with a large $gamma$ and reduces it over time. There are many options (so
called _schedules_) how one can reduce the learning rate over time. Here we
decay the learning rate by multiplying it at each iteration by an annealing
factor.

#let gddiag2(g, s) = {
  let xs = lq.linspace(-1, 1)
  let fn = (x, y) => y * y * y - y + x * x - .5
  let dif-fn = (x, y) => (2 * x, 3 * y * y - 1)
  let gg = g
  let ge = 0.01
  let sp = (-0.7, 0.1)
  let gd = gradient-descent(
    ..sp,
    dif-fn,
    gamma: gg,
    epsilon: ge,
    schedule: s,
  )
  let (gxs, gys) = gd
  let px = 0
  let py = calc.sqrt(1 / 3)
  grid(
    columns: (2fr, 3fr),
    align: center + horizon,
    gutter: 2em,
    ctd(
      width: 170pt,
      height: 170pt,
      lq.ellipse(
        px,
        py,
        width: .05,
        height: .05,
        align: center + horizon,
        fill: colors.red,
        stroke: colors.red,
      ),
      contour(xs, xs, fn),
      lq.plot(
        ..gd,
        mark: none,
        stroke: colors.fg,
      ),
      lq.ellipse(
        ..sp,
        width: .05,
        height: .05,
        align: center + horizon,
        fill: colors.fg,
      ),
    ),
    align(left, diagram2d(
      width: 240pt,
      ylabel: "Error",
      xlabel: "Iterations",
      lq.plot(
        range(gxs.len()),
        gxs.zip(gys).map(((x, y)) => calc.abs(px - x) + calc.abs(py - y)),
      ),

      // lq.plot(range(gxs.len()), gxs),
      // lq.plot(range(gys.len()), gys),
    )),
  )
}
#block(breakable: false, [
  _Without annealing:_ $gamma = 0.1$
  #gddiag2(0.1, none)
])
#block(breakable: false, [
  _With annealing:_ $gamma = 0.8, quad a(gamma) = gamma dot 9/10$
  #gddiag2(0.8, g => g * .9)
])

#todo[scikit-learn]



// TODO:
// #{
//   let a = 5
//   let b = 8
//   let fn = x => a * x + b
//   let xs = lq.linspace(0, 10)
//   let ys = xs.map(fn)
//   let dif-erfn = (a, b) => (x, y) => (
//     -(y - (a * x + b)) * x,
//     -(y - (a * x + b)),
//   )
//   let rng = suiji.gen-rng-f(42)
//   let ge = 0.01
//   let gg = 0.1
//   let sp = (a - 1, b + 1)
//   let (rng, dxs) = deviate-x-pn(rng, xs, m: 1 / 50)
//   let (rng, dys) = deviate-x-pn(rng, ys, m: 1 / 50)
//   let (rng, gd) = stochastic-gradient-descent(
//     rng,
//     ..sp,
//     dif-erfn,
//     dxs,
//     dys,
//     gamma: gg,
//     epsilon: ge,
//     // schedule: s,
//     n: 1,
//   )
//   let (gxs, gys) = gd
//   grid(
//     columns: (2fr, 3fr),
//     align: center + horizon,
//     gutter: 2em,
//     diagram2d(
//       lq.plot(xs, ys),
//       lq.scatter(dxs, dys),
//       lq.plot(xs, xs.map(x => gxs.at(-1) * x + gys.at(-1))),
//     ),
//     diagram2d(
//       lq.plot(range(gys.len()), gys),
//       lq.plot(range(gxs.len()), gxs),
//     ),
//
//     align(left, diagram2d(
//       width: 80%,
//       ylabel: "Error",
//       xlabel: "Iterations",
//       lq.plot(
//         range(gxs.len()),
//         gxs.zip(gys).map(((x, y)) => calc.abs(a - x) + calc.abs(b - y)),
//       ),
//     )),
//   )
// }

= Natural Language Processing (NLP)

#exbox(title: "NLP task, four ingredients", [
  / Task: Text Analysis, Sentiment Classification $->$ Supervised learning.
    Binary classification
  / Example (training data): "This is the worst movie I've ever seen" $->$
    label: 0 (=negative)
  #table(
    columns: (auto, 1fr),
    [Ingredient], [Description],
    [Data & Preprocessing],

    [Labeled sentences (text) from IMDB], [Model],
    [Multi-layer NN with \~160'000 parameters.\ Input Layer: sentences in an
      appropriate representation\ Output-Layer: single neuron. probability that
      the input belongs to class 1.
    ],
    [Loss],

    [Binary Crossentropy], [Optimizer],
    [Adam (a variant of SGD)],
  )])

== Large Language Model (LLM)

=== How a LLM generates text

The output is generated sequentially: the output is generated word-by-word (or
token-by-token). Sometimes multiple sequences of next-tokens are generated
(beam-search). The output is a probability distribution over a dictionary,
according to which the next word is sampled. Each output is added to the
input-context (this is called _auto-regressive_).

=== Where the LLM stores its "knowledge"

In the weights (aka "parametric memory"), data is not stored explicitly (no
"database"). This is a key limitation of LLMs, because one can't add data
easily, thus being never up to date.

== Representation of words

One can use vectors to represent words based on their meaning.

/ One-hot representation: Does not incorporate meaning
/ Distributed representation: vectors that capture (at least partially) the
  semantics of a word

=== One-hot representation

A one-hot vector is a vector with a single $1$-value and all others set to $0$.
One can count the number of different words and define one unique one-hot-vector
per word. This bears the following disadvantages:

/ Very high dimensional vector space: $n$ words have to be represented with
  $n$-dimensional vectors.
/ Sparse represesntation: The $n-1$ zeroes are memory-inefficient and ML
  algorithms cannot efficiently extract meaning from them.
/ No generalization: Using one-hot vectors, all words are completely unrelated
  to each other (because the vectors share no entries), and therefore we cannot
  generalize knowledge.

=== Indexing

Make a list of words and use the index to represent each word. Indexing is the
"dense equivalent" of one-hot encoding. Indexes are not more useful than one-hot
vectors, but it's often used as a preprocessing step. In LLMs, this index is
called "token ID".

=== Distributed Representation (dense vectors)

According to the distributional hypothesis, words that occur in similar contexts
(with the same neighboring words), tend to have similar meanings. Distributed
representations can be learned.

#let (
  bx,
  rb,
  gb,
  ob,
  pb,
  bb,
  nb,
) = bn-abbrevs

#exbox({
  stack(
    dir: ttb,
    stack(
      dir: ltr,
      nb(width: 8em, align(left, [#h(1em)King])),
      rb[],
      bx[],
      bx[],
      gb[],
      bx[],
      ob[],
      pb[],
      bx[],
      bx[],
      bx[],
      bb[],
      bx[],
    ),
    stack(
      dir: ltr,
      nb(width: 8em, align(left, [$-$ Man])),
      bx[],
      bb[],
      bx[],
      gb[],
      bx[],
      bx[],
      pb[],
      bx[],
      bx[],
      bx[],
      bb[],
      bx[],
    ),
    stack(
      dir: ltr,
      nb(width: 8em, align(left, [$+$ Woman])),
      bx[],
      ob[],
      bx[],
      bx[],
      bx[],
      bb[],
      bx[],
      bx[],
      gb[],
      bx[],
      bx[],
      pb[],
    ),
    stack(
      dir: ltr,
      nb(width: 8em, align(left, [$=$ Queen])),
      rb[],
      ob[],
      bx[],
      bx[],
      bx[],
      gb[],
      bx[],
      bx[],
      gb[],
      bx[],
      bx[],
      pb[],
    ),
  )
})

Word2Vec is a popular NLP algorithm to "embed" words (or longer strings of
characters) in a vector space. A mathematical function maps words to output
vectors, where similar semantics are represented by vectors in similar regions
of the vector-space. i

#exbox(align(center, diagram2d(
  xaxis: (ticks: none, lim: (0, 1.25)),
  yaxis: (ticks: none, lim: (0, 1.25)),
  width: 400pt,
  lq.place(0.1, 1, td[to]),
  lq.place(0.5, 1, td[by]),
  lq.place(0.3, 1, td[that]),
  lq.place(0.2, .8, td[with]),
  lq.place(0.4, .8, td[is]),
  lq.place(0.6, .8, td[i]),
  lq.place(0.1, .6, td[now]),
  lq.place(0.3, .6, td[a]),

  lq.place(.9, 1, tr[bad]),
  lq.place(1.1, 1, tr[dislike]),
  lq.place(.9, .8, tr[worse]),
  lq.place(1.1, .8, tr[worst]),
  lq.place(1, .6, tr[kill me please]),

  lq.place(0.7, .4, tg[good]),
  lq.place(0.3, .2, tg[amazing]),
  lq.place(0.5, .2, tg[wonderful]),
  lq.place(0.7, .2, tg[TempleOS]),
  lq.place(0.9, .2, tg[terrific]),
)))

The output vectors have fewer dimensions (but still 100s to 1000s) than the
corresponding one-hot vectors. ML algorithms can learn this function. In neural
networks this function is implemented in a so called _Embedding Layer_.

This representation provides benefits such as the dot-product being a measure of
similarity and the ability to add/subtract vectors.

/ Cosine-distance: $
    cos(theta) = (A dot B)/(norm(A) norm(B)) = (sum_(i=1)^n A_i
    B_i)/(sqrt(sum_(i=1)^n A_i^2) sqrt(sum_(i=1)^n B_i^2))
  $
  - $cos(theta) = 1$ when the angle $theta = 0 degree$ (the vectors point in
    exactly the same direction)
  - $cos(theta) = -1$ when the angle $theta = 180 degree$ (the vectors point in
    opposite directions)
  - $cos(theta) = 0$ when the angle $theta = 90 degree$ (the vectors are
    orthogonal to each other)


#todo[
  watch 3b1b and self-study because some professors are too lazy to provide the
  materials themselves ig
]

= Generalization

Given data from an unknown function that doesn't simply fit a straight line
needs a more flexible model. The challenge is choosing how flexible:
/ Underfitting: The model is too rigid and misses real structure.
/ Overfitting: The model is too flexible and follows noise.

== Recap

#table(
  columns: (auto, 1fr, 1fr, 1fr, 1fr),
  $i$,
  [```py sqft_living``` $= x_(i 1)$],
  [```py bedrooms``` $= x_(i 2)$],
  [```py yr_built``` $= x_(i 3)$],
  [```py price``` $= y_i$],

  $1$, $1180$, $3$, $1955$, $221900$,
  $2$, $2570$, $3$, $1951$, $538000$,
  $3$, $770$, $2$, $1933$, $180000$,
  $dots.v$, $dots.v$, $dots.v$, $dots.v$, $dots.v$,
)

#grid(columns: (1fr, 1fr))[
  $n$ samples, index $i in {1, 2, ..., n}$ \
  $d$ features, index $j in {1,2, ..., d}$ \
  $x_(i j)$: feature $j$ of sample $i$; one row is $x_i$ \
  $X in RR^(n times d)$ holds all rows, $y$ all targets \
][
  Model: $hat(y)_i = h(w, x_i) = w_0 + sum_(j=1)^d w_j x_(i j)$ \
  Intercept: $w_0$ \
  Coefficients: $w_1, ..., w_d$ \
]

== Polynomial features

One input $x$ becomes $p$ feature columns.
$ hat(y) = w_0 + sum_(j=1)^p w_j x^j $
Polynomial regression is just linear regression on the expanded feature set
${x, x^2, ..., x^p}$. This is convenient because the model is linear in the
weights, so minimizing MSE works on the wider feature matrix too.

== Error

#text(fill: colors.comment)[Grey] = Unknown function,
#td[Blue] = Model, #tg[Green] = Train data, #tr[Red] = Test data,

#let fn = x => (
  ((2, 1), (.05, 2), (-.23, 3), (.004, 4), (.006, 5))
    .map(((a, p)) => a * calc.pow(x, p))
    .sum()
)
#let xs = lq.linspace(-5, 5, num: 100)
#let _xs = lq.linspace(-5, 5, num: 21)
#let (rng, _ys-train) = deviate-x-pn(rng, _xs.map(fn), m: 1 / 100)
#let (rng, (train-x, train-y, test-x, test-y)) = mltyp.train-test-split(
  rng: rng,
  test-size: .2,
  _xs,
  _ys-train,
)

#let model = polynomial-regression.with(train-x, train-y)

#grid(columns: 2, ..(1, 4, 7, 15).map(p => {
    let yss = xs.map(fn)
    let ysa = xs.map(model(deg: p))
    diagram2dnx(
      title: $p=#p, space tg("train") MSE=#calc.round(mse(train-y, train-x.map(model(deg: p))), digits: 2),
      space tr("test") MSE=#calc.round(mse(yss, ysa), digits: 2)$,
      lq.scatter(train-x, train-y, stroke: colors.green),
      lq.scatter(test-x, test-y, stroke: colors.red + 2pt),
      lq.plot(xs, yss, mark: none, stroke: colors.comment),
      lq.plot(xs, ysa, mark: none, stroke: colors.darkblue),
    )
  }))

// #let xs = lq.linspace(-5.1, 5.1, num: 100)
// #grid(columns: 2, ..(1, 4, 7, 15).map(p => {
//     let yss = xs.map(fn)
//     let ysa = xs.map(model(deg: p))
//     let ymax = calc.max(..yss, ..ysa, ..train-y)
//     let ymin = calc.min(..yss, ..ysa, ..train-y)
//     diagram2dnx(
//       title: $p=#p, MSE=#calc.round(mse(yss, ysa), digits: 2)$,
//       lq.scatter(train-x, train-y),
//       lq.plot(xs, yss, mark: none, stroke: colors.comment),
//       lq.plot(xs, ysa, mark: none, stroke: colors.purple),
//       lq.fill-between(
//         (-5.25, -5),
//         (ymin, ymin),
//         y2: (ymax, ymax),
//         fill: colors-l.red.transparentize(50%),
//       ),
//       lq.fill-between(
//         (5.25, 5),
//         (ymin, ymin),
//         y2: (ymax, ymax),
//         fill: colors-l.red.transparentize(50%),
//       ),
//     )
//   }))


A near zero training error means the model memorized these points and their
noise instead of the underlying function. A model must perform well on new,
unseen inputs, beyond the data it was trained on.

/ Inference: Using a trained model to make predictions on new, unseen data.
/ In-sample (training) error: on the data used for fitting (#tg[train data] in the
  diagram)
/ Out-of-sample (generalization) error: on unseen data (#tr[test data] in the
  diagram)

- A very complex model can have low training error but high test error.
  (overfitting $=>$ high variance, low bias)
- A very simple model can have both high training error and high test error.
  (underfitting $=>$ low variance, high bias)
The best model is usually somewhere in between.

=== Train/test split

The true generalization error needs future data we do not have. So we estimate
it from the data we already have:
- Shuffle first. The test rows must be a random sample, ordered data biases the
  estimate.
- Put $approx 80%$ in the #tg[training set] $->$ fit the model.
- Hold out $approx 20%$ as the #tr[test set] $->$ never touched during fitting.
- The test error estimates the generalization error.

=== Regression metrics

/ Mean squared error: squares each error, so large errors dominate. Unit of
  $y^2$.
  $ MSE = 1/n sum_(i=1)^n (y_i - hat(y)_i)^2 $
/ Mean absolute error: same unit as $y$, less sensitive to outliers.
  $ MAE = 1/n sum_(i=1)^n abs(y_i - hat(y)_i) $
/ Share of variance: 1 = perfect, 0 = as good as predicting the mean
  $overline(y)$, below 0 = worse.
  $
    R^2 = 1 - (sum_(i=1)^n (y_i - hat(y)_i)^2)/(sum_(i=1)^n (y_i - overline(y)_i)^2)
  $

#let rxs = range(9)
#let (rng, rys) = deviate-x-pn(rng, rxs.map(x => x / 2), m: 1 / 100)
#let (rng, rys1) = deviate-x-pn(rng, rys, m: 1 / 500)
#grid(
  columns: (1fr, 1fr, 1fr),
  align: center + horizon,
  ..(rys1, rys.map(_ => rys.sum() / rys.len()), rxs.rev().map(x => x / 2)).map(
    ys => diagram2d(
      title: $R^2 = #calc.round(r2(rys, ys), digits: 2)$,
      width: 5cm,
      height: 3cm,
      ylim: (0, 4.5),
      lq.scatter(rxs, rys, stroke: 2pt),
      lq.plot(rxs, ys, mark: none),
    ),
  )
)

=== Bias and variance

Perdiction error splits into two parts:

/ Bias: error from a too simple model (systematically off-target).
/ Variance: error from sensitivity to the particular training sample
  (predictions scatter).

#let (rng, lvx) = suiji.random-f(rng, size: 20)
#let (rng, lvy) = suiji.random-f(rng, size: 20)
#let lvx = lvx.map(x => x - .5)
#let lvy = lvy.map(y => y - .5)
#let bvdg = (xs, ys) => diagram2dnx(
  xlim: (-5, 5),
  ylim: (-5, 5),
  width: 5cm,
  height: 5cm,
  lq.ellipse(
    -4,
    -4,
    width: 8,
    height: 8,
    stroke: colors.darkblue,
    fill: colors-l.darkblue,
  ),
  lq.ellipse(
    -2.5,
    -2.5,
    width: 5,
    height: 5,
    stroke: colors.purple,
    fill: colors-l.purple,
  ),
  lq.ellipse(
    -1,
    -1,
    width: 2,
    height: 2,
    stroke: colors.red,
    fill: colors-l.red,
  ),
  lq.scatter(xs, ys, stroke: 2pt + colors.fg),
)
#block(breakable: false, table(
  columns: (auto, 1fr, 1fr),
  align: center + horizon,
  [], [low variance], [high variance],
  emph[low bias],
  bvdg(lvx, lvy),
  bvdg(lvx.map(x => x * 4), lvy.map(y => y * 4)),

  emph[high bias],
  bvdg(lvx.map(x => x + 2), lvy.map(y => y + 2)),
  bvdg(lvx.map(x => x * 4 + 1.5), lvy.map(y => y * 4 + 1.5)),
))


#table(
  columns: (1fr, 1fr),
  align: center,
  [Degree 1: high bias (underfitting)],
  [Degree 15: high variance (overfitting)],
  ..(1, 15).map(p => {
    let pls = ()
    let yss = xs.map(fn)
    for i in range(5) {
      let rng = suiji.gen-rng-f(i)
      let (rng, (train-x, train-y, test-x, test-y)) = mltyp.train-test-split(
        rng: rng,
        test-size: .2,
        _xs,
        _ys-train,
      )
      let model = polynomial-regression.with(train-x, train-y)
      pls.push(
        lq.plot(xs, xs.map(model(deg: p)), mark: none, stroke: colors.darkblue),
      )
    }
    diagram2dnx(
      width: 8cm,
      height: 5cm,
      ylim: (-7, 7),
      ..pls,
      lq.plot(xs, yss, mark: none, stroke: colors.comment + 2pt),
      lq.scatter(_xs, _ys-train, stroke: 3pt + colors.purple),
    )
  }),
)

Expected test error splits into three parts:

/ Bias#super[2]: falls as the model grows more complex
/ Variance: rises as the model grows more complex
/ Irreducible noise: stays constant, since no model can predict the noise in $y$

#let xse = lq.linspace(0, 4)
#let ysb = xse.map(x => if x <= 0 { 100 } else { (-calc.log(x) + 1) * 10 })
#let ysv = xse.map(x => x * x + 1)
#let yst = ysb.zip(ysv).map(((v, b)) => v + b)
#let _opty = calc.min(..yst)
#let _pos = yst.position(x => x == _opty)
#let optx = xse.at(_pos)
#let opty = ysv.at(_pos)
#align(center, {
  pad(left: 3cm, diagram2dnx(
    width: 10cm,
    legend: (position: (100%, 0pt)),
    ylim: (0, 20),
    xlabel: "Model complexity",
    ylabel: "Expected test error",
    lq.plot(xse, yst, mark: none, label: $"Total error"$),
    lq.plot(xse, ysb, mark: none, label: $"Bias"^2$),
    lq.plot(xse, ysv, mark: none, label: $"Variance"$),
    lq.line(
      (optx, 0),
      (optx, 20),
      stroke: colors.comment + 2pt,
      label: $"Optimum"$,
    ),
    lq.line(
      (0, opty),
      (xse.last(), opty),
      stroke: colors.fg + 2pt,
      label: $"Noise"$,
    ),
  ))
})

Their sum is U-shaped. The optimum complexity balances bias#super[2] and
variance, and even there the error stays above the noise level.
The goal is low bias and low variance, a model "as complex as the data permits".

=== scikit-learn

```py
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import PolynomialFeatures
from sklearn.linear_model import LinearRegression
from sklearn.metrics import mean_squared_error

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=0)
model = make_pipeline(PolynomialFeatures(degree=7), LinearRegression())
model.fit(X_train, y_train)
print(mean_squared_error(y_test, model.predict(X_test)), model.score(X_test, y_test))
```

= Regularization

We could reduce the variance of a complex model by removing features (lowering $p$).
This might worsen the results though and would require manual intervention.
What one can do instead is apply weights to the features.

== Measuring complexity and size

We can measure model complexity in three ways:
/ Degree of the polynomial: $p$
/ Number of features: $d$
/ Size of the weights: Size of $w_j$ that cancel $hat(y)_j$

We can measure the size in two ways:
/ Taxicab length: $ L_1 = sum_(j=1)^d abs(w_j) $
/ Squared length: $ L_2 = sum_(j=1)^d w^2_j $

== Adding a penalty to the loss

Training minimizes a _regularized loss_:
$
  L(w) = underbrace(1/n sum_(i=1)^n (y_i - hat(y)_i)^2, "fit the data using" MSE) +
  underbrace(lambda dot "penalty"(w), "keep weights small")
$

$lambda >= 0$ sets the balance, the penalty sums over $j = 1, ..., d$: the
intercept $w_0$ is not penalized.

Evaluation still happens with plain regression metrics (e.g. MSE) on held-out
data.

=== Parameters vs hyperparameters

#table(
  columns: (auto, auto, 1fr),
  [], [Parameters], [Hyperparameters],
  emph[Examples],
  $w_0, w_1, ..., w_d$,
  [degree $p$, regularization strength $lambda$],

  emph[Set by], [fit, minimizing the training loss], [you, before fit],
  emph[Learned from],
  [the training data],
  [a separate data set (never the training loss)],

  emph[sklearn],
  [```py coef_, intercept_```],
  [constructor arguments, e.g. ```py Ridge(alpha=...)```],
)

Learning $lambda$ by minimizing the training loss would always result in
overfitting, as the training loss is
smallest at $lambda = 0$. More hyperparameters follow the same pattern, like learning rate $alpha$, epochs
$E$, batch size $B$ or $k$ in KNN.

=== Ridge regression (L2)

$
  L_"Ridge" (w) = 1/n sum_(i=1)^n (y_i - hat(y)_i)^2 + lambda sum_(j=1)^d w^2_j
$
Large weights cost quadratically, so Ridge shrinks them smoothly. At
$lambda = 0$, the penalty disappears; larger $lambda$ favors smaller weights.

// #todo[W7B S7 question]

// #let xsrw = lq.linspace(-1, 2)
// #let xsrp = lq.linspace(0, 5)
// #let (rng, ysrp) = deviate-x-pn(rng, xsrp.map(x => x * x * x))
// #let w-eval = x => mse(xsrp, xsrp.map(polynomial-regression(
//   xsrp,
//   ysrp,
//   deg: 3,
// )))
// #table(
//   columns: (1fr, 1fr),
//   align: center + horizon,
//   [L2 penalty], [L1 penalty],
//   diagram2d(
//     // lq.plot(xsrp, ysrp),
//     // lq.plot(xsrp, xsrp.map(w-eval(1))),
//     lq.plot(xsrw, xsrw.map(w-eval)),
//   ),
// )

#todo[W7B S8,9 diagrams]

=== Lasso regression (L1)

$
  L_"Lasso" (w) = 1/n sum_(i=1)^n (y_i - hat(y)_i)^2 + lambda sum_(j=1)^d abs(w_j)
$
Many weights become $0$. That means if $w_j = 0$ then feature $x_j$ is not used
$=>$ feature selection built into training.
#todo[W7B S11,12 diagrams]

=== Ridge vs Lasso

#table(
  columns: (auto, auto, 1fr),
  [], [Ridge (L2)], [Lasso (L1)],
  emph[Penalty], $lambda sum_j w_j^2$, $lambda sum_j abs(w_j)$,
  emph[Effect on weights], [all shrink, stay nonzero], [many become exactly 0],
  emph[Use when],
  [many small effects, correlated features],
  [feature selection],

  emph[Closed form], [yes], [no (iterative solver)],
)

=== Finding the weights

/ Closed form: for least squares: one matrix solve, no iterations
  (```py LinearRegression```)
  $ w = (X^top X)^(-1) X^top y $
/ Ridge: still has a closed form ($w_0$ left out of the penalty)
  $
    w = (X^top X + lambda I)^(-1) X^top y
  $
/ Lasso: has none: $abs(w_j)$ has a kink at $0$. ```py Lasso``` uses _coordinate
  descent_, updating one weight at a time until nothing changes.

With very large $n$ or $d$ the matrix solve gets too expensive, so we use
iterative methods such as SGD, ```py SGDRegressor(penalty="l2", alpha=...)```

#todo[W7B S17..]

=== scikit-learn

```py
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import PolynomialFeatures, StandardScaler
from sklearn.linear_model import Ridge, Lasso

model = make_pipeline(
    PolynomialFeatures(degree=15, include_bias=False),
    StandardScaler(),          # details in Week 8
    Ridge(alpha=0.001),        # alpha = λ
)
model.fit(X_train, y_train)
model[-1].coef_, model[-1].intercept_   # w_1..w_d, w_0 (not penalized)
```

#notbox[
  scikit-learn calls $lambda$ ```py alpha```. Swap ```py Ridge``` for
  ```py Lasso(alpha=0.01)``` to get $L_1$.
  ```py LogisticRegression``` later uses $C = 1/lambda$.
]

= Feature Scaling

Magnitudes of weights $w_1$ and $w_2$ could be very different. A coefficient's
size reflects the *unit* of its feature and says nothing about how *important*
the feature is. For better comparison and analysis across features we should
scale/standardize them.

Scaling should happen before regularization (Ridge or Lasso). After standardization,
changing the original measurement units does not change the Lasso fit.

Standardization can also make gradient descent converge faster and more
reliably.
The loss surface may be very stretched: gradient descent will zigzag across
and require small steps to avoid overshooting. By putting features on comparable
scales the surface is more balanced, so updates can move toward the minimum more directly.
$arrow.t$ learning rate $arrow.b$ sensitivity to the choice of learning rate

== Scalers

#let (rng, xs) = suiji.integers(rng, high: 10, size: 10)
#let xs = xs.sorted()
#let (standard, minmax, robust) = autoscaler
#let scex = (d, fn) => block(breakable: false, exbox(grid(
  columns: (1fr, 4fr),
  d,
  grid(
    align: center + horizon,
    columns: range(xs.len() + 1).map(_ => 1fr),
    stroke: colors.fg,
    gutter: 0pt,
    inset: .5em,
    grid.cell(stroke: none, emph[$i$]), ..range(xs.len()).map(i => grid.cell(
      stroke: none,
      $#i$,
    )),
    emph[$x_j$], ..xs.map(x => $#calc.round(x, digits: 2)$),
    emph[$tilde(x)_j$], ..fn(xs).map(x => $#calc.round(x, digits: 2)$),
  ),
)))

=== StandardScaler

$
  mu_j = & 1/n sum_(i=1)^n x_(i j) && = "Mean" \
  sigma^2_j = & 1/n sum_(i=1)^n (x_(i j) - mu_j)^2 quad && = "Variance" \
  sigma_j = & sqrt(sigma^2_j) && = "Standard deviation" \
  tilde(x)_(i j) = & (x_(i j) - mu_j)/sigma_j
$
For every feature $j$ the
result is mean $mu_i = 0$ and standard deviation $sigma_i = 1$.
Standardization changes location and spread (shift and stretch only); it does not
make the distribution normal (the shape of the distribution stays the same).

#scex(
  $
         mu_j = & #calc.round(mean(xs), digits: 2) \
    sigma^2_j = & #calc.round(variance(xs), digits: 2) \
      sigma_j = & #calc.round(standard-deviation(xs), digits: 2) \
  $,
  standard,
)

=== MinMaxScaler

$
  tilde(x)_(i j) = (x_(i j) - min_i x_(i j))/(max_i x_(i j) - min_i x_(i j)) in
  [0, 1]
$
- To scale the feature to another range $[a,b]: a + tilde(x)_(i j) (b - a)$
- In code: ```py MinMaxScaler(feature_range=(a, b))```
- Example of range scaling: divide 8-bit pixel intensities by $255$ to map them
  from $[0, 255]$ to $[0, 1]$

#scex(
  $
    min_i x_(i j) = & #calc.min(..xs) \
    max_i x_(i j) = & #calc.max(..xs) \
  $,
  minmax,
)

=== RobustScaler

$
         "IQR"_j = & Q_3 - Q_1 \
  tilde(x)_(i j) = & (x_(i j) - "median"_j)/("IQR"_j)
$

- Median and IQR are less sensitive to extreme values than the mean and standard deviation
- The result is not in $[0, 1]$ and has no fixed standard deviation

#let q = quartile-i(xs)
#scex(
  $
    "median"_j = & #xs.at(q * 2) \
           Q_1 = & #xs.at(q) \
           Q_3 = & #xs.at(q * 3) \
       "IQR"_j = & #{ xs.at(q * 3) - xs.at(q) } \
  $,
  robust,
)

=== scikit-learn

```py
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import Lasso

pipe = make_pipeline(StandardScaler(), Lasso(alpha=1000))
pipe.fit(X_train, y_train)    # scaler.fit_transform, then Lasso.fit
pipe.score(X_test, y_test)    # scaler.transform, then Lasso.predict, R^2
pipe[-1].coef_                # coefficients per standard deviation
```

== Outliers

#let xs = (2, 3, 4, 4, 5, 5, 6, 7, 20)
#let xs1 = xs.slice(0, -1)
#tp[Purple] = ${tp(#xs1.map(x => $#x$).join($,$))}$ doesn't have outliers\
#td[Blue] = ${td(#xs.slice(0, xs.len() - 1).map(x => $#x$).join($,$)\,) tr(#xs.at(-1))}$ has an outlier\
#block(breakable: false, table(
  columns: (1fr, 1fr, 1fr),
  align: center + horizon,
  [StandardScaler], [MinMaxScaler], [RobustScaler],
  ..autoscaler
    .values()
    .map(f => diagram2d(
      yaxis: (ticks: none, lim: (0, 3)),
      width: 5cm,
      height: 3cm,
      lq.scatter(
        size: xs.map(x => xs.filter(xx => xx == x).len() * 50),
        f(xs),
        f(xs).map(_ => 1),
        color: (..range(xs.len() - 1).map(_ => colors.darkblue), colors.red),
      ),
      lq.scatter(
        size: xs1.map(x => xs1.filter(xx => xx == x).len() * 50),
        f(xs1),
        f(xs1).map(_ => 2),
      ),
      // lq.hboxplot(
      //   f(xs),
      //   f(xs1),
      // ),
    )),
))

== Comparison

#table(
  columns: 4,
  [scaler], [centers by], [divides by], [typical use],
  [StandardScaler],
  [mean],
  [standard deviation],
  [default for linear models, Ridge/Lasso, gradient descent],

  [MinMaxScaler],
  [min],
  [max − min],
  [bounded inputs (images for neural networks)],

  [RobustScaler], [median], [IQR], [features with strong outliers],
)

Distance-based models (e.g. KNN) also need scaled features.
The choice of scaler is a modeling decision, like $p$ or $lambda$.

== Scaling the target

Standardizing the target can make optimization numerically better behaved: the
model no longer has to fit outputs in the hundreds of millions,
so gradients and parameter values may be easier to manage. It's helpful, but
not always necessary.

If we standardize $y$ then the model's predictions represent standard deviations
from the target, not the target unit (e.g. dollars). Recovering the unit back
to e.g. dollars is as simple as just applying the inverse function of the
standardization.

The test set should *never* be standardized, otherwise information leaks from the
test data and makes the test score too optimistic.

#todo[ex: With raw features one $alpha$
  has to serve a gradient that is about 1'000 times larger for sqft_living than for bedrooms. ]

=== scikit-learn

```py
x_scaler = StandardScaler().fit(X_train)           # bedrooms, sqft_living
y_scaler = StandardScaler().fit(y_train.reshape(-1, 1))
model = LinearRegression().fit(x_scaler.transform(X_train),
                               y_scaler.transform(y_train.reshape(-1, 1)))
x_new = [[3, 2000]]                                # 3 bedrooms, 2000 sqft
y_tilde = model.predict(x_scaler.transform(x_new)) # 0.029 (standardized)
price = y_scaler.inverse_transform(y_tilde)        # 523'596 $
```
#notbox[
  ```py inverse_transform``` undoes the scaling: $y = tilde(y) sigma_y + mu_y$.
  The unscaled model predicts the same 523'596\$ for this house: scaling $y$ does not change
  the prediction.
]

= Cross-Validation

Up until now we fitted models with different values of $lambda$ using the same
#tg[training set]. We then chose the $lambda$ with the lowest #tr[test] $MSE$ and used the
test error to choose the polynomial degree $p$.

#grid(
  columns: (8fr, 2fr),
  gutter: 0pt,
  inset: .5em,
  grid.cell(fill: colors-l.green)[training 80%],
  grid.cell(fill: colors-l.red)[test 20%],
)

The problem with that is, that the test $MSE$ isn't a fair estimate of the
selected model's prediction error on new unseen data, as it can give an overly
optimistic estimate.

Solution: Choose on a #tp[validation set] -- the #tr[test set] is for the final check only.
#tp[Validation set]: data used to choose hyperparameters.
#tr[Test set]: independent evaluation after model selection.

#grid(
  columns: (6fr, 2fr, 2fr),
  gutter: 0pt,
  inset: .5em,
  grid.cell(fill: colors-l.green)[training 60%],
  grid.cell(fill: colors-l.purple)[validation 20%],
  grid.cell(fill: colors-l.red)[test 20%],
)

+ Fit models with different hyperparameter values on the training set
+ Compute each model's #tp[validation] $MSE$, select the hyperparameters with the lowest validation error
+ Fit a final model (with chosen hyperparameters) on the combined #tg[training]
  and #tp[validation] data
+ Compute the refitted model's #tr[test] MSE

== k-fold cross-validation

/ CV: Cross-Validation
/ LOOCV: Leave-One-Out CV

#grid(
  columns: 2,
  [
    + Split the data into $k$ approximately equal folds
    + Iterate $k$ times: each iteration treats one fold as the #tp[validation set] and the
      remaining $k - 1$ folds as the #tg[training set]
    + Fit the model on the #tg[training folds], generate predictions for the held‑out
      #tp[validation fold $f$], and compute the $MSE_f$ for that fold
    + Average the $MSE$s across all $k$ folds
    The resulting value estimates how well the model is expected to perform on
    unseen data, while reducing variance compared to a single train‑test split.
  ],
  [
    $ k = 5 $
    #grid(
      columns: (..range(5).map(_ => 1.5em), 3em),
      gutter: 1pt,
      inset: .5em,
      align: center + horizon,
      ..range(5)
        .map(i => (
          ..range(i).map(_ => grid.cell(fill: colors-l.green)[t]),
          grid.cell(fill: colors-l.purple)[v],
          ..range(4 - i).map(_ => grid.cell(fill: colors-l.green)[t]),
          $tp(MSE_#i)$,
        ))
        .join(),
    )],
)

$
  MSE_"CV" = 1/k sum_(f=1)^k MSE_f
$

We only train using folds but deploy a line refit on all of the points (no split).

/ K‑fold cross‑validated RMSE: Square‑root of the average squared prediction
  error obtained when a model is evaluated using k‑fold cross‑validation. Take
  the square root as last step to obtain the cross‑validated RMSE.

#exbox(todo[W8 S19])

=== Number of folds

Common choices are 5 or 10 folds.

#table(
  columns: (1fr, 1fr, 1fr, 3fr),
  [folds], [data per fit], [fits], [behavior],
  [$2$-fold], [$50%$], [$2$ fits], [pessimistic, the model sees half the data],
  [$5$- or $10$-fold], [$80$ - $90%$], [$5$ or $10$ fits ], [the usual default],
  [LOOCV],
  [$n−1$ samples],
  [$n$ fits ],
  [maximum training data, expensive for large $n$],
)

== Use-Cases

#todo[W8 S23.. code examples]

+ A more stable estimate of the generalization error
  - average the validation MESs of the 5-fold CV runs
+ Choosing hyperparameters with cross-validation
  - For each candidate (combinations of $p$ and $lambda$) run 5-fold CV and
    select the hyperparameters resulting in the lowest mean validation MSE
  - Fit a new model using the chosen hyperparameters on all of the data and
    compute final model's test MSE on the untouched test set

Using Grid search one can check $n times m$ combinations for e.g. $n$ possible $p$
and $m$ possible $lambda$ values to find the best combination.

=== scikit-learn

```py
from sklearn.model_selection import KFold, cross_val_score

pipe = make_pipeline(StandardScaler(), LinearRegression())
cv = KFold(n_splits=5, shuffle=True, random_state=0)
neg_mse = cross_val_score(pipe, X_train, y_train, cv=cv,
                          scoring="neg_mean_squared_error")
fold_mse = -neg_mse                    # flip the sign back
print("CV MSE:", fold_mse.mean(), fold_mse.std())
```

#notbox[
  scikit-learn uses a higher is better scoring
  convention. It returns negative MSE, so negate
  the scores to recover MSE.

  In each round, the pipeline fits the scaler and
  regression model using only that round's
  training folds.
]

#todo[W8B S29 GridSearchCV]

== Intermediary summary

#todo[put into appropriate section]

#table(
  columns: 3,
  [hyperparameter], [model], [how to choose it],
  [degree $p$], [polynomial regression], [5-fold CV],
  [$lambda$ (```py alpha```)], [Ridge, Lasso], [5-fold CV on a log grid],
  [scaler],
  [StandardScaler, MinMaxScaler, RobustScaler],
  [data properties or a grid entry],

  [number of folds],
  [Cross-validation],
  [not tuned: 5 or 10, LOOCV for tiny data],
)

= Classification

== Binary Classification

Binary classification is the process of putting results into one of only two possible
categories/classes.

A model gives each item a probability $hat(p) = P(y=1 | x)$ of falling into one
of the classes.

We can turn it into the class through comparing the probability with a _decision
threshold_ $tau$: $ tau = 0.5, quad "class" = cases(
  1 quad & hat(p) >= tau,
  0 quad & hat(p) < tau,
) $

Linear regression with a threshold wouldn't provide the appropriate results, as
seen here: (MSE punishes predictions that are too sure $=>$ first green point
gets classified as red)

#grid(
  columns: (1fr, 1fr),
  align: center,
  [OK], [NOK],
  ..(
    ((1, 2, 3, 4, 5, 6), (-1, -1, -1, 1, 1, 1)),
    ((1, 2, 3, 4, 5, 6, 15), (-1, -1, -1, 1, 1, 1, 1)),
  ).map(((xs, ys)) => {
    let (m, b) = linear-regression(xs, ys)
    let xsl = lq.linspace(0, 15)
    let ysl = xsl.map(x => m * x + b)
    let i = ysl.position(x => x >= 0)
    let n = xsl.at(i)

    diagram2dnx(
      ylim: (-1.5, 1.5),
      height: 5em,
      width: 20em,
      lq.fill-between(
        xsl.slice(i),
        ysl.slice(i).map(_ => 1.5),
        y2: ysl.slice(i).map(_ => -1.5),
        fill: colors-l.green.transparentize(50%),
      ),
      lq.fill-between(
        xsl.slice(0, i + 1),
        ysl.slice(0, i + 1).map(_ => 1.5),
        y2: ysl.slice(0, i + 1).map(_ => -1.5),
        fill: colors-l.red.transparentize(50%),
      ),
      lq.scatter(
        xs,
        ys,
        color: (
          ..range(3).map(_ => colors.red),
          ..range(xs.len() - 3).map(_ => colors.green),
        ),
        stroke: 3pt,
      ),
      lq.plot(xsl, ysl, mark: none, stroke: colors.purple),
      lq.line((n, -1.5), (n, 1.5)),
    )
  }),
)

== Logistic Regression

A better approach is to calculate a probability using a

/ Classifier: Turns a linear score $in RR$ into a probability between $[0;1]$.
  Its output is a number between $0$ and $1$: $hat(p) = P(y=1 | x)$,
  driven by the linear score $z = w_0 + w^top x$

Logistic regression adds a classifier $p_t (b)$, which calculates
the *probability* that an entry with a particular feature falls into a specific
category/class.

In logistic regression the task of identifying a probability distribution $p_t
(b)$ that serves our needs is solved with the help of the sigmoid function:

#shared.sigmoid-def
#shared.sigmoid-obs

Given the features $x$, the Probability of category $1$ is $hat(p) = sigma(z)$, where $z
= w_0 + w_1 x_1 + ... + w_d x_d$. The final category is $hat(y) = 1 "if" hat(p) >= tau$.

#{
  let node = node.with(shape: fletcher.shapes.pill)
  align(center, diagram(
    spacing: 2em,
    node((0, 0), $x$),
    edge("-|>"),
    node((1, 0), $z = w_0 + w_1 x_1 + ... + w_d x_d$),
    edge("-|>"),
    node((2, 0), $hat(p) = sigma(z)$),
    edge("-|>"),
    node((3, 0), $hat(y) = 1 "if" hat(p) >= tau$),
  ))
}

=== Odds

$ "odds" = hat(p)/(1 - hat(p)) = e^z $

Probabilities live in $(0,1)$, odds in $(0,oo)$ and log-odds in $(-oo, oo)$ (the
same range as a linear score $z$).
Logistic regression assumes the log-odds are a linear score of the features. The
sigmoid function converts that score back into a probability:
$
  ln hat(p)/(1-hat(p)) = & z = w_0 + w^top x \
           e^z/(1+e^z) = & hat(p) = 1/(1 + e^(-z)) = sigma(z)
$

The model is now thus: $hat(p)_i = sigma(w_0 + w_1 x_i)$. What is left is to
choose $w_0$ and $w_1$ to fit the labeled training data.

=== Loss function

With a sigmoid, MSE can have flat regions (non-convex $=>$ plateaus) where
gradient descent makes very slow progress. The loss function $L(w_0, w_1)$ can
be used instead. The optimization of $L$ can be done just as before, e.g.
using gradient descent.

#let dxs = (1, 2, 3, 4, 5, 6, 15)
#let dys = (-1, -1, -1, 1, 1, 1, 1)
#let ps = w => dxs.map(x => mltyp.sigmoid(-10 + x * w))
#let mfn = w => mse(dys, ps(w))
#let lls = (ys, ys2) => (
  -1
    / ys.len()
    * ys
      .zip(ys2)
      .map(
        ((y, p)) => (
          y * calc.ln(p)
            + (1 - y) * (if 1 - p <= 0 { -99999 } else { calc.ln(1 - p) })
        ),
      )
      .sum()
)
#let lfn(w) = lls(dys, ps(w))
#let xs = lq.linspace(-5, 15, num: 200)
#let lys = xs.map(lfn)
#let mys = xs.map(mfn)
#let lmin = lys.position(x => x <= calc.min(..lys))
#let mmin = mys.position(x => x <= calc.min(..mys))
#grid(
  columns: (1fr, 1fr),
  align: center,
  diagram2d(
    ylabel: $MSE$,
    xlabel: $w_1$,
    ylim: (-.05, .5),
    lq.plot(xs, mys, mark: none),
    // lq.line((xs.at(mmin), 0), (xs.at(mmin), mys.at(mmin)), stroke: red + 2pt)
  ),
  diagram2d(
    ylabel: $L$,
    xlabel: $w_1$,
    // ylim: (-.05, .5),
    lq.plot(xs, lys, mark: none),
    // lq.line((xs.at(lmin), 0), (xs.at(lmin), lys.at(lmin)), stroke: red + 2pt)
  ),
)

// #let (predict-proba,) = (mltyp.logistic-regression().fit)(dxs.map(x=>(x,)), dys)
// #let pys = xs.map(x=>predict-proba((x,)).at(0))
//
// #diagram2d(
//   lq.plot(xs, pys),
// )

#todo[W9A S23 diagram]

We want a small penalty if prediction and label agree, and a large penalty if
they disagree.

Choose $w$ so that the observed labels are as likely as possible:
$
  & product_({i | y_i = 1}) hat(p)_i && dot product_({i | y_i = 0}) (1 - hat(p)_i) \
  & sum_({i | y_i = 1}) ln hat(p)_i && dot sum_({i | y_i = 0}) ln (1 - hat(p)_i) \
  L(w) = & -1/n sum_(i=1)^n y_i ln hat(p)_i && + (1 - y_i) ln (1 - hat(p)_i) \
$

#todo[MathFML]

=== Gradient descent

$
                    w_(j+1) = & w_j - gamma (partial L)/(partial w_j) \
  (partial L)/(partial w_j) = & 1/n sum_(i=1)^n underbrace(
                                  (hat(p)_i - y_i),
                                  "Error"
                                ) underbrace(x_(i j), "Feature") \
  (partial L)/(partial w_0) = & 1/n sum_(i=1)^n (hat(p)_i - y_i) \
$

// #grid(
//   columns: (1fr, 1fr),
//   align: center,
//   ..(
//     ((1, 2, 3, 4, 5, 6), (-1, -1, -1, 1, 1, 1)),
//     ((1, 2, 3, 4, 5, 6, 15), (-1, -1, -1, 1, 1, 1, 1)),
//   ).map(((xs, ys)) => {
//     let xsl = lq.linspace(0, 15)
//     let (predict-proba,) = (mltyp.logistic-regression().fit)(xs.map(x=>(x,)), ys)
//     let ysl = xsl.map(x=>predict-proba((x,)).at(0) - .5)
//     let i = ysl.position(x => x >= 0)
//     let n = xsl.at(i)
//
//     diagram2dnx(
//       ylim: (-1.5, 1.5),
//       height: 5em,
//       width: 20em,
//       lq.fill-between(
//         xsl.slice(i),
//         ysl.slice(i).map(_ => 1.5),
//         y2: ysl.slice(i).map(_ => -1.5),
//         fill: colors-l.green.transparentize(50%),
//       ),
//       lq.fill-between(
//         xsl.slice(0, i + 1),
//         ysl.slice(0, i + 1).map(_ => 1.5),
//         y2: ysl.slice(0, i + 1).map(_ => -1.5),
//         fill: colors-l.red.transparentize(50%),
//       ),
//       lq.scatter(
//         xs,
//         ys,
//         color: (
//           ..range(3).map(_ => colors.red),
//           ..range(xs.len() - 3).map(_ => colors.green),
//         ),
//         stroke: 3pt,
//       ),
//       lq.plot(xsl, ysl, mark: none, stroke: colors.purple),
//       lq.line((n, -1.5), (n, 1.5)),
//     )
//   }),
// )

#todo[W9A S28 diagram]

=== scikit-learn

```py
from sklearn.linear_model import LogisticRegression

X, y = df[["workex", "bsc"]], df["admitted"]
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, stratify=y, random_state=0)
model = make_pipeline(StandardScaler(), LogisticRegression())
model.fit(X_train, y_train)
p_hat = model.predict_proba(X_test)[:, 1]
y_pred = model.predict(X_test)        # uses tau = 0.5
log_loss(y_test, p_hat)               # 0.22
```

=== Linear vs Logistic regression

#table(
  columns: (auto, 1fr, 1fr),
  [], [linear regression], [logistic regression],
  [target], [a number, e.g. price], [a class, $y in {0, 1}$],
  [score], $z = w_0 + w^top x$, [same $z$],
  [output],
  $hat(y) = z$,
  [$hat(p) = sigma(z)$, then $hat(y) = 1 "if" hat(p) >= tau$],

  [loss], [MSE], [log loss (cross-entropy)],
  [training],
  [closed form or gradient descent],
  [gradient descent, gradient $(hat(p)_i - y_i) x_(i j)$],

  [regularization],
  ```py Ridge(alpha=lambda)```,
  ```py LogisticRegression(C=1/lambda)```,

  [choosing $lambda$], [CV on the training data], [same],
)

== Naive Bayes

Logistic regression learns the boundary between the two classes (discriminative),
multinomial naive bayes classifier learns how each class generates its data
(generative).
It assumes that all features are independent of each other, which is why it is
called naive. That is not true for real text, e.g. "win" and "free" often come
together.

#notbox(title: [Why we still use it])[
  Words that come together count as separate evidence, so the probabilities come out too
  extreme. Correlated words can produce overconfident probabilities, even when the predicted
  class is correct.]

Compared to Logistic regression, which needs a lot of data, Naive Bayes works
with few labels (although struggles with too many) but tends to underperform.
Which one to choose depends (as always) on the data we're working with.

#exbox(title: "Bayes' rule, applied to spam", [
  $
    P("spam" | "hurry") = (td(P("hurry" | "spam")) dot tp(P("spam")))/tg(P("hurry"))
  $
  / likelihood: If the e-mail is spam: how likely does it contain "hurry"?
  / #tp[prior]: Before I read the e-mail: how likely is spam?
  / #tg[evidence]: How common is "hurry" in all e-mails?
])

Let $y$ be the class variable and $X = (x_1, x_2, ..., x_n)$ the feature vector.
Using the naive conditional independence assumption that
$ P(x_1, x_2, ..., x_n|y) = P(x_1|y) dot P(x_2|y) dot ... dot P(x_n|y) $
for all $i$ this relationship is simplified to
$
  P(y|x_1, x_2, ..., x_n) = P(y|X) = & (P(y) product_(i=1)^n P(x_i|y))/P(x_1, x_2, ..., x_n) \
  <=> P(y|X) prop & P(y) product_(i=1)^n P(x_i|y)
$
Now we can predict the class by selecting the highest probability:
$ hat(y) = argmax_y P(y|X) $
Since the denominator is constant for a given input, we can also use the following
classification rule:
$ hat(y) = argmax_y P(y) product_(i=1)^n P(x_i|y) $

#exbox(breakable: true, title: $y in {tr("spam"), tg("ham")}$)[
  #let cntw(ws) = w => ws.fold(0, (a, c) => a + c.matches(w).len())
  #let words = ("Dear", "Friend", "Money", "Free", "Dan", "CockEnlarger9000")
  #let spams = (
    "Dear CockEnlarger9000",
    "Free Money",
    "Try CockEnlarger9000 Free",
  )
  #let hams = (
    "Dear Friend",
    "Money for nothing",
    "Dear Dan",
    "Are you Free tomorrow?",
    "My Friend",
    "Dan My Friend",
  )
  #let ham = words.map(cntw(hams))
  #let spam = words.map(cntw(spams))

  We have a _vocabulary_ of $d = #words.len()$ fixed words #to-math-set(words) and a _bag_ of
  words $x$ for each email (table below) which loses the order and only preserves
  information of the count of the words in the vocabulary.

  $
    x in {0,1}^d, quad x_j = 1 "if word" j "occurs" quad "Row 1": x =
    (1,0,0,0,0,1)
  $

  Here we have a total number of matching words in the #tr[spam dataset: #spam.sum()], and in the
  #tg[ham dataset: #ham.sum()].

  #table(
    columns: 2 + words.len(),
    [e-mail], [class], ..words,
    ..spams
      .map(s => (s, tr[Spam], ..words.map(w => $#s.matches(w).len()$)))
      .join(),
    ..hams
      .map(s => (s, tg[Ham], ..words.map(w => $#s.matches(w).len()$)))
      .join(),
  )


  #grid(
    columns: (1fr, 1fr),
    [
      #v(.5em)
      Probability of seeing "Dan", given a #tg[ham] email (_likelihood_): $ P("Dear"|tg("ham"))
      = n_(y j)/n_y = 2/tg(9) $
      Probability of an email being #tg[ham] (_prior_): $ P(tg("ham")) = n_y/n = tg(9)/(tg(9) +
      tr(6)) = 3/5 $
    ],
    diagram2d(
      xaxis: (ticks: range(spam.len()).map(x => x * 2 + 1.5).zip(words)),
      ylabel: "Word count",
      width: 8cm,
      lq.bar(
        range(spam.len()).map(x => x * 2 + 1.1),
        spam,
        width: 40%,
        label: [Spam],
        stroke: colors.red,
        fill: colors-l.red,
      ),
      lq.bar(
        range(ham.len()).map(x => x * 2 + 1.9),
        ham,
        width: 40%,
        label: [Ham],
        stroke: colors.green,
        fill: colors-l.green,
      ),
    ),
  )

  Probability an email is #tg[ham] and contains $x="Dear Money"$ (_joint
  probability_):
  $
    P(tg("ham"),x)
    = P(tg("ham")) dot P("Dear"|tg("ham")) dot P("Money"|tg("ham")) = tg(3/5) dot
    2/tg(9) dot 1/tg(9) = 6/405 approx 0.01481481481
  $

  Probability that it is #tr[spam] and contains $x$: $ P(tr("spam"),x)
  = P(tr("spam")) dot P("Dear"|tr("spam")) dot P("Money"|tr("spam")) = tr(2/5) dot
  1/tr(6) dot 1/tr(6) = 1/90 approx 0.01111111111 $

  Probability that it is #tr[spam], given that it contains $x="Dear Money"$ (_posterior_):
  $
    P(tr("spam")|x) & = P(tr("spam"),x)/(P(tr("spam"),x) + P(tg("ham"),x))
                      approx 0.0111/(0.0111 + 0.0148) && approx 0.4285 \
     P(tg("ham")|x) &                                 && approx 0.5715 \
          => hat(y) & = argmax_y P(y|x) = tg("ham")
  $

]

=== Laplace smoothing

If we get new data containing a word that hasn't been observed in #tg[ham] or
#tr[spam] training examples then that word zeroes out the probability for class. This
problem can be overcome using laplace smoothing, through adding a "pseudo-count"
$alpha$ (usually $1$) to every word for each class.

$
  & (n_j + alpha)/(n + K dot alpha) \
  => P("unseen outcome") approx & alpha/(K alpha) && =^(alpha = 1) 1/K
$

where $K$ is the possible number of outcomes of a feature.
- Small $alpha$: estimates stay closer to observed frequencies.
- Large $alpha$: estimates move toward a uniform distribution $1/K$ \
  $=>$ estimated outcome probabilities are more uniform.

#exbox(title: [$K = 2$, word is either present or absent], table(
  columns: (1fr, 1fr),
  [Counted], [Smoothed],
  $ n_(y j)/n_y $, $ (n_(y j) + 1)/(n_y + 2) $,
  table(
    columns: (auto, 1fr, 1fr),
    [word], $P("word" | tr("spam"))$, $P("word" | tg("ham"))$,
    [free], $4/4 = 1.00$, $1/6 = 0.17$,
    [win], $2/4 = 0.50$, $tr(0/6 = 0)$,
    [tomorrow], $2/4 = 0.50$, $5/6 = 0.83$,
    [meeting], $tr(0/4 = 0)$, $4/6 = 0.67$,
    [report], $1/4 = 0.25$, $4/6 = 0.67$,
  ),
  table(
    columns: (auto, 1fr, 1fr),
    [word], $P("word" | tr("spam"))$, $P("word" | tg("ham"))$,
    [free], $5/6 = 0.83$, $2/8 = 0.25$,
    [win], $3/6 = 0.50$, $1/8 = 0.13$,
    [tomorrow], $3/6 = 0.50$, $6/8 = 0.75$,
    [meeting], $1/6 = 0.17$, $5/8 = 0.63$,
    [report], $2/6 = 0.33$, $5/8 = 0.63$,
  ),

  [
    "Win meeting tomorrow":
    #tr[spam] $0$, #tg[ham] $0$: no answer
  ],
  [
    "Win meeting tomorrow":
    #tr[spam] $0.017$, #tg[ham] $0.037$: $P(tr("spam")|x) approx 0.31$
  ],
))

=== Comparison to Bayes with joint counts

#table(
  columns: (auto, 1fr, 1fr),
  [], [Bayes with joint counts], [Naive Bayes],
  emph[Definition],
  align(horizon, $ P(y|X) prop P(y) dot P(X|y) $),
  $ P(y|X) prop P(y) dot product_(i=1)^n P(x_i|y) $,

  emph[Procedure],
  [Count the whole feature combination.],
  [Multiply individual feature likelihoods.],

  emph[Example],
  [Count emails where "free" and "tomorrow" are both present.],
  [
    Multiply the probability that "free" is present in spam emails by the
    probability that "tomorrow" is present in spam emails.
  ],

  emph[Useful when],
  [Few features; enough data for joint counts.],
  [Many features; rare combinations.],
)

#exbox(breakable: true, title: "Bayes with joint counts", [
  $x$: free and tomorrow both present. Training data: 4 spam, 6 ham.

  Of the 4 #tr[spam] training emails, 2 contain both words.
  Of the 6 #tg[ham] training emails, 1 contains both words.

  + Numerators: prior $dot$ joint likelihood
    #table(
      columns: (1fr, 1fr, 2fr, 2fr),
      [Class], [Prior], [Joint likelihood], [Numerator: $P(y) P(x|y)$],
      tr[spam], $0.4$, $2/4 = 0.50$, $0.4 dot 2/4 = 0.20$,
      tg[ham],
      $0.6$,
      $1/6
      approx 0.167$,
      $0.6 dot 1/6 = 0.10$,
    )
  + Evidence: add the spam and ham numerators $P(X) = tr(0.20) + tg(0.10) = 0.30$
  + Posteriors: divide each numerator by $P(X)$
    $
      P(#tr[spam]|X) = & 0.20/0.30 approx 0.67 \
       P(#tg[ham]|X) = & 0.10/0.30 approx 0.33
    $
])

#exbox(title: "Naive Bayes", [
  Same features and priors. Assume independence within each class.

  In the training data, every #tr[spam] email contained "free"
  and half the #tr[spam] emails contained "tomorrow".
  One #tg[ham] email contained "free" and five #tg[ham] emails contained "tomorrow".

  + Numerators: prior $dot$ individual word likelihoods
    #table(
      columns: (1fr, 1fr, 2fr, 2fr),
      [Class],
      [Prior],
      [Word likelihoods:\ $"free" dot "tomorrow"$],
      [Numerator:\ $"prior" dot "word likelihoods"$],

      tr[spam], $0.4$, $1 dot 1/2 = 1/2$, $0.4 dot 1/2 = 0.20$,
      tg[ham], $0.6$, $1/6 dot 5/6 = 5/36$, $0.6 dot 5/36 approx 0.0833$,
    )
  + Evidence: add the spam and ham numerators $P(X) = tr(0.20) + tg(0.0833) = 0.2833$
  + Posteriors: divide each numerator by $P(X)$
    $
      P(#tr[spam]|X) approx & 0.20/0.2833 approx 0.71 \
       P(#tg[ham]|X) approx & 0.0833/0.2833 approx 0.29
    $
])

=== scikit-learn

```py
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.naive_bayes import BernoulliNB

vec = CountVectorizer(binary=True)       # bag-of-words, 0/1
X = vec.fit_transform(mails)             # 10 x 5 matrix
nb = BernoulliNB(alpha=1.0).fit(X, y)    # counting + Laplace
X_new = vec.transform(["Free tomorrow", "Win meeting tomorrow"])
nb.predict_proba(X_new)[:, 1]            # array([0.77, 0.16])
```

== Classifier evaluation

#let TP = math.op("TP")
#let TN = math.op("TN")
#let FP = math.op("FP")
#let FN = math.op("FN")
#let FPR = math.op("FPR")
#let TPR = math.op("TPR")
#let AUC = math.op("AUC")

/ Confusion matrix: A table that shows how well a classification model predicts
  by comparing the true (actual) labels to the predicted labels. $n = TP + FP + TN + FN$
  #grid(
    columns: (10em, 10em),
    inset: .5em,
    gutter: 0pt,
    grid.cell(fill: colors-l.green)[True Positive #h(1fr) ($TP$)],
    grid.cell(fill: colors-l.red)[False Positive  #h(1fr) ($FP$)],
    grid.cell(fill: colors-l.red)[False Negative  #h(1fr) ($FN$)],
    grid.cell(fill: colors-l.green)[True Negative #h(1fr) ($TN$)],
  )

// TODO:
// #let (font, code-f, math-f) = i18n-fonts(language: "en", fsize: 11pt)
// #let xf = text.with(..font)

#let cm = (tp, fp, fn, tn) => {
  h(4em)
  grid(
    columns: (1.5em, 1.5em),
    rows: (1.5em, 1.5em),
    gutter: 1pt,
    align: center + horizon,
    ..(tp, fp, fn, tn)
      .enumerate()
      .map(((i, t)) => {
        let ts = ($TP$, $FP$, $FN$, $TN$)
        let f = if i == 1 or i == 2 { colors-l.red } else { colors-l.green }
        let s = if t {
          if i == 1 or i == 2 { colors.red } else { colors.green }
        } else { none }
        grid.cell(
          fill: if t { f } else { f.lighten(50%) },
          stroke: s,
          text(.75em, ts.at(i)),
        )
      }),
  )
}

/ Accuracy: Accuracy counts every mistake equally. But false positives and false negatives can have very
  different consequences. With class imbalance (e.g. 90% of emails being #tg[ham]), a constant prediction of the majority class reaches high accuracy.
  Accuracy alone cannot detect this.
  $ "accuracy" = (TP+TN)/n #cm(true, false, false, true) $
/ Precision: Use precision when false positives are expensive. "Of the negatives
  the model labeled, how many are actually negative?".
  $
    "precision" = TP/(TP +
    FP) #cm(true, true, false, false)
  $
/ TPR: True Positive Rate, also called _sensitivity_ or _recall_. Use recall when false negatives are expensive. "How many
  actual positives did the model correctly identify?". Can be "cheated" by only
  predicting "true".
  $ TPR = TP/(TP + FN) #cm(true, false, true, false) $
/ FPR: False Positive Rate, also called _fallout_. "How many actual negatives
  did the model incorrectly label as positive?". Can be "cheated" by only
  predicting "false".
  $ FPR = FP/(FP + TN) #cm(false, true, false, true) $
/ F1: Harmonic mean of precision and recall. High if only both are high. $ F_1 = 2 dot ("precision" dot "recall")/("precision" + "recall") $
/ F-beta: $
    F_beta = & (1+beta^2) dot ("precision" dot "recall")/(beta^2 dot "precision" +
               "recall") \
  $
  - $beta = 1 : F_1$, both errors count the same
  - $beta < 1 :$ precision counts more
  - $beta > 1 :$ recall counts more

#let _roc-calc(ytrue, proba, pos-label: 1.0) = {
  let n = ytrue.len()
  let np = ytrue.filter(v => v == pos-label).len()
  let nn = n - np
  let asc = range(n).map(i => (proba.at(i), ytrue.at(i))).sorted()
  let ordered = range(n).map(i => asc.at(n - 1 - i))
  let tp = 0
  let fp = 0
  let fpr = (0.0,)
  let tpr = (0.0,)
  let i = 0
  while i < n {
    let score = ordered.at(i).at(0)
    let j = i
    while j < n and calc.abs(ordered.at(j).at(0) - score) < 1e-12 {
      if ordered.at(j).at(1) == pos-label { tp += 1 } else { fp += 1 }
      j += 1
    }
    fpr += (fp / nn,)
    tpr += (tp / np,)
    i = j
  }
  (fpr: fpr, tpr: tpr)
}
#let _knn-predict(X, y, q, k) = {
  let dists = X.map(pt => distance-euclid(q, pt))
  let idx = range(X.len())
    .sorted(by: (i, j) => dists.at(i) < dists.at(j))
    .slice(0, k)
  let labels = ()
  let counts = ()
  for i in idx {
    let l = y.at(i)
    let found = labels.position(x => x == l)
    if found == none {
      labels += (l,)
      counts += (1,)
    } else {
      counts = counts
        .enumerate()
        .map(((ci, c)) => if ci == found { c + 1 } else { c })
    }
  }
  let best = counts.fold(0, (acc, v) => if v > acc { v } else { acc })
  labels.at(counts.position(x => x == best))
}
#let (w10-rng, w10-spam) = suiji.normal(
  suiji.gen-rng-f(1),
  loc: 0.7,
  size: 40,
  scale: 0.15,
)
#let (w10-rng, w10-ham) = suiji.normal(w10-rng, loc: 0.3, size: 60, scale: 0.15)
#let w10-proba = w10-spam + w10-ham
#let w10-y = range(40).map(_ => 1.0) + range(60).map(_ => 0.0)
#let _w10roc = _roc-calc(w10-y, w10-proba)
#let w10-fpr = _w10roc.fpr
#let w10-tpr = _w10roc.tpr
#let _w10iris = mltyp.make-iris().at(1)
#let w10-ix = _w10iris.data.map(p => p.at(2))
#let w10-iy = _w10iris.data.map(p => p.at(3))
#let w10-pts = w10-ix.zip(w10-iy)
#let w10-sepl = _w10iris.data.map(p => p.at(0))
#let w10-pw = _w10iris.data.map(p => p.at(3))

#let roc-auc(r) = (
  range(r.tpr.len() - 1)
    .map(i => (
      (r.tpr.at(i + 1) + r.tpr.at(i)) * (r.fpr.at(i + 1) - r.fpr.at(i)) / 2
    ))
    .sum()
)
#let zscore(a) = {
  let m = a.sum() / a.len()
  let s = calc.sqrt(a.map(x => (x - m) * (x - m)).sum() / a.len())
  a.map(x => (x - m) / s)
}
#let _auc = roc-auc(_w10roc)
#let _tp5 = w10-spam.filter(x => x >= 0.5).len()
#let _fp5 = w10-ham.filter(x => x >= 0.5).len()
#let _tpr5 = _tp5 / w10-spam.len()
#let _fpr5 = _fp5 / w10-ham.len()
#let _irlabs = _w10iris.target
#let _nearest-idx = (X, q, k) => (
  range(X.len())
    .sorted(by: (i, j) => (
      distance-euclid(q, X.at(i)) < distance-euclid(q, X.at(j))
    ))
    .slice(0, k)
)

// W12 helpers (iris petal length/width classification)
#let _i2labs = _irlabs
#let _i2x = w10-ix
#let _i2y = w10-iy
#let _i2pts = w10-pts
#let _i2col = _i2labs.map(l => color-cycle.at(l))
#let w12-class-pane(model, xarr, yarr, title, xl, yl, gxr, gyr) = {
  let fitted = (model.fit)(_i2pts, _i2labs)
  let xe = lq.linspace(gxr.at(0), gxr.at(1), num: 50)
  let ye = lq.linspace(gyr.at(0), gyr.at(1), num: 50)
  let zf = (xi, yi) => (fitted.predict)(((xi, yi),)).at(0)
  diagram2dbx(
    width: 11em,
    height: 9em,
    xlabel: xl,
    ylabel: yl,
    title: title,
    lq.colormesh(
      xe,
      ye,
      zf,
      map: (color-cycle.at(0), color-cycle.at(1), color-cycle.at(2)),
      min: 0,
      max: 2,
      z-index: 1,
    ),
    lq.scatter(xarr, yarr, size: 3.5pt, color: _i2col),
  )
}
#let w12-ovr-class(xq) = {
  let best = 0
  let bp = 0.0
  for c in range(3) {
    let yb = _i2labs.map(v => if v == c { 1.0 } else { 0.0 })
    let m = (mltyp.logistic-regression().fit)(_i2pts, yb)
    let p = (m.predict-proba)((xq,)).at(0)
    if p > bp {
      bp = p
      best = c
    }
  }
  best
}
#let w12-ovr-pane(xarr, yarr, title, xl, yl, gxr, gyr) = {
  let xe = lq.linspace(gxr.at(0), gxr.at(1), num: 50)
  let ye = lq.linspace(gyr.at(0), gyr.at(1), num: 50)
  let zf = (xi, yi) => w12-ovr-class((xi, yi))
  diagram2dbx(
    width: 11em,
    height: 9em,
    xlabel: xl,
    ylabel: yl,
    title: title,
    lq.colormesh(
      xe,
      ye,
      zf,
      map: (color-cycle.at(0), color-cycle.at(1), color-cycle.at(2)),
      min: 0,
      max: 2,
      z-index: 1,
    ),
    lq.scatter(xarr, yarr, size: 3.5pt, color: _i2col),
  )
}
#let _ab-pts = (
  (1.0, 2.0, 1),
  (2.0, 8.0, 1),
  (1.0, 5.0, 1),
  (2.0, 9.0, 1),
  (5.0, 7.0, 1),
  (6.0, 8.0, 1),
  (1.0, 6.0, 0),
  (3.0, 2.0, 0),
  (7.0, 8.0, 0),
  (9.0, 4.0, 0),
)
#let w12-adaboost-grid() = {
  let pred1 = p => p.at(0) < 2.5
  let pred2 = p => p.at(1) > 6.5
  let pred3 = p => p.at(0) < 7.75
  let preds = (pred1, pred2, pred3)
  let lines = (
    ((2.5, 0), (2.5, 10)),
    ((0, 6.5), (10, 6.5)),
    ((7.75, 0), (7.75, 10)),
  )
  let titles = ("first round", "second round", "third round")
  let w = _ab-pts.map(_ => 1.0)
  let panes = ()
  for round in range(3) {
    let tot = w.sum()
    let acc = if tot == 0 { 0.0 } else {
      (
        w
          .enumerate()
          .filter(((i, wi)) => (
            (preds.at(round))(_ab-pts.at(i)) == (_ab-pts.at(i).at(2) == 1)
          ))
          .map(((i, wi)) => wi)
          .sum()
          / tot
      )
    }
    let errs = range(10).filter(i => (
      (preds.at(round))(_ab-pts.at(i)) != (_ab-pts.at(i).at(2) == 1)
    ))
    for i in errs {
      w = w
        .enumerate()
        .map(((j, wj)) => if j == i { wj * acc / (1 - acc) } else { wj })
    }
    let col = _ab-pts.map(p => if p.at(2) == 1 { colors.purple } else {
      colors.green
    })
    let sizes = w.map(v => 1.2 + 0.9 * v)
    panes += (
      diagram2dbx(
        width: 11em,
        height: 9em,
        xaxis: (lim: (0, 10), ticks: auto),
        yaxis: (lim: (0, 10), ticks: auto),
        title: [#titles.at(round), weighted acc #str(calc.round(acc, digits: 2))],
        lq.line(
          lines.at(round).at(0),
          lines.at(round).at(1),
          stroke: colors.red + 1.2pt,
        ),
        lq.scatter(
          _ab-pts.map(p => p.at(0)),
          _ab-pts.map(p => p.at(1)),
          size: sizes,
          color: col,
        ),
        lq.scatter(
          errs.map(i => _ab-pts.at(i).at(0)),
          errs.map(i => _ab-pts.at(i).at(1)),
          size: errs.map(i => sizes.at(i)),
          stroke: colors.red + 1.4pt,
        ),
      ),
    )
  }
  grid(columns: (1fr, 1fr, 1fr), align: center, ..panes)
}

#exbox[
  - Low $tau$: high recall, low precision
  - Higher thresholds usually improve precision
  - No threshold maximizes both
  Choosing $tau$ is a business decision:
  the math shows the trade-off, the
  application sets the costs.
  #{
    let _tau = lq.linspace(0, 1, num: 200)
    let prec = _tau.map(t => {
      let tp = w10-spam.filter(x => x >= t).len()
      let fp = w10-ham.filter(x => x >= t).len()
      if tp + fp == 0 { 0.0 } else { tp / (tp + fp) }
    })
    let rec = _tau.map(t => w10-spam.filter(x => x >= t).len() / w10-spam.len())
    let f1 = prec.zip(rec).map(((p, r)) => 2 * p * r / (p + r))
    let d = diagram2d(
      width: 10cm,
      height: 5cm,
      xlabel: [threshold $tau$],
      ylabel: "score",
      lq.plot(
        _tau,
        prec,
        mark: none,
        stroke: colors.darkblue,
        label: "precision",
      ),
      lq.plot(_tau, rec, mark: none, stroke: colors.purple, label: "recall"),
      lq.plot(_tau, f1, mark: none, stroke: colors.black, label: "F1"),
      lq.line((0.5, 0), (0.5, 1), stroke: colors.red, label: $tau = 0.5$),
      lq.line((0.8, 0), (0.8, 1), stroke: colors.comment, label: $tau = 0.8$),
      legend: (position: (100%, 0%)),
    )
    align(center, d)
  }]

/ ROC: Receiver Operating Characteristic. A ROC curve plots TPR against FPR and
  shows how well a model separates two classes as you vary the decision
  threshold. A perfect classifier has a curve going straight up and then across:
  $TPR = 1 and FPR = 0$

#{
  let diag = diagram2dbx(
    legend: (position: (105%, 0%)),
    width: 6cm,
    height: 6cm,
    xaxis: (ticks: (0, .5, 1)),
    yaxis: (ticks: (0, .5, 1)),
    xlabel: "FPR",
    ylabel: "TPR",
    lq.fill-between(
      w10-fpr,
      w10-tpr,
      y2: w10-fpr.map(_ => 0),
      fill: colors.darkblue.transparentize(80%),
      stroke: none,
      label: $AUC ≈ #str(calc.round(_auc, digits: 2))$,
    ),
    lq.line((0, 0), (1, 1), stroke: (paint: colors.fg, dash: "dashed")),
    lq.scatter(
      (0.02,),
      (0.98,),
      size: 1em,
      color: colors.green,
      label: [perfect classifier],
    ),
    lq.place(0.45, 0.55, rotate(-45deg)[random guessing]),
    lq.place(0.3, 0.7, rotate(-45deg)[better\ $arrow.t$]),
    lq.place(0.7, 0.3, rotate(-45deg)[$arrow.b$\ worse]),
    lq.plot(w10-fpr, w10-tpr, mark: none, stroke: colors.darkblue + 1.2pt),
    lq.scatter(
      (_fpr5,),
      (_tpr5,),
      size: 1em,
      color: colors.red,
      label: $tau=0.5$,
    ),
    lq.line((_fpr5, 0), (_fpr5, _tpr5), stroke: colors.red + 1.5pt),
    lq.line((0, _tpr5), (_fpr5, _tpr5), stroke: colors.red + 1.5pt),
  )
  align(center, diag)
}

/ AUC: Area Under the (ROC) Curve. It measures ranking ability: "Does the model
  put positive cases above negative cases?" \
  $AUC = 1$: perfect separation \
  $AUC = 0.5$: no better than random guessing \
  $AUC < 0.5$: worse than random
  #{
    let mk = (posloc, possc, negloc, negsc, n: 200) => {
      let (r2, pos) = suiji.normal(
        suiji.gen-rng-f(2),
        loc: posloc,
        size: n,
        scale: possc,
      )
      let (r3, neg) = suiji.normal(r2, loc: negloc, size: n, scale: negsc)
      (
        ytrue: range(n).map(_ => 1.0) + range(n).map(_ => 0.0),
        proba: pos + neg,
        pos: pos,
        neg: neg,
      )
    }
    let ds = (
      mk(0.85, 0.09, 0.2, 0.09),
      mk(0.66, 0.18, 0.38, 0.18),
      mk(0.5, 0.3, 0.5, 0.3),
    )
    let labels = ("well separated", "overlapping", "no signal")
    let hist = (scores, nbins: 16) => {
      let counts = range(nbins).map(_ => 0)
      for s in scores {
        if s >= 0 and s <= 1 {
          let i = calc.min(calc.floor(s * nbins), nbins - 1)
          counts = counts
            .enumerate()
            .map(((k, c)) => if k == i { c + 1 } else { c })
        }
      }
      counts
    }
    let centers = range(16).map(i => (i + 0.5) / 16)
    let histpane = (d, title) => {
      let pc = hist(d.pos)
      let nc = hist(d.neg)
      diagram2dbx(
        width: 10em,
        height: 10em,
        title: title,
        xaxis: (ticks: (0, 0.5, 1)),
        yaxis: (ticks: auto),
        ylabel: [count],
        lq.bar(
          centers,
          pc,
          width: 1 / 32,
          offset: -1 / 64,
          fill: colors.green.transparentize(15%),
          stroke: none,
        ),
        lq.bar(
          centers,
          nc,
          width: 1 / 32,
          offset: 1 / 64,
          fill: colors.red.transparentize(15%),
          stroke: none,
        ),
      )
    }
    let rocpane = (d, title) => {
      let r = _roc-calc(d.ytrue, d.proba)
      let a = roc-auc(r)
      diagram2dbx(
        xaxis: (ticks: (0, 0.5, 1)),
        yaxis: (ticks: (0, 0.5, 1)),
        ylabel: [TPR],
        xlabel: [FPR],
        width: 10em,
        height: 10em,
        title: title,
        lq.line((0, 0), (1, 1), stroke: (paint: colors.fg, dash: "dashed")),
        lq.plot(r.fpr, r.tpr, mark: none, stroke: colors.darkblue + 1.5pt),

        lq.fill-between(
          r.fpr,
          r.tpr,
          y2: r.fpr.map(_ => 0),
          fill: colors.darkblue.transparentize(80%),
          stroke: none,
        ),
      )
    }
    let top = ds.enumerate().map(it => histpane(it.at(1), labels.at(it.at(0))))
    let bot = ds.map(d => {
      let a = roc-auc(_roc-calc(d.ytrue, d.proba))
      rocpane(d, [#("AUC = " + str(calc.round(a, digits: 2)))])
    })
    grid(columns: (1fr, 1fr, 1fr), align: center, ..top, ..bot)
  }

=== scikit-learn

```py
from sklearn.model_selection import KFold, cross_val_predict
from sklearn.metrics import confusion_matrix, classification_report, roc_auc_score

pipe = make_pipeline(StandardScaler(), LogisticRegression())
cv = KFold(n_splits=5, shuffle=True, random_state=0)
p_hat = cross_val_predict(pipe, X, y, cv=cv, method="predict_proba")[:, 1]
y_pred = (p_hat >= 0.5).astype(int)      # threshold tau
print(confusion_matrix(y, y_pred))       # classifier A: [[55  5] [10 30]]
print(classification_report(y, y_pred))
print(roc_auc_score(y, p_hat))           # 0.95, needs p_hat, not labels
```

#notbox[
  ```py X```: one row of word counts per e-mail, ```py y```: 1 = spam

  To choose a model, ```py cross_val_score``` takes the metric that fits the costs:
  ```py scoring="recall", "precision", "f1" or "roc_auc"```
]

== More than two classes

If we have more than two classes, we can use
/ One-vs-rest (OvR): for $M$ classes train $M$ binary classifiers, each class vs all others, then
  predict the class with the highest $hat(p)$

#exbox[
  E-mail folders, $M= 3$ classes, $50$ e-mails. One vs rest: one class against all others, here
  personal.

  #grid(
    columns: 2,
    table(
      columns: 5,
      comment[true / pred.], [work], [personal], [spam], comment[recall],
      emph[work], tg[22], [2], [1], [0.88],
      emph[personal], [4], tg[10], [1], td[0.67],
      emph[spam], [1], [1], tg[8], [0.80],
      comment[precision], [0.81], td[0.77], [0.80],
    ),
    [#table(
        columns: 3,
        [],
        [pred. rest],
        [pred. personal],
        emph[rest],
        table.cell(fill: colors-l.green)[TN = 32],
        table.cell(fill: colors-l.red)[FP = 2 + 1],
        emph[personal],
        table.cell(fill: colors-l.red)[FN = 4 + 1],
        table.cell(fill: colors-l.green)[TP = 10],
      )

      - recall = 10/(10 + 5) = 0.67
      - precision = 10/(10 + 3) = 0.77
    ],
  )
  - Repeat for work and spam: recall and precision per class
  - Accuracy needs no split: diagonal sum / n = 40 / 50 = 0.80
  - Macro average: plain mean over the classes, macro precision = (0.81 + 0.77 + 0.80)/3 = 0.79
]

= kNN

#let cx = i => calc.sin(i * 2 * calc.pi)
#let cy = i => calc.cos(i * 2 * calc.pi)
#let (rng, xsc) = deviate-x-pn(
  rng,
  lq.linspace(0, 3).map(cx).map(x => x * .75),
  m: 1 / 300,
)
#let (rng, ysc) = deviate-x-pn(
  rng,
  lq.linspace(0, 3).map(cy).map(x => x * .75),
  m: 1 / 300,
)
#let (rng, xsc2) = deviate-x-pn(
  rng,
  lq.linspace(0, 3, num: 100).map(cx).map(x => x * 1.75),
  m: 1 / 200,
)
#let (rng, ysc2) = deviate-x-pn(
  rng,
  lq.linspace(0, 3, num: 100).map(cy).map(x => x * 1.75),
  m: 1 / 200,
)

#{
  let (rng, xs1) = suiji.normal(rng, loc: 2, size: 50, scale: .5)
  let (rng, ys1) = suiji.normal(rng, loc: 2, size: 50, scale: .5)
  let (rng, xs2) = suiji.normal(rng, loc: 4, size: 50, scale: .5)
  let (rng, ys2) = suiji.normal(rng, loc: 4, size: 50, scale: .5)
  let (rng, xs3) = suiji.normal(rng, loc: 2, size: 50, scale: .5)
  let (rng, ys3) = suiji.normal(rng, loc: 2, size: 50, scale: .5)

  let diag = diagram2dbx.with(
    width: 13em,
    height: 10em,
    ylabel: "feature 1",
    xlabel: "feature 2",
  )

  grid(
    columns: (1fr, 1fr, 1fr),
    diag(
      title: "linearly separable",
      lq.scatter(xs1, ys1, stroke: 1.5pt),
      lq.scatter(xs2, ys2, stroke: 1.5pt),
    ),
    diag(
      title: "separable by a curve",
      lq.scatter(xsc, ysc, stroke: 1.5pt),
      lq.scatter(xsc2, ysc2, stroke: 1.5pt),
    ),
    diag(
      title: "overlapping",
      lq.scatter(xs1, ys1, stroke: 1.5pt),
      lq.scatter(xs3, ys3, stroke: 1.5pt),
    ),
  )
}

/ Linearly separable: one straight line (2D), plane (3D), or hyperplane places
  every point of the two classes on opposite sides, with no classification errors.

#todo[W10B S8 diagram
  #{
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
        let ybin = sl.map(l => if l == pos { 1 } else { 0 })
        let xe = lq.linspace(0.5, 7.2, num: 50)
        let ye = lq.linspace(0.0, 2.8, num: 50)
        let zf = (xi, yi) => if _knn-predict(w10-pts, ybin, (xi, yi), k) == 1 {
          1.0
        } else { 0.0 }
        [
          #diagram2dbx(
            width: 11em,
            height: 9em,
            xlabel: "petal length (cm)",
            ylabel: "petal width (cm)",
            title: [#species.at(pos) vs rest],
            lq.colormesh(
              xe,
              ye,
              zf,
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
        ]
      }),
    )
  }]

A third feature can make the classes in the second diagram linearly separable:
$ x_3 = x_1^2 + x_2^2 = "squared distance from the center" $
The horizontal plane separates almost all points.

#let zsc = xsc.zip(ysc).map(((x, y)) => x * x + y * y)
#let zsc2 = xsc2.zip(ysc2).map(((x, y)) => x * x + y * y)
#let tsf = c => (x, y, z) => c.transparentize(calc.max(0, 3 + x + y) * 7%)
#align(center, diagram3d(
  height: 20em,
  width: 25em,
  xaxis: (nticks: 5, label: $x_2$),
  yaxis: (nticks: 5, label: $x_1$),
  zaxis: (nticks: 5, label: $x_3$),
  rotations: (
    pt.mat-rotate-z(0),
    pt.mat-rotate-y(-.5),
    pt.mat-rotate-x(.25),
  ),
  pt.scatter(xsc, ysc, zsc, stroke-color-fn: tsf(colors.darkblue)),
  pt.plane(
    pt.plane-normal(
      (0, 0, 1),
      (calc.min(..zsc2) + calc.max(..zsc)) / 2,
    ),
    stroke: none,
    fill: colors.green.transparentize(50%),
  ),
  pt.scatter(xsc2, ysc2, zsc2, stroke-color-fn: tsf(colors.purple)),
))

Logistic regression separates two classes and often fails where there are more
classes, especially if one class lies between the others.

What we would like in this case are
- Flexible boundaries without explicitly adding polynomial features
- A simple prediction rule for two or more classes
- Lazy learner: store the labelled examples; no weight optimization
This is what the $k$NN Algorithm can provide.

== Distance metrics

/ Euclidean: Straight line. Use when straight-line closeness is meaningful for
  numeric features. $ norm(x - x')_2 = sqrt(sum_(j=1)^d (x_j - x'_j)^2) $
/ Manhattan: City blocks. Use when absolute changes add, as on a street grid.
  $ norm(x - x')_1 = sum_(j=1)^d norm(x_j - x'_j) $
/ Minkowski family: exponent $q$ $ norm(x - x')_q = & (sum_(j=1)^d norm(x_j - x'_j)^q)^(1/q) \
               q = & 1 : "Manhattan" \
               q = & 2 : "Euclidean" \ $

  #{
    let A = (1.0, 1.0)
    let B = (4.0, 3.0)
    let point = (p, label, col) => (
      lq.scatter((p.at(0),), (p.at(1),), size: .75em, color: col),
      lq.place(p.at(0) + 0.3, p.at(1) - 0.3, [$label$]),
    )
    let diag = diagram2dbx.with(
      width: 4cm,
      height: 4cm,
      xaxis: (lim: (0, 5), ticks: range(6), subticks: none),
      yaxis: (lim: (0, 5), ticks: range(6), subticks: none),
    )
    let euclid = diag(
      title: [Euclidean],
      lq.line(A, B, stroke: colors.darkblue + 1.2pt),
      lq.place(3, 1, text(
        colors.darkblue,
      )[$sqrt(13) approx 3.6$]),
      ..point(A, "A", colors.fg),
      ..point(B, "B", colors.fg),
    )
    let manhattan = diag(
      title: [Manhattan],
      lq.line(A, (B.at(0), A.at(1)), stroke: colors.purple + 1.5pt),
      lq.line((B.at(0), A.at(1)), B, stroke: colors.purple + 1.5pt),
      lq.place(2.5, 2, text(colors.purple)[$4 + 2 = 6$]),
      ..point(A, "A", colors.fg),
      ..point(B, "B", colors.fg),
    )
    let diamond = diagram2dbx(
      legend: (position: (105%, 0%)),
      width: 4cm,
      height: 4cm,
      title: [Minkowski],
      xaxis: (lim: (-1.5, 1.5), ticks: (-1, 0, 1), subticks: none),
      yaxis: (lim: (-1.5, 1.5), ticks: (-1, 0, 1), subticks: none),
      lq.scatter((0,), (0,), size: .75em, color: colors.fg),
      lq.line((0, 1), (1, 0), stroke: colors.purple + 1.5pt),
      lq.line((1, 0), (0, -1), stroke: colors.purple + 1.5pt),
      lq.line((0, -1), (-1, 0), stroke: colors.purple + 1.5pt),
      lq.line((-1, 0), (0, 1), stroke: colors.purple + 1.5pt, label: $q=1$),
      lq.place(0, 0.5, text(colors.purple)[1]),
      lq.ellipse(
        0,
        0,
        height: 2,
        width: 2,
        align: center,
        stroke: colors.darkblue + 1.5pt,
        label: $q=2$,
      ),
    )
    grid(
      columns: (1fr, 1fr, 1.5fr),
      align: center,
      euclid, manhattan, diamond,
    )
  }

== Algorithm

Training: store the $n$ labelled samples
$(x_i, y_i)$; no weight optimization

Prediction for a new $x$:
+ compute $"dist"(x, x_i)$ for every $i$
+ sort, keep the $k$ smallest distances
+ predict the class with the most votes among those $k$ labels

#exbox[
  #let _kpts = (
    (1.55, 1.9),
    (1.8, 1.55),
    (2.55, 1.85),
    (2.3, 2.6),
    (2.65, 2.45),
    (1.0, 1.0),
    (3.2, 3.0),
  )
  #let _klabs = (0, 0, 1, 1, 1, 0, 1)
  #let _kq = (2.0, 2.0)
  #let _kpx = _kpts.map(p => p.at(0))
  #let _kpy = _kpts.map(p => p.at(1))
  #let _kpc = _klabs.map(l => if l == 0 { colors.purple } else { colors.green })
  #let _nearest-idx = (X, q, k) => (
    range(X.len())
      .sorted(by: (i, j) => (
        distance-euclid(q, X.at(i)) < distance-euclid(q, X.at(j))
      ))
      .slice(0, k)
  )
  #grid(
    columns: (1fr, 1fr),
    {
      let idx3 = _nearest-idx(_kpts, _kq, 3)
      let idx5 = _nearest-idx(_kpts, _kq, 5)
      let r3 = distance-euclid(_kq, _kpts.at(idx3.at(2)))
      let r5 = distance-euclid(_kq, _kpts.at(idx5.at(4)))
      align(center, diagram2dbx(
        width: 6cm,
        height: 6cm,
        legend: (position: bottom),
        xaxis: (lim: (0.5, 3.5), ticks: range(4)),
        yaxis: (lim: (0.5, 3.5), ticks: range(4)),
        lq.ellipse(
          _kq.at(0),
          _kq.at(1),
          align: center,
          width: 2 * r3,
          height: 2 * r3,
          fill: colors.purple.transparentize(85%),
          stroke: colors.purple + 1pt,
        ),
        lq.ellipse(
          _kq.at(0),
          _kq.at(1),
          align: center,
          width: 2 * r5,
          height: 2 * r5,
          fill: colors.green.transparentize(85%),
          stroke: colors.green + 1pt,
        ),
        lq.scatter(_kpx, _kpy, size: 1em, color: _kpc),
        lq.scatter((_kq.at(0),), (_kq.at(1),), color: colors.red, size: 1em),
      ))
    },

    {
      let idx3 = _nearest-idx(_kpts, _kq, 3)
      let sx = idx3.map(i => _kpts.at(i).at(0))
      let sy = idx3.map(i => _kpts.at(i).at(1))
      let sc = idx3.map(i => _kpc.at(i))
      let extra = ()
      for i in range(_kpts.len()) {
        extra += (
          lq.line(_kq, _kpts.at(i), stroke: colors.black + 0.5pt, label: none),
        )
      }
      let lab = ()
      for i in range(_kpts.len()) {
        let p = _kpts.at(i)
        let d = distance-euclid(_kq, p)
        lab += (
          lq.place(
            (_kq.at(0) + p.at(0)) - 1.85,
            (_kq.at(1) + p.at(1)) - 1.85,
            text(size: 0.75em)[#(str(calc.round(d, digits: 1)))],
          ),
        )
      }
      align(center, diagram2dbx(
        width: 6cm,
        height: 6cm,
        xaxis: (lim: (0.5, 3.5), ticks: range(4)),
        yaxis: (lim: (0.5, 3.5), ticks: range(4)),
        ..extra,
        ..lab,
        lq.scatter(_kpx, _kpy, size: 1em, color: _kpc),
        lq.scatter(
          sx,
          sy,
          size: 2em,
          color: white.transparentize(100%),
          stroke: colors.fg + 1pt,
        ),
        lq.scatter((_kq.at(0),), (_kq.at(1),), size: 1em, color: colors.red),
      ))
    },
    [
      $k = 5$ nearest $=>$ #tg[green] (#tg[3] vs #tp[2]) \
      $k = 3$ nearest $=>$ #tp[purple] (#tp[2] vs #tg[1])
    ],

    [$k = 3$ votes: #tp[purple 2], #tg[green 1] $=>$ point is #tp[purple]],
  )
]

=== Scaling

#todo[W10B S23 diagram]
#{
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
    let xe = lq.linspace(calc.min(..xs) - 0.2, calc.max(..xs) + 0.2, num: 50)
    let ye = lq.linspace(calc.min(..ys) - 0.2, calc.max(..ys) + 0.2, num: 50)
    let zf = (xi, yi) => _knn-predict(xs.zip(ys), labs, (xi, yi), 5)
    diagram2dbx(
      width: 11em,
      height: 9em,
      xlabel: xl,
      ylabel: yl,
      title: [#if raw { [no scaler] } else { [StandardScaler] }],
      lq.colormesh(
        xe,
        ye,
        zf,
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

#todo[W10B S31..33
  #{
    let kk = (1, 5, 15, 51, 99, 150)
    let prec = (0.94, 0.966, 0.971, 0.87, 0.45, 0.33)
    let rec = (0.93, 0.960, 0.967, 0.87, 0.62, 0.33)
    let f1 = (0.93, 0.960, 0.966, 0.87, 0.51, 0.33)
    let left = diagram2d(
      width: 14em,
      height: 10em,
      xlabel: "k",
      ylabel: "score",
      lq.plot(
        kk,
        prec,
        mark: none,
        stroke: colors.purple + 1pt,
        label: "precision",
      ),
      lq.plot(kk, rec, mark: none, stroke: colors.green + 1pt, label: "recall"),
      lq.plot(kk, f1, mark: none, stroke: colors.orange + 1pt, label: "F1"),
      legend: (position: right),
    )
    let kr = (1, 3, 5, 7, 9, 15, 25, 51, 75, 99, 150)
    let acc = (0.82, 0.84, 0.85, 0.84, 0.83, 0.80, 0.76, 0.66, 0.60, 0.55, 0.50)
    let right = diagram2d(
      width: 14em,
      height: 10em,
      xlabel: "k",
      ylabel: "accuracy",
      lq.plot(kr, acc, mark: none, stroke: colors.darkblue + 1pt),
      lq.scatter((5,), (0.85,), size: 5pt, color: colors.red),
      lq.place(8, 0.87, text(size: 0.75em, colors.red)[best $k=5$]),
    )
    grid(
      columns: (1fr, 1fr),
      align: center,
      left, right,
    )
  }
]

=== How k shapes the decision regions

#todo[W10B S25..30 diagrams
  #{
    let x0 = calc.min(..w10-ix) - 0.3
    let x1 = calc.max(..w10-ix) + 0.3
    let y0 = calc.min(..w10-iy) - 0.3
    let y1 = calc.max(..w10-iy) + 0.3
    grid(columns: (1fr, 1fr, 1fr, 1fr), ..(1, 5, 15, 99).map(k => {
        let xe = lq.linspace(x0, x1, num: 50)
        let ye = lq.linspace(y0, y1, num: 50)
        let zf = (xi, yi) => _knn-predict(w10-pts, _irlabs, (xi, yi), k)
        diagram2dbx(
          width: 10em,
          height: 10em,
          title: [$k = #k$],
          lq.colormesh(
            xe,
            ye,
            zf,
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
]

== Comparisons

- Strengths: lazy learner with no weight optimization; flexible boundaries; supports multiple classes.
- Hyperparameters: $k$, distance metric and neighbor weighting (equal votes or more weight for closer neighbors).
- Practical limits: stores training examples; needs scaling; exact neighbor search can be expensive on large datasets.
- Many features: irrelevant dimensions can make distances less informative (curse of dimensionality).

=== Parametric vs non-parametric

/ Parametric: a fixed number of parameters summarizes the data.
/ Non-parametric: the data itself is the model.

#table(
  columns: 3,
  [], [Logistic regression], [KNN],
  emph[What is stored],
  [weights $w_0, ..., w_d$ (one set per class)],
  [all $n$ training samples],

  emph[Size of the model], [fixed, independent of $n$], [grows with $n$],
  emph[Training], [gradient descent on log loss], [none (store the data)],
  emph[Prediction],
  [one score $z$ per class: $d$ multiplications each],
  [$n$ distances, each over $d$ features],

  emph[Boundary], [straight (unless we add features)], [any shape],
  emph[Output],
  [probability $hat(p)$],
  [vote share ($k = 5$: only $0, 0.2, ..., 1$)],
)

== scikit-learn

```py
from sklearn.neighbors import KNeighborsClassifier

pipe = make_pipeline(StandardScaler(), KNeighborsClassifier())
# make_pipeline names each step after its class, in lowercase
grid = {"kneighborsclassifier__n_neighbors": range(1, 60, 2),
        "kneighborsclassifier__metric": ["euclidean", "manhattan"]}
cv = StratifiedKFold(n_splits=5, shuffle=True, random_state=0)
search = GridSearchCV(pipe, grid, cv=cv).fit(X_train, y_train)
search.best_params_              # k = 5, euclidean (CV 0.85)
print(classification_report(y_test, search.predict(X_test)))
```

= Clustering

/ Clustering: Group observations according to similarity in their features.

Class labels can be expensive or may not exist. Clustering helps us explore structure
without requiring labels.

#exbox(title: "Uses for clustering")[
  - Customer segmentation: group shoppers by purchase behavior, tailor offer to each group
  - News and documents: group articles about the same story or topic
  - Images: reduce a photo to K colors by clustering its pixel colors
  - Science: group stars by brightness and color, genes by expression profile
  - Anomaly hints: spotting unusual observations
]

== Supervised vs unsupervised learning

#table(
  columns: (auto, 1fr, 1fr),
  [], [supervised], [unsupervised],
  emph[data], [features $X$ and targets $y$], [features $X$ only],
  emph[goal], [predict $hat(y)$ for new $x$], [find structure in $X$],
  emph[evaluate],
  [compare $hat(y)_i$ with $y_i$ (MSE, accuracy)],
  [no $y_i$ to compare with],

  emph[examples],
  [linear and logistic regression, Naive Bayes, KNN],
  [clustering with k-means],
)

// ==== W11 clustering diagrams: data helpers ====
#let _iris = mltyp.make-iris().at(1)
#let _irisx = _iris.data.map(p => p.at(2))
#let _irisy = _iris.data.map(p => p.at(3))
#let _irpts = _irisx.zip(_irisy)
#let _squares = (
  (0, 0),
  (0, 1),
  (1, 0),
  (1, 1),
  (5, 0),
  (5, 1),
  (6, 0),
  (6, 1),
  (2.5, 4),
  (2.5, 5),
  (3.5, 4),
  (3.5, 5),
)
#let _pts2 = ((1, 3), (1, 2), (1, 1), (2, 2), (2, 1), (3, 1))

== k-means clustering

Same assumption as KNN: similar points are close in feature space.

Goal: split the points into $K$ groups (_clusters_); each point belongs to one
cluster. Each cluster has a center $mu_k$: the mean of its points

#{
  let labs = _iris.target
  let col = labs.map(l => color-cycle.at(l))
  let diag = diagram2dbx.with(
    width: 13em,
    height: 8.5em,
    xlabel: "petal length (cm)",
    ylabel: "petal width (cm)",
  )
  grid(
    columns: (1fr, 1fr),
    align: center,
    diag(
      title: "with labels",
      lq.scatter(_irisx, _irisy, stroke: 1pt, color: col),
    ),
    diag(
      title: "without labels",
      lq.scatter(_irisx, _irisy, stroke: 1pt, color: colors.comment),
    ),
  )
}

#align(center, [
  Without labels two prominent clouds are visible, although the dataset contains three species.
])

=== Algorithm

#let WCSS = math.op("WCSS")

Input: data $x_1, ..., x_n$, number of clusters $K$
+ Initialize: choose $K$ centers $mu_1, ..., mu_K$ (e.g. $K$ random data points)
+ Assign: put each point into the cluster of its nearest center
  $ x_i in C_k quad "with" quad k = argmin_l norm(x_i - mu_i)^2 $
+ Update: move each center to the mean of its points
  $ mu_k = 1/abs(C_k) sum_(x_i in C_k) x_i $
+ Repeat steps 2-3 until the assignments no longer change

#exbox[
  #{
    let pts = _pts2
    let labs = (0, 0, 0, 0, 1, 1)
    let px = pts.map(p => p.at(0))
    let py = pts.map(p => p.at(1))
    let col = labs.map(l => color-cycle.at(l))
    let mu1_ = (1, 2)
    let mu2_ = (3, 1)
    let mu1 = (1.25, 2)
    let mu2 = (2.5, 1)
    let link = (mu1, mu2) => p => lq.line(
      stroke: (paint: colors.fg, dash: "dashed", thickness: 0.7pt),
      p,
      if p == (1, 3) or p == (1, 2) or p == (1, 1) or p == (2, 2) {
        mu1
      } else { mu2 },
    )
    let diag = (mu1, mu2) => {
      let link = link(mu1, mu2)
      diagram2dbx(
        width: 15em,
        height: 15em,
        xaxis: (lim: (0, 4), ticks: range(5), subticks: none, label: $x_1$),
        yaxis: (lim: (0, 4), ticks: range(5), subticks: none, label: $x_2$),
        lq.scatter(px, py, size: 1.5em, color: col),
        ..pts.map(link),
        lq.scatter(
          (mu1.at(0), mu2.at(0)),
          (mu1.at(1), mu2.at(1)),
          size: 1em,
          color: colors.red,
        ),
        lq.place(mu1.at(0) + .2, mu1.at(1) - .2, $mu_1$, align: bottom),
        lq.place(mu2.at(0) + .2, mu2.at(1) - .2, $mu_2$, align: bottom),
      )
    }
    grid(
      columns: (1fr, 1fr),
      align: center,
      table(
        columns: 4,
        [point], $norm(x_i - mu_1)^2$, $norm(x_i - mu_2)^2$, [cluster],
        $(1, 3)$, $1$, $8$, td[$C_1$],
        $(1, 2)$, $0$, $5$, td[$C_1$],
        $(1, 1)$, $1$, $4$, td[$C_1$],
        $(2, 2)$, $1$, $2$, td[$C_1$],
        $(2, 1)$, $2$, $1$, tp[$C_2$],
        $(3, 1)$, $5$, $0$, tp[$C_2$],
      ),
      table(
        columns: 4,
        [point], $norm(x_i - mu_1)^2$, $norm(x_i - mu_2)^2$, [cluster],
        $(1, 3)$, $1.06$, $6.25$, td[$C_1$],
        $(1, 2)$, $0.06$, $3.25$, td[$C_1$],
        $(1, 1)$, $1.06$, $2.25$, td[$C_1$],
        $(2, 2)$, $0.56$, $1.25$, td[$C_1$],
        $(2, 1)$, $1.56$, $0.25$, tp[$C_2$],
        $(3, 1)$, $4.06$, $0.25$, tp[$C_2$],
      ),

      diag(mu1_, mu2_), diag(mu1, mu2),
    )
  }

  Starting from $mu_1 = (1, 2)$ and $mu_2 = (3, 1)$, assignment and updating converge
  after two iterations to $mu_1 = ((1+1+1+2)/4, (3+2+1+2)/4) = (1.25, 2)$ and
  $mu_2 = ((2+3)/2, (1+1)/2) = (2.5, 1)$.
  $
    WCSS(td(C_1)) = & 1.03^2 + 0.25^2 + 1.03^2 + 0.75^2 && = 2.75 \
    WCSS(tp(C_2)) = & 0.5^2 + 0.5^2                     && = 0.50 \
     "Total" WCSS = & 2.75 + 0.50                       && = 3.25
  $
]

=== Within-Cluster Sum of Squares (WCSS)

Square the distance of every point to its own center, then add up. This is what k-mean minimizes.
$
  WCSS = sum_(k=1)^K sum_(x_i in C_k) norm(x_i - mu_k)^2
$
WCSS is the loss of k-means. Assignment and updating never increase WCSS. We stop
when the assignments no longer change.

=== Starting points

#{
  let pts = _pts2
  let px = pts.map(p => p.at(0))
  let py = pts.map(p => p.at(1))
  let mk = (labs, cxs, cys, wcss) => {
    let col = labs.map(l => color-cycle.at(l))
    diagram2dbx(
      width: 15em,
      height: 15em,
      title: $WCSS = #wcss$,
      xaxis: (lim: (0, 4), ticks: range(5), subticks: none),
      yaxis: (lim: (0, 4), ticks: range(5), subticks: none),
      lq.scatter(px, py, size: 1.5em, color: col),
      lq.scatter(cxs, cys, size: 1em, color: colors.red),
      lq.place(cxs.at(0) + .2, cys.at(0) - .2, $mu_1$, align: bottom),
      lq.place(cxs.at(1) + .2, cys.at(1) - .2, $mu_2$, align: bottom),
    )
  }
  grid(
    columns: (1fr, 1fr),
    align: center,
    mk((0, 0, 0, 0, 1, 1), (1.25, 2.5), (2, 1), 3.25),
    mk((0, 0, 1, 0, 1, 1), (4 / 3, 2), (7 / 3, 1), 3.33),
  )
}

Two different starting points may lead to different results.
k-means can reach a stable solution (a local optimum) even when another grouping has
a lower WCSS. We can do multiple runs and keep the one with the lower WCSS.
Even better would be an algorithm to choose more optimal starting points. This
is what k-means++ does.

=== k-means++

Choose $K$ initial centers for one run. Start with a random point, then sample each new
center with probability proportional to its squared distance to the nearest existing center.

/ n_init: number of complete runs from different initial centers. Each run repeats
  assignment and updating; keep the result with the lowest WCSS.

#{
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

=== Scaling

#{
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

=== scikit-learn

```py
from sklearn.datasets import load_iris
from sklearn.preprocessing import StandardScaler
from sklearn.cluster import KMeans

X = load_iris().data[:, [2, 3]]            # petal length, petal width (cm)
scaler = StandardScaler()
X_std = scaler.fit_transform(X)
km = KMeans(n_clusters=3, init="k-means++", n_init=10, random_state=0)
km.fit(X_std)                              # no y
```
#notbox[
  - ```py km.labels_```: cluster index per flower (sizes 52 / 50 / 48)
  - ```py km.cluster_centers_```: centers in standardized units; \
    ```py scaler.inverse_transform(...)``` in cm: (4.30, 1.32), (1.46, 0.25), (5.57, 2.06)
  - ```py km.inertia_```: WCSS = 18.03 (standardized units)
  - ```py km.predict(scaler.transform([[4.5, 1.5]]))```: nearest center for a new flower
]

== Choosing K

K in k-means is not k in KNN
/ k in KNN: how many labeled neighbors vote on one prediction
/ K in k-means: how many groups we split the data into

#{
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

=== Elbow

The elbow: the $K$ after which an extra cluster
buys little.

#exbox[
  #{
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
    grid(
      columns: (1fr, 2fr),
      align: center,
      left, right,
    )
  }
  - K = 3 is a sensible choice: WCSS falls sharply up to this point. WCSS drops from 99 to 6.
  - Increasing K from 3 to 4 or 5 reduces WCSS by only 1 per added cluster.
  - The smallest WCSS would pick K = 12 (WCSS 0).
]

#todo[
  What if there is no clear elbow?
]

=== Silhouette

Answers the question: "how well does a point fit its cluster?".

For one point $i$ (plain distances, not squared):
- $a(i)$: mean distance to the other points of its own cluster
- $b(i)$: mean distance to the points of the nearest other cluster
$
            s(i) = & (b(i) - a(i))/(max(a(i), b(i))) \
      s(i) -> 1 => & "well inside its cluster" \
  s(i) approx 0 => & "on the border" \
       s(i) < 0 => & "closer to the other cluster"
$
/ Silhouette score: mean of $s(i)$ over all points (higher is better) $ 1/n sum_(i=1)^n s(i) $

#exbox[

  #grid(
    columns: 2,
    [Distances from $i$ to the points of the nearest other cluster for point $i =
      (3,1)$: \
      $
        b(i) = & (2.83+ 2.24+ 2.00+ 1.41)/4 approx 2.12 \
        a(i) = & 1 \
        s(i) = & (b(i) - a(i))/max(a(i), b(i)) = (2.12 - 1)/2.12 approx 0.53 \
      $],
    {
      let i = (3, 1)
      let c1 = ((3, 1), (3, 2))
      let c2 = ((1, 3), (1, 2), (1, 1), (2, 2))
      let px = c1.map(p => p.at(0))
      let py = c1.map(p => p.at(1))
      let qx = c2.map(p => p.at(0))
      let qy = c2.map(p => p.at(1))
      align(center, diagram2dbx(
        width: 15em,
        height: 15em,
        xaxis: (lim: (0, 4), ticks: range(5), subticks: none, label: $x_1$),
        yaxis: (lim: (0, 4), ticks: range(5), subticks: none, label: $x_2$),
        lq.scatter(px, py, size: 1em, color: colors.darkblue),
        lq.scatter(qx, qy, size: 1em, color: colors.purple),
        ..c2
          .map(p => (
            lq.line(
              stroke: (paint: colors.purple, dash: "dashed", thickness: 0.7pt),
              i,
              p,
            ),
            lq.place(
              ..p.map(n => n + .2),
              $tp(#calc.round(distance-euclid(i, p), digits: 2))$,
            ),
          ))
          .join(),
        lq.line(
          stroke: (paint: colors.darkblue, dash: "dashed", thickness: 0.7pt),
          ..c1,
        ),
        lq.place(3.2, .8, $i$),
        lq.place(3.5, 1.5, $td(a(i) = 1)$, align: bottom),
      ))
    },
  )
]

=== Elbow vs silhouette

#{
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

/ The two criteria pick different $K$: the WCSS curve has its elbow at $K = 3$,
  while the silhouette score peaks at $K = 4$. Both are heuristics. Find a
  compromise between different targets, decide with the purpose. E.g. a botanist
  knows that there are 3 species.

=== Limits of k-means

// limits of k-means
#{
  // two interlocking moons, K = 2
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
  // three clouds with very unequal sizes, K = 3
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
  let ud = (0, 1, 2).map(l => um.labels.filter(x => x == l).len())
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

  [The moons become one cluster each: k-means cuts each crescent in half.
    The small clouds get absorbed: k-means returns roughly $#ud.at(0)$/$#ud.at(1)$/$#ud.at(2)$
    points per cluster instead of $500$/$30$/$30$. k-means assumes round clusters of similar size.]
}

=== scikit-learn

```py
from sklearn.cluster import KMeans
from sklearn.metrics import silhouette_score
from sklearn.preprocessing import StandardScaler

X = StandardScaler().fit_transform(iris[["petal length (cm)", "petal width (cm)"]])
for K in range(2, 11):
    km = KMeans(n_clusters=K, n_init=10, random_state=0).fit(X)
    print(K, km.inertia_, silhouette_score(X, km.labels_))
```

#notbox[
  - ```py inertia_``` = WCSS of the fitted model; silhouette_score needs the data and the cluster labels.
  - Then refit once with the chosen K and inspect ```py cluster_centers_``` and the cluster sizes.
]

= Decision trees

Idea: classify data by asking yes/no questions.

== Anatomy

/ root node: the top node, where prediction begins
/ internal node: asks a yes/no question about one feature, such as "Is petal
  width $<=$ 0.8 cm?" Yes $->$ left; no $->$ right
/ leaf: predicts the majority class among the training samples reaching that leaf
/ tree depth: the largest number of questions on a path from the root to a leaf; here, two
/ samples: number of training observations reaching the node.
/ value: class counts, ordered as setosa, versicolor, virginica.

#exbox[
  A new iris flower has a sepal length of 6.0 cm and a petal width of 1.5 cm.
  + Petal width ≤ 0.8 cm? No → go right.
  + Petal width ≤ 1.75 cm? Yes → go left.
  We reach leaf (0, 49, 5): 54 training flowers.
  Prediction: versicolor, the majority class.
  Estimate class probabilities from the leaf
  proportions: $ (0, 49/54, 5/54) approx (0, 0.91, 0.09) $
  Setosa: 0%; versicolor: 91%; virginica: 9%.
  In scikit-learn, ```py predict_proba``` returns this probability
  vector.
  #align(center, diagram(
    spacing: (1em, 2em),
    node((1, 0), [```
    petal_width <= 0.8
    samples     =  150
    value       =  [50, 50, 50]
    ```]),
    edge("-|>", label: "yes"),
    edge((1.7, 1), "-|>", label: "no"),
    node((0.3, 1), fill: colors-l.green, [```
    samples = 50
    value   = [50, 0, 0]
    class   = setosa
    ```]),
    node((1.7, 1), [```
    petal_width <= 1.75
    samples     =  100
    value       =  [0, 50, 50]
    ```]),
    edge("-|>", label: "yes"),
    edge((2.4, 2), "-|>", label: "no"),
    node((1, 2), fill: colors-l.purple, [```
    samples = 54
    value   = [0, 49, 5]
    class   = versicolor
    ```]),
    node((2.4, 2), fill: colors-l.darkblue, [```
    samples = 46
    value   = [0, 1, 45]
    class   = virginica
    ```]),
  ))
]

== Functionality

- Each axis is a feature; each point is a flower.
- Each question cuts one region parallel to an axis. Each leaf gives the same predicted class and probability vector throughout its region.
- With two features, leaf regions are rectangles. With more features, they are higher-dimensional regions.

#todo[W12A S9 diagram]
#{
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

=== Impurity

/ Pure child: $G = 0$, a group containing only one class (e.g. $(50, 0, 0)$).
/ Mixed child: $G > 0$, a group containing only multiple classess (e.g. $(0, 49, 5)$)

Impurity is a numerical measure of how mixed a node is. A fair comparison must consider both children and their sizes.

#exbox(todo[W12A S12 diagrams
  #{
    let dots = ()
    for i in range(5) {
      for j in range(2) { dots.push((i, -j)) }
    }
    let pane = (gidx, label, g) => {
      diagram2dbx(
        width: 9em,
        height: 6.5em,
        xaxis: (lim: (-0.6, 4.6), ticks: none),
        yaxis: (lim: (-1.6, 0.6), ticks: none),
        title: label,
        lq.scatter(
          dots.map(p => p.at(0)),
          dots.map(p => p.at(1)),
          size: 4.5pt,
          color: range(10).map(i => if gidx.contains(i) { colors.green } else {
            colors.purple
          }),
        ),
        lq.place(2.0, 0.25, text(size: 0.7em)[$G = #g$]),
      )
    }
    grid(
      columns: (1fr, 1fr, 1fr),
      align: center,
      pane((), [Pure, $100%$ A, $0%$ B], "0"),
      pane((7, 9), [Some mixing, $80%$ A, $20%$ B], "0.32"),
      pane((0, 2, 4, 6, 8), [Most mixed, $50%$ A, $50%$ B], "0.50"),
    )
    align(center, text(
      size: 0.8em,
    )[#text(colors.purple)[●] Class A, #text(colors.green)[●] Class B])
  }])

_Gini_ impurity is the probability that the two class labels differ. Lower Gini
means a purer node. With $n$ class shares $q_1, q_2, ..., q_n$ the probability of
matching labels is $sum_(i=1)^n q_i^2$. $ G = 1 - sum_(i=1)^n q_i^2 $
E.g. for 80% / 20%: $G= 1 −(0.8^2 + 0.2^2) = 0.32$.
Maximum Gini: 0.5 for two classes; approximately 0.667 for three classes, etc.

=== Scoring the splits

We can compare candidate splits by calculating Gini impurity and using Gini reduction.

/ Split score: average child Gini, weighted by child sizes. $ G_"split" = n_L/n G_L + n_R/n G_R $
/ Gini reduction: parent Gini minus split score.

#todo[W12A S15]
#exbox(todo[W12A S17])
The lowest weighted split score wins.

=== Thresholds

Each question tests one feature; its threshold divides the node into two children.
For each feature, sort the distinct values in the current node.

#exbox[
  #grid(
    columns: 10,
    [Feature $x_1$:], $[0.2,$, $$, $0.4,$, $$, $0.6,$, $$, $1.0,$, $$, $1.2]$,
    [Threshold
      (midpoints):],
    $[$,
    $0.3,$,
    $$,
    $0.5,$,
    $$,
    $0.8,$,
    $$,
    $1.1,$,
    align(right, $]$),
  )

  For example: $(0.6+1.0)/2 = 0.8$. This is a candidate, not necessarily the best threshold.
]

- Moving the threshold within the same gap does not change how the training data
  is divided
- A valid split never leaves a child empty
- For every feature, score the valid candidate splits using weighted child Gini. Choose the split with the lowest score
Class labels are needed to score the splits; measurements alone cannot identify the best threshold.

#todo[W12A S19..21]

=== From counts to probabilities

Use the leaves of the tree. Divide each class count by the total number of training
data in that leaf. The predicted class has the largest count. The probability vector gives all class proportions.

#exbox(table(
  columns: (2fr, 2fr, 1fr, 3fr),
  [predicted class], [training counts], [total], [class probabilities],
  [Setosa], $(50, 0, 0)$, $50$, $ (50/50, 0/50, 0/50) = (1, 0, 0) $,
  [Versicolor],
  $(0, 49, 5)$,
  $54$,
  $ ( 0/54, 49/54, 5/54) approx (0, 0.907, 0.093) $,

  [Virginica],
  $(0, 1, 45)$,
  $46$,
  $ ( 0/46, 1/46, 45/46) approx (0, 0.022, 0.978) $,
))

=== Depth limit

#todo[W12A S23]

#todo[W12A S25]
#todo[W12A S25 diagrams]
#{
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
    w12-class-pane(
      mltyp.k-neighbors-classifier(n-neighbors: 15),
      _i2x,
      _i2y,
      [$k$NN, $k = 15$],
      "petal length",
      "petal width",
      (0.5, 7.2),
      (0.0, 2.8),
    ),
  )
}

#todo[W12A S26..28]
#todo[W12A S27 diagram]
#{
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
  let xs = lq.linspace(30, 104, num: 200)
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

=== Standardization

- No feature standardization is required. Standardization preserves the order of feature values, so the same candidate groups can be formed.
- Split scores depend on the observations in those groups, rather than distances between feature values.
- Scaling matters for KNN's distances and Ridge/Lasso's coefficient penalties.
E.g. Petal width ≤ 0.8 cm and petal width ≤ 8 mm separate exactly the same flowers.

=== Overfitting

#todo[W12A S31]
#todo[W12A S31 diagrams]
#{
  let depths = (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 12, 14, 16, 18, 20)
  let cv = (
    33.3,
    4.7,
    4.7,
    5.0,
    5.4,
    5.8,
    6.2,
    6.6,
    6.9,
    7.2,
    7.5,
    7.7,
    7.8,
    7.9,
    8.0,
  )
  let tr = (
    3.0,
    2.4,
    2.2,
    2.2,
    2.2,
    2.2,
    2.2,
    2.2,
    2.2,
    2.2,
    2.2,
    2.2,
    2.2,
    2.2,
    2.2,
  )
  let d2 = range(1, 21)
  let val = (
    3.5,
    3.1,
    2.9,
    2.8,
    2.7,
    2.65,
    2.6,
    2.58,
    2.56,
    2.56,
    2.57,
    2.62,
    2.7,
    2.85,
    3.0,
    3.1,
    3.2,
    3.25,
    3.28,
    3.3,
  )
  let tr2 = d2.map(x => 0.05 + (x * 0.08))
  grid(
    columns: (1fr, 1fr),
    align: center,
    diagram2d(
      width: 13em,
      height: 10em,
      xlabel: "depth",
      ylabel: "CV error (%)",
      lq.plot(
        depths,
        cv,
        mark: none,
        stroke: colors.darkblue + 1.2pt,
        label: "CV",
      ),
      lq.plot(
        depths,
        tr,
        mark: none,
        stroke: colors.red + 1.2pt,
        label: "train",
      ),
      legend: (position: right),
    ),
    diagram2d(
      width: 13em,
      height: 10em,
      xlabel: "depth",
      ylabel: "MSE",
      lq.plot(
        d2,
        val,
        mark: none,
        stroke: colors.purple + 1.2pt,
        label: "validation",
      ),
      lq.plot(d2, tr2, mark: none, stroke: colors.red + 1.2pt, label: "train"),
      lq.scatter((11,), (2.56,), size: 5pt, color: colors.green),
      legend: (position: right),
    ),
  )
}

#todo[W12A S32]
#todo[W12A S32 diagrams]
#{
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
    let xe = lq.linspace(0.5, 7.2, num: 50)
    let ye = lq.linspace(0.0, 2.8, num: 50)
    let zf = (xi, yi) => (fitted.predict)(((xi, yi),)).at(0)
    diagram2dbx(
      width: 10.5em,
      height: 8.5em,
      title: [$n$ = #seen / 150 drawn],
      lq.colormesh(
        xe,
        ye,
        zf,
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

=== Pruning

Overfitting can be combatted using pruning. There are two ways we can prune our tree:

/ Stop early (pre-pruning): Allow a split only if it satisfies the chosen depth or leaf-size limits.
/ Prune afterwards (post-pruning): First grow a larger tree, then remove selected branches.
  Remove a question and its descendant branches, replacing them with one leaf.

#exbox(todo[W12A S33])

Control complexity while the tree grows or by pruning it afterwards. Use cross-validation to choose the
settings.

Listed below are some pre-pruning controls: set before fitting and checked during growth.
Tune them with cross-validation; use the test set for the final evaluation.
#table(
  columns: (auto, 1fr, auto),
  [hyperparameter], [growth restriction], [larger value],
  ```py max_depth```, [maximum questions on a path], [allows deeper trees],
  ```py min_samples_split```,
  [minimum samples in a parent],
  [fewer nodes can split],

  ```py min_samples_leaf```,
  [minimum samples in each child],
  [requires larger leaves],

  ```py max_leaf_nodes```, [maximum number of leaves], [allows more leaves],
  ```py min_impurity_decrease```,
  [minimum weighted impurity reduction],
  [requires stronger gains],
)

#todo[W12A S35..40]
#todo[W12A S39 diagram]
#{
  let a = (0.0, 0.001, 0.003, 0.01, 0.03, 0.1, 0.3)
  let train = (2.2, 2.3, 2.5, 2.9, 3.3, 3.6, 3.8)
  let cve = (8.0, 6.2, 5.1, 4.7, 5.0, 5.8, 6.6)
  let ax = a.map(v => if v == 0.0 { 0.0 } else { calc.ln(v) / calc.ln(10) })
  diagram2d(
    width: 15em,
    height: 10em,
    xlabel: "$alpha$ (log scale)",
    ylabel: "error (%)",
    lq.plot(
      ax,
      train,
      mark: none,
      stroke: colors.red + 1.2pt,
      label: "training",
    ),
    lq.plot(ax, cve, mark: none, stroke: colors.darkblue + 1.2pt, label: "CV"),
    lq.scatter((ax.at(3),), (4.7,), size: 5pt, color: colors.green),
    legend: (position: right),
  )
}

== scikit-learn

=== Decision trees

```py
from sklearn.datasets import load_iris
from sklearn.model_selection import train_test_split, GridSearchCV
from sklearn.tree import DecisionTreeClassifier

iris = load_iris(as_frame=True)
X = iris.data[["sepal length (cm)", "petal width (cm)"]]
X_train, X_test, y_train, y_test = train_test_split(
    X, iris.target, test_size=0.2, stratify=iris.target, random_state=0)
grid = {"max_depth": [1, 2, 3, 4, 6, None], "min_samples_leaf": [1, 5, 10]}
search = GridSearchCV(DecisionTreeClassifier(random_state=0), grid, cv=5)
search.fit(X_train, y_train)
print(search.best_params_, search.best_score_,
      search.score(X_test, y_test))
```
#todo(notbox[
  - tunes the pre-pruning settings. Best: max_depth=2, min_samples_leaf=1; deeper trees tie, and the simplest is returned
  - other impurity measure: DecisionTreeClassifier(criterion="entropy")
  - for new observations X_new: search.predict(X_new) returns classes; search.predict_proba(X_new)
  returns estimated class probabilities (the class proportions in the leaf)
  - ```py from sklearn.tree import plot_tree; plot_tree(search.best_estimator_, filled=True)``` shows this
    fit: same thresholds as earlier, but the counts come from the 120 training flowers
  - numeric target (regression): DecisionTreeRegressor, same hyperparameters,
    scoring="neg_mean_squared_error" (negated, so larger is better)
])

=== Choosing $alpha$

```py
from sklearn.model_selection import StratifiedKFold

base = DecisionTreeClassifier(random_state=0)
alphas = base.cost_complexity_pruning_path(X_train, y_train).ccp_alphas
cv = StratifiedKFold(5, shuffle=True, random_state=0)
search = GridSearchCV(base, {"ccp_alpha": alphas}, cv=cv,
                      scoring="accuracy")
search.fit(X_train, y_train)
print(search.best_params_, search.best_score_)
print(search.score(X_test, y_test))
```
#todo[W12A S42]

= Ensembles

Idea: a majority vote is more accurate than one classifier.

#todo[W12B S5,6,7]

== Creating model diversity

We want useful models that make different errors.

#table(
  columns: (1fr, auto),
  [source of diversity], [method],
  [Different algorithms or model settings], [Models combined by voting],
  [Different bootstrap samples], [Bagging],
  [Bootstrap samples and random feature choices at each split],
  [Random forests],

  [Train sequentially so later models address errors left by earlier models],
  [Boosting, e.g. AdaBoost],
)

== Voting

#todo[
  E12C X4 The cut at petal width 0.8 cm survives every seed; the small rectangles in the overlap zone move around. The vote of 100 bootstrap trees (bagging, Part B) keeps the stable cuts and smooths the rest.
]
#todo[E12P X2b]

=== Hard and soft voting UwU

/ Hard voting: use threshold 0.5 to turn each probability into a class prediction. The class with the most votes wins.
/ Soft voting: average the three estimated probabilities equally, then compare the average with 0.5.

#exbox(todo[W12B S10])

=== Weighted voting

Idea: give the classifiers different voting weights

/ Weighted hard: add the weights supporting each predicted class; choose the class with the larger total.
/ Weighted soft: average estimated probabilities using these weights, then
  compare with 0.5. $ hat(p) = & (sum_t v_t hat(p)_t)/(sum_t v_t) \ $ where
  $v_t =$ classifier $t$'s weight and
  $hat(p)_t =$ its estimated probability \

#exbox(todo[W12B S12])

== Bagging

Idea: train each tree on a different bootstrap sample to ensure independent
errors.

Bagging (bootstrap aggregating): train one tree per bootstrap sample, then combine their predictions.
Here, the numbers 1-8 identify eight training observations.
#todo[W12B S13 diagram]
#{
  let s1 = (1, 1, 1, 3, 3, 5, 6, 7)
  let s2 = (2, 5, 5, 6, 6, 7, 8, 8)
  let s3 = (1, 3, 5, 5, 6, 6, 7, 8)
  let cells = (s1, s2, s3)
  let count = (s, v) => s.filter(x => x == v).len()
  let flat = ()
  for si in range(3) {
    flat.push(table.cell([sample #(si + 1)]))
    for j in range(8) {
      let v = cells.at(si).at(j)
      flat.push(if count(cells.at(si), v) >= 2 {
        table.cell(fill: colors.yellow.transparentize(70%), [g #v])
      } else { table.cell([#v]) })
    }
  }
  table(
    columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto),
    [sample], ..range(8).map(i => [obs #(i + 1)]),
    ..flat,
  )
  align(center, text(
    size: 0.75em,
  )[each row = a bootstrap sample (drawn with replacement); yellow = drawn twice])
}
- Draw eight observations with replacement: after each draw, put the observation back before drawing again.
- Each sample contains eight draws; some observations repeat and others are omitted.
Classification: vote. Regression: average predictions.

Bagging can reduce prediction variance by averaging trees trained on different samples.

#todo[W12B S14..16]
#todo[W12B S14 diagram]
#{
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
  let xs = lq.linspace(-1.5, 11.5, num: 200)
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

== Random forests

Idea: hide the best feature, let each split only see a random subset of the
features, so the trees and thus their errors differ.

With bagging all 20 trees start with all features, so their errors are
correlated.
With random forest every split chooses from a random subset of features
(```py max_features```).

#todo[W12B S17]
#todo[W12B S17 diagram]
#{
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

== Boosting

Using AdaBoost we can sequentially train the classifiers learning from the
mistakes of the previous ones.

In our worked example, the base classifiers are decision stumps: one question, two leaves.
+ Assign equal weights to every training observation (instance weights).
+ Train a base classifier using the current instance weights.
+ Calculate its weighted training accuracy and assign its predictor weight. More accurate classifiers receive more voting weight.
+ Increase the instance weights of misclassified observations, giving them more influence when training the next classifier.
+ Stop once the chosen number of classifiers has been trained; otherwise, return to step 2 with the updated weights.
+ Make the ensemble's prediction by combining the classifiers’ votes using their predictor weights.
Instance weights affect training. Predictor weights affect the final vote.

#todo[W12B S19..20]

#exbox[
  #todo[W12B S21..23 diagrams]
  #todo[E12C X7]
  #w12-adaboost-grid()
]

#todo[W12B S24..27]
#todo[W12B S26 diagram]
#{
  let a = lq.linspace(0.02, 0.98, num: 200)
  let v = a.map(x => calc.ln(x / (1 - x)))
  diagram2d(
    width: 14em,
    height: 10em,
    xlabel: "weighted accuracy",
    ylabel: $v_t$,
    lq.plot(a, v, mark: none, stroke: colors.darkblue + 1.2pt),
    lq.line((0.5, -4), (0.5, 4), stroke: colors.comment + 0.8pt),
    lq.line((0, 0), (1, 0), stroke: colors.comment + 0.8pt),
    lq.scatter((0.5,), (0.0,), size: 5pt, color: colors.green),
    lq.scatter((0.3,), (calc.ln(0.3 / 0.7),), size: 5pt, color: colors.red),
    lq.place(0.53, -0.4, text(size: 0.7em)[acc = 0.5 → 0]),
    lq.place(0.15, calc.ln(0.3 / 0.7) + 0.3, text(
      size: 0.7em,
    )[acc = 0.3 → #str(calc.round(calc.ln(0.3 / 0.7), digits: 2))]),
  )
}
#todo[W12B S27 diagram]
#{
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

=== Comparison with bagging

No method wins on every data set: compare candidates with cross-validation.

#table(
  columns: (auto, 1fr, 1fr),
  [], [bagging, random forest], [boosting (AdaBoost)],
  emph[members],
  [deep trees: low bias, high variance],
  [stumps, shallow trees: high bias],

  emph[training],
  [in parallel, plain vote or average],
  [in sequence, weighted vote],

  emph[lowers], [variance], [bias],
)

== scikit-learn

/ VotingRegressor: average numerical predictions from different regressors; equal weights here.

```py
from sklearn.ensemble import (VotingClassifier, VotingRegressor,
                              RandomForestRegressor, AdaBoostRegressor)
from sklearn.linear_model import LogisticRegression, LinearRegression
from sklearn.naive_bayes import BernoulliNB
from sklearn.neighbors import KNeighborsClassifier
from sklearn.tree import DecisionTreeRegressor

vote = VotingClassifier([("lr", LogisticRegression()),
                         ("nb", BernoulliNB()),
                         ("knn", KNeighborsClassifier(5))],
                        voting="soft", weights=[0.2, 0.6, 0.2])
vote_reg = VotingRegressor([("linear", LinearRegression()),
                            ("tree", DecisionTreeRegressor(max_depth=3))])
forest = RandomForestRegressor(n_estimators=200, oob_score=True)
ada = AdaBoostRegressor(DecisionTreeRegressor(max_depth=3),
                        n_estimators=300)
```

= Project

#todo[put into appropriate sections, add pipeline (MathFML?)]
/ Power law: A relationship where one quantity grows as a power of another. E.g.
  $
        q = & a dot x^b dot y^c \
    log q = & log a + b log x + c log y \
  $
/ Extrapolation: A model extrapolates when it predicts for inputs outside the
  range it saw during training.
/ Random forest model: An ensemble model: it builds many decision trees and
  combines their predictions. It can capture nonlinear relationships.
  #todo[research]
/ Standardizing features: Transforming each feature so it has mean 0 and
  standard deviation 1. This makes feature weights easier to compare. If
  features are standardized, "one unit" means one standard deviation.
/ Log-loss: Measures how wrong the probabilities are. It grows when
  probabilities are badly calibrated. #tr[kinda wrong/too specific]
/ Calibrating probabilities: A model is calibrated if its predicted
  probabilities match actual frequencies. For example, among data predicted to
  have $p approx 0.3$, about $30%$ should actually have that feature

AUC tells you how well the model ranks risk. Calibration tells you whether the
predicted probabilities are numerically correct.
