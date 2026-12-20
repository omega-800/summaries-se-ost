#import "../lib.typ": *
#import "./const.typ": *

#let rng = suiji.gen-rng-f(1)

#let exbox = (..args) => context exbox(breakable: is-cs.get(), ..args)

#context no-cs[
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

#context no-cs[
  #defbox("Range", [
    The range of a random variable $X$, shown by $"Range"(X)$ or $R_X$, is the set
    of possible values of $X$.
  ])
]

== Discrete random variables

The Probability Mass Function (PMF) of a discrete random variable is a function
$P(x)$ that provides the probability for each value $x$ of a discrete random
variable $X$.

$
                                0 <= P_X (x) <= & 1 \
                       sum_(x in R_X) P_X (x) = & 1 \
  "for any set" A subset R_X, space P(X in A) = & sum_(x in A)P_X (x) \
$

#context no-cs(exbox(table(
  columns: (auto, 1fr, 1fr, 1fr, 1fr, 1fr, 1fr),
  table.cell(colspan: 7)[Dice rolls],
  [Value $x$ of the random Variable $X$], $1$, $2$, $3$, $4$, $5$, $6$,
  $P(X=x)$, $1/6$, $1/6$, $1/6$, $1/6$, $1/6$, $1/6$,
)))

From the PMF, we can calculate the _expected value_
$
  E[X] = sum_(i=1)^oo P(x_i)
  dot x_i
$
which is the probability-weighted average of all possible outcomes.

=== Multiple Random Variables

The (joint) properties of multiple random variables are defined by the _Joint
Probability Mass Function_, usually simply called Joint Probability.

For *independent* random variables, the joint probability is simply the product
of the individual probabilities
$ P(X inter Y) = P(X) dot P(Y) $

#context no-cs[
  #exbox(
    title: [Rolling two dice],
    grid(
      columns: (1fr, auto),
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
]

== Conditional Probability

For *dependent* random variables we use the conditional probability of $X$ given
$Y$ defined as
$
  P(X|Y) = P(X inter Y)/P(Y), space "when" P(Y) > 0
$

Rules for working with conditional probability:
/ If $X$ and $Y$ are disjoint: $X inter Y = emptyset => & P(X|Y) = 0$
/ Multiplication rule: $P(X inter Y) = & P(X|Y) dot P(Y)$
/ Certain event: $Y subset X => & P(X|Y) = 1$
/ Nested events: $X subset Y => & P(X|Y) = P(X)/P(Y)$
/ Chain rule: $P(X inter Y) = & P(X) P(Y|X) = P(Y) P(X|Y)$
/ Independence: Two events $X$ and $Y$ are independent iff $     & P(X inter Y) = P(X) dot P(Y) \
  <=> & P(X|Y) = P(X)                && "if" P(Y) > 0 $
/ Conditional independence: Two events $X$ and $Y$ are conditionally independent
  given an event $Z$ with $P(Z) > 0$ if
  $
       P(X inter Y|Z) = & P(X|Z)P(Y|Z) \
    => P(X|Y inter Z) = & P(X|Z)
  $
/ Law of Total Probability: If $Y_1,Y_2,Y_3,...$ is a partition of the sample
  space $S$, then for any event $X$ we have
  $ P(X) = sum_i P(X inter Y_i) = sum_i P(X|Y_i)P(Y_i) $
/ Bayes' Rule: For any two Events $X$ and $Y$, where $P(X) != 0$, we have
  $
    P(Y|X) = & (P(X|Y) dot P(Y))/(P(X)) \
    "Interpretation: " quad "Posterior" = & ("Likelihood" times "Prior")/"Normalizer"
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

#no-cs(shared.unifdef)

#shared.cdfdef

#shared.pdfdef

#context no-cs[
  #shared.cdfex
]

== Distributions

=== Univariate normal distribution

#context shared.univariate-normal-def

#context shared.rule-68-95-99

=== Bernoulli distribution

A random variable $X$ is said to be a Bernoulli random variable with parameter
$p$, shown as $X ∼ "Bernoulli"(p)$, if its PMF is given by
$
  P_X (x) = cases(p & "for" x = 1, 1 - p quad & "for" x = 0, 0 & "otherwise")
$
where $0<p<1$

A Bernoulli random variable is associated with a certain event $A$. If event $A$
occurs, then $X=1$; otherwise $X=0$. For this reason the Bernoulli random
variable is also called the _indicator_ random variable. The indicator random
variable $I_A$ for an event $A$ is defined by
$ I_A=cases(1 quad & "if" A "occurs", 0 & "otherwise") $
The indicator random variable for an event $A$ has Bernoulli distribution with
parameter $p=P(A)$, so we can write $I_A∼"Bernoulli"(P(A))$.

// #todo[https://www.probabilitycourse.com/chapter3/3_1_5_special_discrete_distr.php]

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

// #todo[ Kahneman & Tversky ]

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

#context no-cs[
  Linear Models are the most simple model to explain a relationship between
  "Input" and "Output". Linear Regression is a standard method to find an optimal
  linear model.
]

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

#context no-cs[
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

  === Terms

  / Ground truth: the correct or observed answer used as a reference, e.g. the actual label assigned to an image
  / Model prediction: The answer a model produces for that example
  / Extrapolation: A model extrapolates when it predicts for inputs outside the
    range it saw during training.
]

== Linear Regression

#context cs-doc[
  Linear Regression is a standard method to find an optimal
  linear model describing  a relationship between variables.
][
  Linear Regression is a simple method to analyse data and quantify a relationship
  between variables. It has countless applications, most of them fall in one of
  two categories:
]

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

#context no-cs[
  #block(breakable: false, [#context shared.rss-ex])
]

=== Model

In ML, we use the term _model_ for any mathematical function that "explains the
data". More formally:
$
  y_i approx & f(x_i) \
       y_i = & f(x_i) + epsilon_i
$
Where $epsilon_i$ is "unexplained noise". It is often assumed that $epsilon_i$
follows a normal distribution.

#no-cs[
  The function $f$ can be anything from a constant up to a multi-million parameter
  deep neural network. The goal of ML is to find the model which explains the data
  as good as possible. Instead of approximating $y_i$, we calculate an estimate
  $accent(y, hat)_i$ of the (usually unknown) $y_i$
  $ accent(y, hat)_i approx & f(x_i) $
  In linear regression, we decide to only consider a linear relationship between
  the inputs and outputs. That is, before starting any learning algorithm, we
  constrain the model space to the family of linear functions. Such a design
  decision imposes an inductive bias on the model
]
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

Mean squared error (MSE) is the average of the squares of the errors. #no-cs[It is
  usually divided by 2, which does not change the location of the minimum. It
  cancels the factor 2 that appears when we take the derivative of the square.
  This simplifies the gradient.]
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
related. It can be quantified using the _Pearson correlation coefficient_
#no-cs[. Showing correlation is not hard, convincingly identifying causality on the other
  hand is.

  ==== Pearson correlation coefficient

  The Pearson correlation coefficient (PCC) is a correlation coefficient] that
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

#context no-cs(shared.corrdiags)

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

#context no-cs(todo[scikit-learn])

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

#context no-cs(todo[batch diagrams])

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
keeps fluctuating around the minimum. #no-cs[One can set $gamma$ to a very small value,
  in which case the fluctuations are smaller and SGD stays "close enough" to the
  minimum during the "late iterations".]

During the "early iterations", the situation is different: There is no benefit
staying close to the optimal trajectory. #no-cs[As long as SGD moves roughly in the
  direction toward the minimum, fluctuations (even relatively large ones) around
  the "optimal" trajectory are acceptable. One would therefore choose a large
  $gamma$ in order to improve the speed of the algorithm.]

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
  context grid(
    columns: (2fr, 3fr),
    align: center + horizon,
    gutter: 2em,
    ctd(
      width: 170pt * if is-cs.get() { .25 } else { 1 },
      height: 170pt * if is-cs.get() { .25 } else { 1 },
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
      width: 240pt * if is-cs.get() { .3 } else { 1 },
      height: 240pt * if is-cs.get() { .18 } else { .6 },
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

#context no-cs(todo[scikit-learn])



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
(_beam-search_). The output is a probability distribution over a dictionary,
according to which the next word is sampled. Each output is added to the
input-context (this is called _auto-regressive_).

=== Where the LLM stores its "knowledge"

In the weights (aka "parametric memory"), data is not stored explicitly (no
"database"). This is a key limitation of LLMs, because one can't add data
easily, thus being never up to date.

== Representation of words

#no-cs[One can use vectors to represent words based on their meaning.]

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
of the vector-space.

#exbox(align(center, context diagram2d(
  xaxis: (ticks: none, lim: (0, 1.25)),
  yaxis: (ticks: none, lim: (0, 1.25)),
  width: 400pt * if is-cs.get() { .4 } else { 1 },
  ..(if is-cs.get() { (height: 1.5cm) }),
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
  lq.place(0.3, .1, tg[amazing]),
  lq.place(0.5, .2, tg[wonderful]),
  lq.place(0.7, .1, tg[TempleOS]),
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


#context no-cs(todo[
  watch 3b1b and self-study because some professors are too lazy to provide the
  materials themselves ig
])

= Generalization

#no-cs[Given data from an unknown function that doesn't simply fit a straight line
  needs a more flexible model. The challenge is choosing how flexible:]
/ Underfitting: The model is too rigid and misses real structure.
/ Overfitting: The model is too flexible and follows noise.

#no-cs[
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
    context diagram2dnx(
      width: 100%,
      height: if is-cs.get() { 1cm } else { 4cm },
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
#context grid(
  columns: (1fr, 1fr, 1fr),
  align: center + horizon,
  ..(rys1, rys.map(_ => rys.sum() / rys.len()), rxs.rev().map(x => x / 2)).map(
    ys => diagram2d(
      width: if is-cs.get() { 100% } else { 5cm },
      height: if is-cs.get() { 1cm } else { 3cm },
      title: $R^2 = #calc.round(r2(rys, ys), digits: 2)$,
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
#let bvdg = (xs, ys) => context diagram2dnx(
  width: if is-cs.get() { 2cm } else { 5cm },
  height: if is-cs.get() { 2cm } else { 5cm },
  xlim: (-5, 5),
  ylim: (-5, 5),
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
    context diagram2dnx(
      width: if is-cs.get() { 100% } else { 8cm },
      height: if is-cs.get() { 2cm } else { 5cm },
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
#context align(center, {
  pad(
    left: if is-cs.get() { 1.5cm } else { 3cm },
    top: 1em,
    bottom: 1em,
    diagram2dnx(
      width: if is-cs.get() { 100% } else { 10cm },
      height: if is-cs.get() { 2cm } else { 4cm },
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
    ),
  )
})

Their sum is U-shaped. The optimum complexity balances bias#super[2] and
variance, and even there the error stays above the noise level.
The goal is low bias and low variance, a model "as complex as the data permits".

#context no-cs[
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
]

= Regularization
#no-cs[
  We could reduce the variance of a complex model by removing features (lowering $p$).
  This might worsen the results though and would require manual intervention.
  What one can do instead is apply weights to the features.
]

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
#todo[W7B S18 diagram]

#context no-cs[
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
]

= Feature Scaling

Magnitudes of weights $w_1$ and $w_2$ could be very different. A coefficient's
size reflects the *unit* of its feature and says nothing about how *important*
the feature is. For better comparison and analysis across features we should
scale/standardize them.

Scaling should happen before regularization (Ridge or Lasso). After standardization,
changing the original measurement units does not change the Lasso fit.

Standardization can also make gradient descent converge faster and more
reliably. #no-cs[
  The loss surface may be very stretched: gradient descent will zigzag across
  and require small steps to avoid overshooting. By putting features on comparable
  scales the surface is more balanced, so updates can move toward the minimum more
  directly.]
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

#context no-cs[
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
]

== Outliers

#let xs = (2, 3, 4, 4, 5, 5, 6, 7, 20)
#let xs1 = xs.slice(0, -1)
#tp[Purple] = ${tp(#xs1.map(x => $#x$).join($,$))}$ doesn't have outliers\
#td[Blue] = ${td(#xs.slice(0, xs.len() - 1).map(x => $#x$).join($,$)\,) tr(#xs.at(-1))}$ has an outlier\
#context block(breakable: false, table(
  columns: (1fr, 1fr, 1fr),
  align: center + horizon,
  [StandardScaler], [MinMaxScaler], [RobustScaler],
  ..autoscaler
    .values()
    .map(f => diagram2d(
      yaxis: (ticks: none, lim: (0, 3)),
      width: if is-cs.get() { 100% } else { 5cm },
      height: if is-cs.get() { 1cm } else { 3cm },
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

#no-cs[
  If we standardize $y$ then the model's predictions represent standard deviations
  from the target, not the target unit (e.g. dollars). Recovering the unit back
  to e.g. dollars is as simple as just applying the inverse function of the
  standardization.
]

The test set should *never* be standardized, otherwise information leaks from the
test data and makes the test score too optimistic.

#todo[ex: With raw features one $alpha$
  has to serve a gradient that is about 1'000 times larger for sqft_living than for bedrooms. ]

#context no-cs[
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
]

= Cross-Validation
#no-cs[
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

  Solution:] Choose on a #tp[validation set] -- the #tr[test set] is for the final check only.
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

#exbox(todo[W8 S20])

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

#context no-cs[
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
]

== Grid Search

GridSearchCV is a tool that does exhaustive hyperparameter tuning by trying every
combination in a parameter grid and evaluating each one with cross-validation.

#todo[W8B S28 diagram]

#context no-cs[
  === scikit-learn

  ```py
  pipe = Pipeline([("poly", PolynomialFeatures(include_bias=False)),
                   ("scaler", StandardScaler()),
                   ("model", Ridge())])
  grid = {"poly__degree": range(1, 16),
          "model__alpha": np.logspace(-4, 2, 13)}
  cv = KFold(n_splits=5, shuffle=True, random_state=0)
  search = GridSearchCV(pipe, grid, cv=cv, scoring="neg_mean_squared_error")
  search.fit(X_train, y_train)    # 975 fits, then refit on all training data
  print("Selected settings:", search.best_params_)
  print("CV MSE:", -search.best_score_)
  test_mse = mean_squared_error(y_test, search.predict(X_test))
  print("Final test MSE:", test_mse)
  ```

  #notbox[
    - ```py search.fit()``` selects the hyperparameters using CV, then refits the selected pipeline on all supplied
      training data.
    - Parameter names: use the pipeline step name, then two underscores and the parameter name, e.g.,
      ```py poly__degree``` and ```py model__alpha```.
    - ```py refit=True``` (default): after CV selects the hyperparameters, fit the selected pipeline on all training
      data. ```py best_estimator_``` is the refit model.
  ]
]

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
#no-cs[
  Binary classification is the process of putting results into one of only two possible
  categories/classes.
]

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

#context shared.sigmoid-def
#context no-cs(shared.sigmoid-obs)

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
#let xs = lq.linspace(-5, 15, num: 100)
#let lys = xs.map(lfn)
#let mys = xs.map(mfn)
#let lmin = lys.position(x => x <= calc.min(..lys))
#let mmin = mys.position(x => x <= calc.min(..mys))
#context {
  let dargs = if is-cs.get() { (height: 1cm, width: 90%) }
  grid(
    columns: (1fr, 1fr),
    align: center,
    diagram2d(
      ..dargs,
      ylabel: $MSE$,
      xlabel: $w_1$,
      ylim: (-.05, .5),
      lq.plot(xs, mys, mark: none),
      lq.line((xs.at(mmin), 0), (xs.at(mmin), mys.at(mmin)), stroke: red + 2pt),
    ),
    diagram2d(
      ..dargs,
      ylabel: $L$,
      xlabel: $w_1$,
      // ylim: (-.05, .5),
      lq.plot(xs, lys, mark: none),
      lq.line((xs.at(lmin), 0), (xs.at(lmin), lys.at(lmin)), stroke: red + 2pt),
    ),
  )
}

// #let (predict-proba,) = (mltyp.logistic-regression().fit)(dxs.map(x=>(x,)), dys)
// #let pys = xs.map(x=>predict-proba((x,)).at(0))
//
// #diagram2d(
//   lq.plot(xs, pys),
// )

// #todo[W9A S23 diagram]

We want a small penalty if prediction and label agree, and a large penalty if
they disagree. $=>$ Confident and right costs almost nothing;
confident and wrong costs a lot.

To choose $w$ so that the observed labels are as likely as possible, we can turn
maximum likelihood into _log loss_ (also called binary cross-entropy) and optimize on $w$:
$
  & product_({i | y_i = 1}) hat(p)_i && dot product_({i | y_i = 0}) (1 -
    hat(p)_i) && "maximize"\
  & sum_({i | y_i = 1}) ln hat(p)_i && dot sum_({i | y_i = 0}) ln (1 - hat(p)_i)
  && "take" ln "to turn" Pi "into" Sigma\
  L(w) = & -1/n sum_(i=1)^n y_i ln hat(p)_i && + (1 - y_i) ln (1 - hat(p)_i)
  quad &&
  "flip the sign, average"\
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

Once we have learned the weights $w$ using gradient descent, we can predict the class. The boundary is where the S-curve
crosses $tau$, at $z = sigma^(-1) (tau)$

#{
  let xs = (1, 2, 3, 5, 6, 8)
  let ys = (-1, -1, -1, 1, 1, 1)
  let xsl = lq.linspace(0, 15)
  let (predict-proba,) = (mltyp.logistic-regression().fit)(
    xs.map(x => (x,)),
    ys,
  )
  grid(
    columns: (1fr, 1fr),
    align: center,
    ..range(2).map(i => {
      let t = if i == 0 { 0.5 } else { 0.1 }
      let ysl = xsl.map(x => predict-proba((x,)).at(0) - t)
      let i = ysl.position(x => x >= 0)
      let n = xsl.at(i)
      diagram2dnx(
        title: $tau = #t$,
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
}

#context no-cs[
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
]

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


  #context grid(
    columns: if is-cs.get() { 1 } else { (1fr, 1fr) },
    [
      #no-cs(v(.5em))
      Probability of seeing "Dan", given a #tg[ham] email (_likelihood_): $ P("Dear"|tg("ham"))
      = n_(y j)/n_y = 2/tg(9) $
      Probability of an email being #tg[ham] (_prior_): $ P(tg("ham")) = n_y/n = tg(9)/(tg(9) +
      tr(6)) = 3/5 $
    ],
    diagram2d(
      xaxis: (ticks: range(spam.len()).map(x => x * 2 + 1.5).zip(words)),
      ylabel: "Word count",
      ..(if is-cs.get() { (width: 100%, height: 1cm) } else { (width: 8cm) }),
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

#context no-cs[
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
]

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

#context exbox[
  - Low $tau$: high recall, low precision
  - Higher thresholds usually improve precision
  - No threshold maximizes both
  Choosing $tau$ is a business decision:
  the math shows the trade-off, the
  application sets the costs.
  #{
    let _tau = lq.linspace(0, 1, num: 100)
    let prec = _tau.map(t => {
      let tp = w10-spam.filter(x => x >= t).len()
      let fp = w10-ham.filter(x => x >= t).len()
      if tp + fp == 0 { 0.0 } else { tp / (tp + fp) }
    })
    let rec = _tau.map(t => w10-spam.filter(x => x >= t).len() / w10-spam.len())
    let f1 = prec.zip(rec).map(((p, r)) => 2 * p * r / (p + r))
    let d = diagram2d(
      width: if is-cs.get() { 80% } else { 10cm },
      height: if is-cs.get() { 2cm } else { 5cm },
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

#context {
  let diag = diagram2dbx(
    legend: (position: (105%, 0%)),
    width: if is-cs.get() { 2cm } else { 6cm },
    height: if is-cs.get() { 2cm } else { 6cm },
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
  #context {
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
        width: if is-cs.get() { 1.5cm } else { 10em },
        height: if is-cs.get() { 1.5cm } else { 10em },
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
        width: if is-cs.get() { 1.5cm } else { 10em },
        height: if is-cs.get() { 1.5cm } else { 10em },
        xaxis: (ticks: (0, 0.5, 1)),
        yaxis: (ticks: (0, 0.5, 1)),
        ylabel: [TPR],
        xlabel: [FPR],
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
/ Calibrating probabilities: A model is calibrated if its predicted
  probabilities match actual frequencies. For example, among data predicted to
  have $p approx 0.3$, about $30%$ should actually have that feature
  #todo[calibration curve/buckets]

AUC tells you how well the model ranks risk. Calibration tells you whether the
predicted probabilities are numerically correct.

#context no-cs[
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
]

== More than two classes

If we have more than two classes, we can use
/ One-vs-rest (OvR): for $M$ classes train $M$ binary classifiers, each class vs all others, then
  predict the class with the highest $hat(p)$

#align(center, image("img/s8.svg"))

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

#context {
  let (rng, xs1) = suiji.normal(rng, loc: 2, size: 50, scale: .5)
  let (rng, ys1) = suiji.normal(rng, loc: 2, size: 50, scale: .5)
  let (rng, xs2) = suiji.normal(rng, loc: 4, size: 50, scale: .5)
  let (rng, ys2) = suiji.normal(rng, loc: 4, size: 50, scale: .5)
  let (rng, xs3) = suiji.normal(rng, loc: 2, size: 50, scale: .5)
  let (rng, ys3) = suiji.normal(rng, loc: 2, size: 50, scale: .5)

  let diag = diagram2dbx.with(
    width: if is-cs.get() { 2cm } else { 13em },
    height: if is-cs.get() { 1.5cm } else { 10em },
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

A third feature can make the classes in the second diagram linearly separable:
$ x_3 = x_1^2 + x_2^2 = "squared distance from the center" $
The horizontal plane separates almost all points.

#context no-cs[
  #let zsc = xsc.zip(ysc).map(((x, y)) => x * x + y * y)
  #let zsc2 = xsc2.zip(ysc2).map(((x, y)) => x * x + y * y)
  #let tsf = c => (x, y, z) => c.transparentize(calc.max(0, 3 + x + y) * 8%)
  #let tsf2 = c => (x, y, z) => c.transparentize(calc.max(0, 3 + x + y) * 15%)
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
    pt.scatter(
      xsc,
      ysc,
      zsc,
      fill-color-fn: tsf2(colors.darkblue),
      stroke-color-fn: tsf(colors.darkblue),
    ),
    pt.plane(
      pt.plane-normal(
        (0, 0, 1),
        (calc.min(..zsc2) + calc.max(..zsc)) / 2,
      ),
      stroke: none,
      fill: colors.green.transparentize(60%),
    ),
    pt.scatter(
      xsc2,
      ysc2,
      zsc2,
      fill-color-fn: tsf2(colors.purple),
      stroke-color-fn: tsf(colors.purple),
    ),
  ))
]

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

  #context {
    let A = (1.0, 1.0)
    let B = (4.0, 3.0)
    let point = (p, label, col) => (
      lq.scatter((p.at(0),), (p.at(1),), size: .75em, color: col),
      lq.place(p.at(0) + 0.3, p.at(1) - 0.3, [$label$]),
    )
    let diag = diagram2dbx.with(
      width: if is-cs.get() { 1.5cm } else { 4cm },
      height: if is-cs.get() { 1.5cm } else { 4cm },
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
      width: if is-cs.get() { 1.5cm } else { 4cm },
      height: if is-cs.get() { 1.5cm } else { 4cm },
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
  #context grid(
    columns: (1fr, 1fr),
    {
      let idx3 = _nearest-idx(_kpts, _kq, 3)
      let idx5 = _nearest-idx(_kpts, _kq, 5)
      let r3 = distance-euclid(_kq, _kpts.at(idx3.at(2)))
      let r5 = distance-euclid(_kq, _kpts.at(idx5.at(4)))
      align(center, diagram2dbx(
        width: if is-cs.get() { 2cm } else { 6cm },
        height: if is-cs.get() { 2cm } else { 6cm },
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
        width: if is-cs.get() { 2cm } else { 6cm },
        height: if is-cs.get() { 2cm } else { 6cm },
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

Scaling strongly affects $k$NN, as seen in the diagrams below.

// #todo[W10B S23 diagram]
#align(center, image("img/s23.svg"))

#todo[W10B S31..33
]

=== How k shapes the decision regions

$k= n$: all 150 flowers vote $=>$ the same prediction everywhere.
#todo[precision, recall]
// #todo[W10B S25..30 diagrams]
#align(center, image("img/s25.svg"))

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

#context no-cs[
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
]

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

#context exbox[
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
        width: if is-cs.get() { 1.5cm } else { 15em },
        height: if is-cs.get() { 1.5cm } else { 15em },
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

#context {
  let pts = _pts2
  let px = pts.map(p => p.at(0))
  let py = pts.map(p => p.at(1))
  let mk = (labs, cxs, cys, wcss) => {
    let col = labs.map(l => color-cycle.at(l))
    diagram2dbx(
      width: if is-cs.get() { 1.5cm } else { 15em },
      height: if is-cs.get() { 1.5cm } else { 15em },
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

#align(center, image("img/w11kpp.svg"))

=== Scaling

As in $k$NN, k-means clustering is strongly affected by scaling.

#align(center, image("img/w11scale.svg"))

#context no-cs[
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
]

== Choosing K

K in k-means is not k in KNN
/ k in KNN: how many labeled neighbors vote on one prediction
/ K in k-means: how many groups we split the data into

#align(center, image("img/w11ck.svg"))

=== Elbow

The elbow: the $K$ after which an extra cluster
buys little.

#align(center, image("img/w11elbow.svg"))
- K = 3 is a sensible choice: WCSS falls sharply up to this point. WCSS drops from 99 to 6.
- Increasing K from 3 to 4 or 5 reduces WCSS by only 1 per added cluster.
- The smallest WCSS would pick K = 12 (WCSS 0).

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
    context {
      let i = (3, 1)
      let c1 = ((3, 1), (3, 2))
      let c2 = ((1, 3), (1, 2), (1, 1), (2, 2))
      let px = c1.map(p => p.at(0))
      let py = c1.map(p => p.at(1))
      let qx = c2.map(p => p.at(0))
      let qy = c2.map(p => p.at(1))
      align(center, diagram2dbx(
        width: if is-cs.get() { 1.5cm } else { 15em },
        height: if is-cs.get() { 1.5cm } else { 15em },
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

#align(center, image("img/w11es.svg"))

/ The two criteria pick different $K$: the WCSS curve has its elbow at $K = 3$,
  while the silhouette score peaks at $K = 4$. Both are heuristics. Find a
  compromise between different targets, decide with the purpose. E.g. a botanist
  knows that there are 3 species.

=== Limits of k-means

#align(center, image("img/w11lim.svg"))

[The moons become one cluster each: k-means cuts each crescent in half.
The small clouds get absorbed: k-means merges them into one cluster instead
of keeping $500$/$30$/$30$. k-means assumes round clusters of similar size.]

#context no-cs[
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

#context grid(
  columns: if is-cs.get() { (2fr, 1fr) } else { 2 },
  [
    - Each axis is a feature; each point is a flower.
    - Each question cuts one region parallel to an axis. Each leaf gives the same predicted class and probability vector throughout its region.
    - With two features, leaf regions are rectangles. With more features, they are higher-dimensional regions.
  ],
  image("img/s9.svg"),
)

=== Impurity

/ Pure child: $G = 0$, a group containing only one class (e.g. $(50, 0, 0)$).
/ Mixed child: $G > 0$, a group containing only multiple classess (e.g. $(0, 49, 5)$)

Impurity is a numerical measure of how mixed a node is. A fair comparison must consider both children and their sizes.

#context exbox({
  let dots = ()
  for i in range(5) {
    for j in range(2) { dots.push((i, -j)) }
  }
  let pane = (gidx, label) => {
    diagram2dbx(
      width: if is-cs.get() { 2cm } else { 12em },
      height: if is-cs.get() { .5cm } else { 6.5em },
      xaxis: (lim: (-0.6, 4.6), ticks: none),
      yaxis: (lim: (-1.6, 0.6), ticks: none),
      title: label,
      lq.scatter(
        dots.map(p => p.at(0)),
        dots.map(p => p.at(1)),
        size: 1em,
        color: range(10).map(i => if gidx.contains(i) { colors.green } else {
          colors.purple
        }),
      ),
    )
  }
  grid(
    columns: (1fr, 1fr, 1fr),
    align: center,
    pane((), [Pure\ $tp(100% A), space tg(0% B) space => G = 0$]),
    pane((7, 9), [Some mixing\ $tp(80% A), space tg(20% B) space => G = 0.32$]),
    pane(
      (0, 2, 4, 6, 8),
      [Most mixed\ $tp(50% A), space tg(50% B) => G = 0.5$],
    ),
  )
})

_Gini_ impurity is the probability that the two class labels differ. Lower Gini
means a purer node. With $n$ class shares $q_1, q_2, ..., q_n$ the probability of
matching labels is $sum_(i=1)^n q_i^2$. $ G = 1 - sum_(i=1)^n q_i^2 $
E.g. for 80% / 20%: $G= 1 −(0.8^2 + 0.2^2) = 0.32$.
Maximum Gini: 0.5 for two classes; approximately 0.667 for three classes, etc.

=== Scoring the splits

We can compare candidate splits by calculating Gini impurity and using Gini reduction.

/ Split score: average child Gini, weighted by child sizes. $ G_"split" = n_L/n G_L + n_R/n G_R $
/ Gini reduction: parent Gini minus split score.

The lowest weighted split score wins.

#exbox[
  #{
    let node = node.with(width: 8em)
    grid(
      columns: (1fr, 1fr),
      align: center,
      [*Question 1*], [*Question 2*],
      diagram(
        spacing: (.5em, 2em),
        node((.5, 0), [10A, 10B\ $G_"parent" = 0.5$]),
        edge((0, 1), "-|>", label: "Yes"),
        edge((1, 1), "-|>", label: "No"),
        node((0, 1), [8A, 2B\ $n_L =& 10\ G_L =& 0.32$]),
        node((1, 1), [2A, 8B\ $n_R =& 10\ G_R =& 0.32$]),
        node(
          (.5, 2),
          [$G_"split" = 0.32, quad Delta G = 0.18$],
          stroke: none,
          width: 16em,
        ),
      ),
      diagram(
        spacing: (.5em, 2em),
        node((.5, 0), [10A, 10B\ $G_"parent" = 0.5$]),
        edge((0, 1), "-|>", label: "Yes"),
        edge((1, 1), "-|>", label: "No"),
        node((0, 1), [2A, 0B\ $n_L =& 2\ G_L =& 0$]),
        node((1, 1), [8A, 10B\ $n_R =& 18\ G_R =& 0.494$]),
        node(
          (.5, 2),
          [$G_"split" = 0.444, quad Delta G = 0.056$],
          stroke: none,
          width: 16em,
        ),
      ),
    )
  }
  Calculating Question 2: $       G_R = & 1 - (8/18)^2 - (10/18)^2   && approx 0.494 \
  G_"split" = & 2/20 dot 0 + 18/20 dot G_R && approx 0.444 \ $
  Question 1 wins: lower split score, larger Gini
  reduction. Question 2 leaves 90% of the observations in
  a highly mixed (impure) child.
]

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

=== Training

#grid(
  columns: 2,
  [
    + Choose the first question
      - Start with all labelled training data in one node. No question has been chosen yet.
      - At the root, compare candidate thresholds for your features
        using all training data. Test all valid candidate thresholds for each feature
      - Choose the threshold/question with the lowest weighted child gini
    + Split, repeat
      - Apply the chosen question (split)
      - Then search again using only the observations in each mixed child.
    + Stop and form the leaves
      - With chosen depth limit of $n$: Apply the $n$th question, then stop.
      - Without the depth limit: continue until nodes are pure or no valid split remains.
  ],
  {
    // so much duplicated code everywhere
    let w12-class-pane(model) = {
      let xarr = w10-ix
      let yarr = w10-iy
      let gxr = (0.5, 7.2)
      let gyr = (0.0, 2.8)
      let fitted = (model.fit)(w10-pts, _irlabs)
      let n = 30
      let gx = lq.linspace(gxr.at(0), gxr.at(1), num: n)
      let gy = lq.linspace(gyr.at(0), gyr.at(1), num: n)
      let pts = ()
      for y in gy {
        for x in gx { pts.push((x, y)) }
      }
      let preds = (fitted.predict)(pts)
      let z = range(n).map(j => preds.slice(j * n, (j + 1) * n))
      diagram2dbx(
        width: 11em,
        height: 4em,
        lq.colormesh(
          gx,
          gy,
          z,
          map: color-cycle.slice(0, 3).map(i => i.transparentize(50%)),
          min: 0,
          max: 2,
          z-index: 1,
        ),
        lq.scatter(xarr, yarr, size: 3.5pt, color: _irlabs.map(
          l => color-cycle.at(l),
        )),
      )
    }
    grid(..range(4).map(i => w12-class-pane(
        mltyp.decision-tree-classifier(max-depth: i),
      )))
  },
)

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

If no depth limit is specified, the tree grows until it meets another stopping
condition. A leaf may be pure, or it may remain impure because no allowed split
can separate the remaining examples, e.g. identical feature measurements
have different labels, or other stopping constraints prevent a split.

=== Comparing decision boundaries

/ Decision tree: Axis-parallel cuts; diagonal boundaries need many steps.
/ Logistic regression: Straight boundaries that can lie at any angle.
/ KNN: Irregular regions shaped by nearby training observations.

#align(center, image("img/s25w12.svg"))

#todo[W12A S26..28]

=== Standardization

- *No feature standardization is required*. Standardization preserves the order of feature values, so the same candidate groups can be formed.
- Split scores depend on the observations in those groups, rather than distances between feature values.
- Scaling matters for KNN's distances and Ridge/Lasso's coefficient penalties.
E.g. Petal width ≤ 0.8 cm and petal width ≤ 8 mm separate exactly the same flowers.

=== Overfitting

Growing the full tree improves training fit, but can worsen predictions for held-out data. Choose depth by
validation performance.

Limiting growth or pruning reduces the overfitting variance, averaging trees removes it.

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

=== Pruning

Overfitting can be combatted using pruning. There are two ways we can prune our tree:

/ Stop early (pre-pruning): Allow a split only if it satisfies the chosen depth or leaf-size limits.
  Pre-pruning *can leave impure leaves*. Cross-validation helps choose how much growth to allow.
/ Prune afterwards (post-pruning): First grow a larger tree, then remove selected branches.
  Remove a question and its descendant branches, replacing them with one leaf.
  Post-pruning removes a question that *does not change any prediction*.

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

=== Cost-complexity pruning

- Cost of a tree $T$: $C_alpha (T) = G(T) + alpha dot "number of leaves"$. The best tree has the lowest cost
- $G(T)$ is its weighted leaf impurity (training fit, lower is better)
- $alpha$ (```py ccp_alpha```) is the price you pay for each leaf

$alpha$ can be chosen through cross-validation.

#exbox[

  #{
    let node = node.with(width: 8em)
    grid(
      columns: (1fr, auto, 1fr),
      align: center,
      [*Keep two leaves*], [], [*Merge into one leaf*],
      diagram(
        spacing: (.5em, 2em),
        node((.5, 0), $x_j <= t?$),
        edge((0, 1), "-|>", label: "Yes"),
        edge((1, 1), "-|>", label: "No"),
        node((0, 1), [8A, 2B]),
        node((1, 1), [7A, 3B]),
        node(
          (.5, 2),
          [$G(T) = 0.37, quad "cost" = 0.37 + 2 alpha$],
          stroke: none,
          width: 16em,
        ),
      ),
      $-->$,
      diagram(
        spacing: (.5em, 2em),
        node((.5, 0), [15A, 5B]),
        node(
          (.5, 1),
          [$G(T) = 0.375, quad "cost" = 0.375 + alpha$],
          stroke: none,
          width: 16em,
        ),
      ),
    )
  }
  #table(
    columns: (1fr, 1fr, 1fr, 1fr),
    $alpha$, [keep two leaves], [merge], [lower cost],
    $0.002$, $0.374$, $0.377$, [keep],
    $0.005$, $0.380$, $0.380$, [tie],
    $0.010$, $0.390$, $0.385$, [merge],
  )
  The question saves $0.375 −0.370 = 0.005$ impurity for one extra leaf: keep it
  only if $alpha < 0.005$. With
  several splits, the smallest such value is pruned first (weakest link).
]

#context no-cs[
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
  #notbox[
    - tunes the pre-pruning settings. Best: ```py max_depth=2```, ```py min_samples_leaf=1```;
      deeper trees tie, and the simplest is returned
    - other impurity measure: ```py DecisionTreeClassifier(criterion="entropy")```
    - for new observations ```py X_new```: ```py search.predict(X_new)``` returns classes;
      ```py search.predict_proba(X_new)``` returns estimated class probabilities (the class proportions in the leaf)
    - ```py from sklearn.tree import plot_tree
      plot_tree(search.best_estimator_, filled=True)``` shows this
      fit: same thresholds as earlier, but the counts come from the 120 training flowers
    - numeric target (regression): ```py DecisionTreeRegressor```, same hyperparameters,
      ```py scoring="neg_mean_squared_error"``` (negated, so larger is better)
  ]
]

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
#notbox[
  / Split first: Keep the test set aside; generate candidate $alpha$ from the training data only.
  / Compare by CV: Pick the $alpha$ with the best mean CV score.
  / Refit, then test: Fit the selected setting on all training data; test once.

  The pruning path proposes candidates; cross-validation chooses the setting.
]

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

Weighted voting: give the classifiers different voting weights
/ Weighted hard: add the weights supporting each predicted class; choose the class with the larger total.
/ Weighted soft: average estimated probabilities using these weights, then
  compare with 0.5. $ hat(p) = & (sum_t v_t hat(p)_t)/(sum_t v_t) \ $ where
  $v_t =$ classifier $t$'s weight and
  $hat(p)_t =$ its estimated probability \

#exbox[
  Three classifiers estimate the probability that the same email is spam:

  #let ys = (7, 6, 5, 3, 1)
  #let xs = (0.45, 0.95, 0.4, 0.6, 0.74)
  #let cs = (
    colors.black,
    colors.darkblue,
    colors.black,
    colors.purple,
    colors.purple,
  )
  #let t = .5

  #context align(center, diagram2dbx(
    height: if is-cs.get() { 2cm } else { 5cm },
    width: if is-cs.get() { 100% } else { 9.5cm },
    yaxis: (
      subticks: none,
      ticks: (
        "",
        [weighted soft vote],
        [weighted hard vote],
        [soft vote],
        [hard vote],
        [KNN ($k = 5$)],
        [Naive Bayes],
        [logistic regression],
      )
        .map(text.with(1.5em))
        .enumerate(),
      lim: (0, 9),
    ),
    xaxis: (label: [$hat(p)$ spam], ticks: (0, .5, 1), lim: (0, 1.05)),
    lq.hbar(xs, ys, fill: cs),
    ..xs
      .zip(ys, cs)
      .map(((x, y, c)) => (
        lq.place(x + .05, y, text(c, $#x$)),
        lq.place(1.2, y, text(c, if x > t [spam] else [ham])),
      ))
      .join(),

    lq.place(1.2, 9, [*vote*]),
    lq.place(1.2, 4, text(colors.purple, [ham])),
    lq.place(.01, 4, align: left, [2 $times$ ham, 1 $times$ spam]),
    lq.place(1.2, 2, text(colors.purple, [spam])),
    lq.place(.01, 2, align: left, [ham 0.4, spam 0.6]),
    lq.place(1.4, 9, [*weight*]),
    lq.place(1.4, 7, $0.2$),
    lq.place(1.4, 6, $0.6$),
    lq.place(1.4, 5, $0.2$),
    lq.place(t, 8, $tau = #t$),
  ))

  / Hard voting: use threshold 0.5 to turn each probability into a class prediction. The class with the most votes wins.
    2 ham vs 1 spam $=>$ ham
  / Soft voting: average the three estimated spam probabilities equally, then compare the average with 0.5.
    $abs(p) = (0.45+0.95+0.4)/3 = 0.6 > 0.5 =>$  spam
  / Weighted hard: add the weights supporting each predicted class; choose the class with the larger total.
    $2 dot 0.2 = 0.4$ ham vs $1 dot 0.6 = 0.6$ spam $=>$ spam
  / Weighted soft: average estimated spam probabilities using these weights, then compare with 0.5.
    $hat(p) = (0.2 dot 0.45 + 0.6 dot 0.95 + 0.2 dot 0.4) / (0.2 + 0.6 + 0.2) = 0.74 > 0.5 =>$ spam

  Weights need not sum to 1; otherwise, divide the
  weighted sum by the total weight.
  Weights control each classifier’s influence.
]

== Bagging

Idea: train each tree on a different bootstrap sample to ensure independent
errors.

Bagging (bootstrap aggregating): train one tree per bootstrap sample, then combine their predictions.
Here, the numbers 1-8 identify eight training observations.
Each row = a bootstrap sample (drawn with replacement). #highlight(fill: colors-l.darkblue.lighten(60%))[light blue] = drawn once, #highlight(fill: colors-l.darkblue)[dark blue] = drawn twice

#{
  let s1 = (1, 1, 1, 3, 3, 5, 6, 7)
  let s2 = (2, 5, 5, 6, 6, 7, 8, 8)
  let s3 = (1, 3, 5, 5, 6, 6, 7, 8)
  let cells = (s1, s2, s3)
  let count = (s, v) => s.filter(x => x == v).len()
  let flat = ()
  for si in range(3) {
    flat.push(grid.cell([sample #(si + 1)]))
    for j in range(8) {
      let v = cells.at(si).at(j)
      flat.push(if count(cells.at(si), v) >= 2 {
        grid.cell(fill: colors-l.darkblue, [#v])
      } else { grid.cell(fill: colors-l.darkblue.lighten(60%), [#v]) })
    }
    flat.push($->$)
    flat.push(grid.cell(
      fill: colors-l.darkblue.lighten(60%),
      [$h_#{ si + 1 }$],
    ))
    if si == 1 {
      flat.push($->$)
      flat.push(grid.cell(fill: colors-l.darkblue.lighten(60%), [vote/average]))
    } else {
      flat.push([])
      flat.push([])
    }
  }
  grid(
    columns: (auto, ..(1fr,) * 8, ..(auto,) * 4),
    gutter: .25em,
    align: center,
    inset: .25em,

    [training set],
    ..range(8).map(i => grid.cell(
      fill: colors-l.darkblue.lighten(60%),
      [#(i + 1)],
    )),
    [],
    [],
    [],
    [],
    ..flat,
  )
}

- Draw eight observations with replacement: after each draw, put the observation back before drawing again.
- Each sample contains eight draws; some observations repeat and others are omitted.
Classification: vote. Regression: average predictions.

Bagging can reduce prediction variance by averaging trees trained on different samples.


#{
  let s1 = (1, 1, 1, 3, 3, 5, 6, 7)
  let s2 = (2, 5, 5, 6, 6, 7, 8, 8)
  let s3 = (1, 3, 5, 5, 6, 6, 7, 8)
  let cells = (s1, s2, s3)
  let count = (s, v) => s.filter(x => x == v).len()
  let flat = ()
  for si in range(3) {
    flat.push(grid.cell([sample #(si + 1)]))
    for j in range(8) {
      let v = cells.at(si).at(j)
      flat.push(if count(cells.at(si), v) >= 2 {
        grid.cell(fill: colors-l.darkblue, [#v])
      } else { grid.cell(fill: colors-l.darkblue.lighten(60%), [#v]) })
    }
    if si == 0 {
      flat.push([2])
      flat.push([4])
      flat.push([8])
    } else if si == 1 {
      flat.push([1])
      flat.push([3])
      flat.push([4])
    } else {
      flat.push([2])
      flat.push([4])
      flat.push([ ])
    }
  }
  grid(
    columns: (auto, ..(1fr,) * 11),
    gutter: .25em,
    align: center,
    inset: .25em,

    [training set],
    ..range(8).map(i => grid.cell(
      fill: colors-l.darkblue.lighten(60%),
      [#(i + 1)],
    )),
    grid.cell(colspan: 3)[never drawn],
    ..flat,
  )
}

For any training point, the trees that left it out are its _out-of-bag (OOB)_ trees.
The model predicts that point using only those trees, then compares the prediction
with the point's known label. The OOB score summarizes how well these predictions
perform across the training set.
So OOB gives an estimate of performance without using a separate validation set.

#todo[W12B S16 OOB Score]

== Random forests

Idea: hide the best feature, let each split only see a random subset of the
features, so the trees and thus their errors differ.

With bagging all 20 trees start with all features, so their errors are
correlated.
With random forest every split chooses from a *random subset of features*
(```py max_features```).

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

#context exbox(breakable: true)[
  // #todo[E12C X7]
  #let ax = (1, 2, 4, 6, 7)
  #let ay = (5, 2, 8, 9, 7.5)
  #let bx = (3, 5, 5.5, 8.5, 9)
  #let by = (4, 2, 6, 8, 3)
  #let shapes = (is-a, xs, ys, ws, ms) => (
    xs
      .zip(ys, ws, ms)
      .map(((x, y, w, m)) => (
        lq.place(
          x,
          y - .75 - w / 15,
          text(.75em)[#w],
        ),
        lq.place(
          x,
          y,
          polygon.regular(
            vertices: if is-a { 3 } else { 4 },
            size: .5em + 1em * w / 5,
            stroke: if m { colors.red + 2pt } else {
              if is-a { colors.darkblue } else { colors.purple }
            },
            fill: if is-a { colors.darkblue } else { colors.purple },
          ),
        ),
      ))
      .join()
  )
  #let abdiag = (aw, am, bw, bm, ..args) => diagram2dbx(
    xaxis: (lim: (0, 10), ticks: (0, 5, 10), label: $x_1$),
    yaxis: (lim: (0, 10), ticks: (0, 5, 10), label: $x_2$),

    height: if is-cs.get() { 1.5cm } else { 4.25cm },
    width: if is-cs.get() { 1.5cm } else { 4.25cm },
    ..shapes(true, ax, ay, aw, am),
    ..shapes(false, bx, by, bw, bm),
    ..args,
  )
  #let fst = (
    lq.line((2.5, 0), (2.5, 10)),
    lq.fill-between(
      (0, 2.5),
      (0, 0),
      y2: (10, 10),
      fill: colors-l.darkblue.transparentize(70%),
    ),
    lq.fill-between(
      (2.5, 10),
      (0, 0),
      y2: (10, 10),
      fill: colors-l.purple.transparentize(70%),
    ),
    lq.place(2.5, -.5, text(.75em)[*$2.5$*]),
  )
  #let snd = (
    lq.line((0, 6.5), (10, 6.5)),
    lq.fill-between(
      (0, 10),
      (6.5, 6.5),
      y2: (10, 10),
      fill: colors-l.darkblue.transparentize(70%),
    ),
    lq.fill-between(
      (0, 10),
      (6.5, 6.5),
      y2: (0, 0),
      fill: colors-l.purple.transparentize(70%),
    ),
    lq.place(-.7, 6.5, text(.75em)[*$6.5$*]),
  )
  #let trd = (
    lq.line((7.75, 0), (7.75, 10)),
    lq.fill-between(
      (0, 7.75),
      (0, 0),
      y2: (10, 10),
      fill: colors-l.darkblue.transparentize(70%),
    ),
    lq.fill-between(
      (7.75, 10),
      (0, 0),
      y2: (10, 10),
      fill: colors-l.purple.transparentize(70%),
    ),
    lq.place(7.75, -.5, text(.75em)[*$7.75$*]),
  )
  #grid(
    columns: (1fr, 1fr, 1fr),

    grid.cell(colspan: 3, align: center)[*Round 1*],
    [*1 Start with equal weights*],
    [*2 Train the first stump*],
    [*3 Increase weights of errors*],

    abdiag(
      (1, 1, 1, 1, 1),
      (false, false, false, false, false),
      (1, 1, 1, 1, 1),
      (false, false, false, false, false),
    ),
    abdiag(
      (1, 1, 1, 1, 1),
      (false, false, true, true, true),
      (1, 1, 1, 1, 1),
      (false, false, false, false, false),
      ..fst,
    ),
    abdiag(
      (1, 1, 2.33, 2.33, 2.33),
      (false, false, true, true, true),
      (1, 1, 1, 1, 1),
      (false, false, false, false, false),
      ..fst,
    ),

    [
      All observations have weight 1.
      Total weight = 10.
    ],
    $
      c = cases(
        td("Triangle") space & "if" x_1 < 2.5,
        tp("Square") & "else",
      )
    $,
    [
      Weighted accuracy: $7/10 = 0.70$ \
      Wrong pts: $1 dot 0.70/0.30 approx 2.33$ \
      Other seven points: weight 1.
    ],
    grid.hline(),
    grid.cell(colspan: 3, align: center)[\ *Round 2*],

    [*1 Keep the current weights*],
    [*2 Train the second stump*],
    [*3 Increase weights of errors*],

    abdiag(
      (1, 1, 2.33, 2.33, 2.33),
      (false, false, false, false, false),
      (1, 1, 1, 1, 1),
      (false, false, false, false, false),
    ),
    abdiag(
      (1, 1, 2.33, 2.33, 2.33),
      (true, true, false, false, false),
      (1, 1, 1, 1, 1),
      (false, false, false, true, false),
      ..snd,
    ),
    abdiag(
      (3.67, 3.67, 2.33, 2.33, 2.33),
      (true, true, false, false, false),
      (1, 1, 1, 3.67, 1),
      (false, false, false, true, false),
      ..snd,
    ),

    [
      3 triangles: weight 2.33 each. \
      Other 7 points: weight 1. \
      Total weight = 14.
    ],
    $
      c = cases(
        td("Triangle") space & "if" x_2 > 6.5,
        tp("Square") & "else",
      )
    $,
    [
      Weighted accuracy: $11/14 approx 0.79$ \
      Wrong pts: $1 dot 11/3 approx 3.67$ \
      Other points keep their weights.
    ],
    grid.hline(),
    grid.cell(colspan: 3, align: center)[\ *Round 3*],

    [*1 Keep the current weights*],
    [*2 Train the third stump*],
    [*3 Update if continuing*],

    abdiag(
      (3.67, 3.67, 2.33, 2.33, 2.33),
      (false, false, false, false, false),
      (1, 1, 1, 3.67, 1),
      (false, false, false, false, false),
    ),
    abdiag(
      (3.67, 3.67, 2.33, 2.33, 2.33),
      (false, false, false, false, false),
      (1, 1, 1, 3.67, 1),
      (true, true, true, false, false),
      ..trd,
    ),
    abdiag(
      (3.67, 3.67, 2.33, 2.33, 2.33),
      (false, false, false, false, false),
      (6.33, 6.33, 6.33, 3.67, 1),
      (false, false, false, false, false),
      ..trd,
    ),

    [
      Keep the weights from round 2. \
      Total instance weight = 22. \
      No instance weight is reset.
    ],
    $
      c = cases(
        td("Triangle") space & "if" x_1 < 7.75,
        tp("Square") & "else",
      )
    $,
    [
      Weighted accuracy: $19/22 approx 0.86$ \
      Wrong pts: $1 dot 19/3 approx 6.33$ \
      Other points keep their weights.
    ],
  )
]

=== Predictor weights

Each stump gets one predictor weight: its voting strength in the ensemble.
In our binary example:
$ v_t = ln("acc"_t/(1 - "acc"_t)) $

Here, $"acc"_t$ is the stump's weighted training accuracy, using that round's instance weights.

#table(
  columns: (1fr, 2fr, 2fr),
  [stump], [weighted accuracy], [predictor weight $v_t$],
  $1$, $7/10 = 0.70$, $ln(7/3) approx 0.85$,
  $2$, $11/14 approx 0.79$, $ln(11/3) approx 1.30$,
  $3$, $19/22 approx 0.86$, $ln(19/3) approx 1.85$,
)
Higher weighted accuracy gives a larger voting weight.

_Instance weights_ affect *training*. _Predictor weights_ determine the *final
vote*.

#todo[W12B S25..27]
#{
  let a = lq.linspace(0.02, 0.98, num: 100)
  let v = a.map(x => calc.ln(x / (1 - x)))
  let ax = (70, 80, 90).map(x => a.at(x))
  let ay = (70, 80, 90).map(x => v.at(x))
  diagram2dbx(
    width: 14em,
    height: 10em,
    xaxis: (label: $"acc"_t$, ticks: (0, 0.5, 1), subticks: none),
    yaxis: (label: $v_t$, ticks: (-2, 0, 2), subticks: none),

    lq.plot(a, v, mark: none),

    lq.scatter(ax, ay, size: 1em, color: colors.green),
    lq.scatter((0.5,), (0,), size: 1em, color: colors.darkblue),
    lq.scatter((0.3,), (calc.ln(0.3 / 0.7),), size: 1em, color: colors.red),
  )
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

#context no-cs[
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
]

= Neural Networks

#todo[W13 recap S1..13]

*BRO WDYM ALL MY WORK THAT I DIDN'T COMMIT HAS BEEN DELETED*

#let (
  bnode,
  nbn,
) = bn-abbrevs
#let cnode = node.with(
  height: 1em,
  width: 1em,
  shape: fletcher.shapes.circle,
  inset: 0pt,
)

== Neurons

The brain contains about 86 billion _neurons_, each with the input from up to
10000 others through _synapses_. When the summed input passes a threshold, the
cell fires a _spike_. Learning makes synapses stronger or weaker.

=== Artificial neurons: simple computational units

#grid(
  columns: (2fr, 1fr),
  [
    + Multiply each input $x_i$ by its weight $w_i$.
    + Add the weighted inputs and the bias $b$ to obtain $z$.
    + Apply an activation function $g$ to obtain the output.
  ],
  $
    z = & b + sum_(i=1)^d w_i x_i
  $,
)

#align(center, diagram(
  spacing: (10em, 1em),

  node(
    enclose: ((1, 1), (2, 1)),
    inset: 1.5em,
    shape: fletcher.shapes.ellipse,
    stroke: colors.green,
  ),
  nbn((1.5, 2), box(width: 10em, tg[neuron])),

  cnode((0, 0), $1$),
  edge(<s>, "-|>", label: $b$, label-pos: .2),
  cnode((0, 1), $x_1$),
  edge(<s>, "-|>", label: $w_1$, label-pos: .2),
  cnode((0, 2), $x_2$),
  edge(<s>, "-|>", label: $w_2$, label-pos: .2),
  cnode((1, 1), $Sigma$, name: <s>),
  edge("-|>", label: $z$),
  cnode((2, 1), $g$, name: <g>),
  edge(<g>, (3, 1), "-|>", label: $h=g(z)$),
  node((3, 1), stroke: none, "output"),

  nbn((0, 3), box(width: 10em)[inputs]),
  nbn((1, 3), box(width: 10em)[weighted sum +\ bias term]),
  nbn((1.5, 0), box(width: 10em)[pre-activation]),
  nbn((2, 3), box(width: 10em)[activation function]),
  nbn((2.5, 0), box(width: 10em)[activation]),
))

=== Threshold logic unit and perceptron

A _threshold logic unit_ (TLU) uses a step
activation: output $1$ if $z >= 0$, otherwise $0$. Its
decision boundary $z= 0$ is linear.

#let step = (s: 8pt, ..args) => curve(
  curve.move((0pt, s * .75)),
  curve.line((s / 2, s * .75)),
  curve.line((s / 2, 0pt)),
  curve.line((s, 0pt)),
  ..args,
)
#let relu = (s: 8pt, ..args) => curve(
  curve.move((0pt, s * .75)),
  curve.line((s / 2, s * .75)),
  curve.line((s, 0pt)),
  ..args,
)
#let sigm = (s: 8pt, ..args) => curve(
  curve.move((0pt, s)),
  curve.cubic((3 * s / 4, s), (s / 4, 0pt), (s, 0pt)),
  ..args,
)
#let ident = (s: 8pt, ..args) => curve(
  curve.move((0pt, s)),
  curve.line((s, 0pt)),
  ..args,
)

#align(center, diagram(
  spacing: (10em, 1em),

  cnode((0, 0), $1$),
  edge(<s>, "-|>", label: $b$, label-pos: .2),
  cnode((0, 1), $x_1$),
  edge(<s>, "-|>", label: $w_1$, label-pos: .2),
  cnode((0, 2), $x_2$),
  edge(<s>, "-|>", label: $w_2$, label-pos: .2),
  cnode((1, 1), $Sigma$, name: <s>),
  edge("-|>"),
  cnode((1.5, 1), step(), name: <g>),
  edge("-|>"),
  node((2, 1), stroke: none, [$0$ or $1$]),
  node((2.5, 1), stroke: none, height: 2em, diagram2dbx(
    title: $"step"(z)$,
    width: 5em,
    height: 4em,
    xaxis: (subticks: none, ticks: (0,)),
    yaxis: (subticks: none, ticks: (0, 1), lim: (-.1, 1.1)),
    lq.plot((-1, 0, 0, 1), (0, 0, 1, 1)),
  )),
))

A _binary perceptron_ learns the weights and bias
of a threshold unit. The figure shows a layer of
three threshold units, each with its own
parameters.

#align(center, diagram(
  spacing: (2em, 1em),

  cnode((-1, 0), $1$),
  edge(<s1>, "-|>", stroke: colors.green),
  edge(<s2>, "-|>", stroke: colors.darkblue),
  edge(<s3>, "-|>", stroke: colors.purple),
  cnode((-1, 1), $x_1$),
  edge(<s1>, "-|>", stroke: colors.green),
  edge(<s2>, "-|>", stroke: colors.darkblue),
  edge(<s3>, "-|>", stroke: colors.purple),
  cnode((-1, 2), $x_2$),
  edge(<s1>, "-|>", stroke: colors.green),
  edge(<s2>, "-|>", stroke: colors.darkblue),
  edge(<s3>, "-|>", stroke: colors.purple),

  cnode((1, 0), $Sigma$, name: <s1>, stroke: colors.green),
  edge("-|>", stroke: colors.green),
  cnode((2, 0), step(stroke: colors.green), stroke: colors.green),
  edge("-|>", stroke: colors.green),
  node((3, 0), stroke: none, [output $1$]),

  cnode((1, 1), $Sigma$, name: <s2>, stroke: colors.darkblue),
  edge("-|>", stroke: colors.darkblue),
  cnode((2, 1), step(stroke: colors.darkblue), stroke: colors.darkblue),
  edge("-|>", stroke: colors.darkblue),
  node((3, 1), stroke: none, [output $2$]),

  cnode((1, 2), $Sigma$, name: <s3>, stroke: colors.purple),
  edge("-|>", stroke: colors.purple),
  cnode((2, 2), step(stroke: colors.purple), stroke: colors.purple),
  edge("-|>", stroke: colors.purple),
  node((3, 2), stroke: none, [output $3$]),
))

=== XOR Problem

The XOR problem shows that a single-layer perceptron cannot classify inputs
correctly when the output is $1$ for different bits and $0$ for matching bits.
A neural network with a hidden layer and a nonlinear activation function can learn this pattern.

Given inputs $x_1, x_2 in {0,1}$ and weights $w_1 = w_2 = 1$, if we have $b =
-1.5$ then our $z = x_1 + x_2 - 1.5$. This results in an "AND" operation. If we
change the bias to $b=-0.5$, the results change to reflect an "OR" operation via
$z = x_1 + x_2 - 0.5$.

Both gates are _linearly separable_: one straight line separates the $0$s from the
$1$s.

With XOR no single line separates the classes, it is *not* linearly
separable.
No choice of $b, w_1, w_2$ lets one TLU classify all four correctly
using these inputs.
That means we need to combine several threshold units.

#align(center, diagram(
  spacing: (2em, 1em),

  cnode((-1, 0), $x_1$),
  edge(<s1>, "-|>", stroke: colors.green, label: $tg(1)$, label-pos: .3),
  edge(<s3>, "-|>", stroke: colors.purple, label: $tp(-1)$, label-pos: .3),
  cnode((-1, 2), $x_2$),
  edge(<s1>, "-|>", stroke: colors.green, label: $tg(1)$, label-pos: .3),
  edge(<s3>, "-|>", stroke: colors.purple, label: $tp(-1)$, label-pos: .3),

  cnode((1, 0), $h_1$, name: <s1>, stroke: colors.green),
  edge((2, 1), "-|>", stroke: colors.green),

  cnode((1, 2), $h_2$, name: <s3>, stroke: colors.purple),
  edge((2, 1), "-|>", stroke: colors.purple),

  cnode((2, 1), $hat(y)$, stroke: colors.darkblue),
  edge("-|>", stroke: colors.darkblue),
  node((3, 1), stroke: none, [output]),

  nbn((-1, 3), box(width: 10em)[input]),
  nbn((1, 3), box(width: 10em)[hidden layer]),
  nbn((1, -.75), box(width: 10em)[$tg(b = -0.5)$]),
  nbn((1, 2.5), box(width: 10em)[$tp(b = 1.5)$]),
  node((4, 1), stroke: none, [$td(hat(y) = "step"(tg(h_1) + tp(h_2) - 1.5))$]),
))


#let xdiag = (..args) => context diagram2dbx(
  xaxis: (lim: (-.5, 1.5), ticks: (0, 1), label: $x_1$),
  yaxis: (lim: (-.5, 1.5), ticks: (0, 1), label: $x_2$),
  width: if is-cs.get() { 1.5cm } else { 3cm },
  height: if is-cs.get() { 1.5cm } else { 3cm },
  ..args,
)
#grid(
  columns: (1fr, 1fr, 1fr),
  align: center,
  xdiag(
    title: [AND: $b=-1.5$],
    lq.fill-between(
      (0, 1.5),
      (1.5, 0),
      y2: (2, 2),
      fill: colors-l.darkblue.transparentize(50%),
    ),
    lq.line((0, 1.5), (1.5, 0), stroke: colors.darkblue + 2pt),
    lq.scatter(
      (0, 0, 1, 1),
      (0, 1, 0, 1),
      size: 1em,
      color: (..(colors.comment,) * 3, colors.darkblue),
    ),
  ),
  xdiag(
    title: [OR: $b=-0.5$],
    lq.fill-between(
      (-0.5, 1.5),
      (1, -1),
      y2: (2, 2),
      fill: colors-l.darkblue.transparentize(50%),
    ),
    lq.line((-0.5, 1), (1, -0.5), stroke: colors.darkblue + 2pt),
    lq.scatter(
      (0, 0, 1, 1),
      (0, 1, 0, 1),
      size: 1em,
      color: (colors.comment, ..(colors.darkblue,) * 3),
    ),
  ),
  xdiag(
    title: [XOR],
    lq.fill-between(
      (-0.5, 1.5),
      (1, -1),
      y2: (2, 0),
      fill: colors-l.darkblue.transparentize(50%),
    ),
    lq.line((0, 1.5), (1.5, 0), stroke: colors.purple + 2pt),
    lq.line((-0.5, 1), (1, -0.5), stroke: colors.green + 2pt),
    lq.scatter(
      (0, 0, 1, 1),
      (0, 1, 0, 1),
      size: 1em,
      color: (colors.comment, ..(colors.darkblue,) * 2, colors.comment),
    ),
  ),

  table(
    columns: 4,
    $x_1$, $x_2$, [sum $z$], [output],
    $0$, $0$, $−1.5$, $0$,
    $0$, $1$, $−0.5$, $0$,
    $1$, $0$, $−0.5$, $0$,
    $1$, $1$, $0.5$, $td(1)$,
  ),
  table(
    columns: 4,
    $x_1$, $x_2$, [sum $z$], [output],
    $0$, $0$, $−0.5$, $0$,
    $0$, $1$, $0.5$, $td(1)$,
    $1$, $0$, $0.5$, $td(1)$,
    $1$, $1$, $0.5$, $td(1)$,
  ),
  table(
    columns: 5,
    $x_1$, $x_2$, $tg(h_1)$, $tp(h_2)$, [output],
    $0$, $0$, $0$, $tp(1)$, $0$,
    $0$, $1$, $tg(1)$, $tp(1)$, $td(1)$,
    $1$, $0$, $tg(1)$, $tp(1)$, $td(1)$,
    $1$, $1$, $tg(1)$, $0$, $0$,
  ),
)

== Multilayer perceptron (MLP)

An MLP is comprised of an input layer, one or more hidden
layers, and an output layer.
Each hidden or output unit has its own
weights and bias term (one color per
unit).
/ Fully connected: every unit gets every output of the layer before.
/ Feed-forward: information flows from the input to the output only.

#align(center, diagram(
  spacing: (8em, 1em),

  cnode((0, 0), $x_1$),
  edge(<s1>, "-|>", stroke: colors.green),
  edge(<s2>, "-|>", stroke: colors.darkblue),
  cnode((0, 1), $x_2$),
  edge(<s1>, "-|>", stroke: colors.green),
  edge(<s2>, "-|>", stroke: colors.darkblue),
  cnode((0, 2), $x_3$),
  edge(<s1>, "-|>", stroke: colors.green),
  edge(<s2>, "-|>", stroke: colors.darkblue),

  cnode((1, 0.5), $$, name: <s1>, stroke: colors.green),
  edge("-|>", stroke: colors.purple),
  cnode((2, 1), $hat(y)$, stroke: colors.purple),

  cnode((1, 1.5), $$, name: <s2>, stroke: colors.darkblue),
  edge((2, 1), "-|>", stroke: colors.purple),

  nbn((0, 3), box(width: 10em)[*input layer*\ the features]),
  nbn((1, 3), box(width: 10em)[*hidden layer*\ own weights per unit]),
  nbn((2, 3), box(width: 10em)[*output layer*\ the prediction]),
))

A _deep_ neural network contains many hidden layers.
The features are learned from data via training the network.

#exbox(
  title: [Facial recognition],
  [Early layers react to light and dark pixels,
    then to edges. Later layers can combine edges into
    facial parts, e.g., eyes, nose etc. and
    features useful for recognition. Last layer
    might combine them into a face.],
)

=== Activation functions

#context grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  align: center,
  ..(
    ("step", x => if x < 0 { 0 } else { 1 }),
    ("sigmoid", sigmoid),
    ("tanh", calc.tanh),
    ("ReLU", x => calc.max(0, x)),
  ).map(((n, f)) => {
    let xs = lq.linspace(-4, 4)
    diagram2dbx(
      width: if is-cs.get() { 1.5cm } else { 3.5cm },
      height: if is-cs.get() { 1cm } else { 2cm },
      xaxis: (ticks: (-4, 0, 4)),
      yaxis: (ticks: auto),
      title: n,
      lq.plot(xs, xs.map(f), mark: none),
    )
  })
)
/ sigmoid: $sigma(z) = 1\/(1 + e^(-1))$: output in $(0, 1)$, used for binary class probabilities at the output
/ tanh: output in $(−1, 1)$, centered at $0$
/ ReLU: $"ReLU"(z) = max(0, z)$, a common choice for hidden layers

#notbox(title: [
  What does an MLP compute if every
  activation is the identity $g(z) = z$?
])[
  A linear function of a linear function is linear: the layers
  collapse to one model $b+w^top x$, which cannot solve XOR.
  The nonlinear activation lets hidden layers build new
  features.
]

=== Forward pass in matrix form

Layer $l$ has $n_l$ units and gets $h^(l-1)$ as input, starting with $h^((0)) = x$:
$
   z^((l)) = & W^((l)) h^((l-1)) + b^((l)) \
   h^((l)) = & g_l (z^((l))) \
  W^((l)) in & RR^(n_l times n_(l-1)) \
  b^((l)) in & RR^(n_l) \
$

$g_l$ is the layer's activation.

Output $hat(y)$ (prediction) is $h^((L))$ of the last layer $L$.

$w_(j,k)^((l))$ are the weights from unit $k$ of layer $l-1$ to unit $j$ of layer $l$.

#let colors = (..colors, comment: colors.comment.darken(20%))
#let comment = text.with(colors.comment)

// First layer: row $j$ contains neuron $j$'s weights.
// $
//   z_j^((1)) = underbrace(
//     w_(j,1)^((1)) x_1 + ... + w_(j,d)^((1)) x_d, "row" j "of"
//     W^((1)) "times" x
//   ) + b_j^((1))
// $

#{
  let cnode = cnode.with(width: 1.5em, height: 1.5em)
  table(
    columns: (1fr, 1fr),
    [First layer $l=1$], [Second layer $l=2$],
    [$d$ input features $-> n_1$ units; $h^((0)) = x$],
    [Layer 1's $n_1$ outputs $-> n_1$ units],

    align(center, diagram(
      spacing: (6em, 1em),
      cnode((0, 0), $x_1$),
      edge((1, 1), "-|>", stroke: colors.comment),
      edge((1, 3), "-|>", stroke: colors.comment),
      edge((1, 0), "-|>", label: $w_(1,1)^((1))$, label-pos: .3),
      cnode((0, 1), $x_2$),
      edge((1, 1), "-|>", stroke: colors.comment),
      edge((1, 3), "-|>", stroke: colors.comment),
      edge((1, 0), "-|>", label: $w_(1,2)^((1))$, label-pos: .3),
      nbn((0, 2), $dots.v$),
      cnode((0, 3), $x_d$),
      edge((1, 1), "-|>", stroke: colors.comment),
      edge((1, 3), "-|>", stroke: colors.comment),
      edge((1, 0), "-|>", label: $w_(1,d)^((1))$, label-pos: .3),

      cnode((1, 0), $1$),
      edge((2, 0), "-|>", label: $b_1^((1))$),
      cnode((1, 1), $comment(2)$, stroke: colors.comment),
      edge((2, 1), "-|>", label: $comment(b_2^((1)))$, stroke: colors.comment),
      nbn((1, 2), $comment(dots.v)$),
      cnode((1, 3), $comment(n_1)$, stroke: colors.comment),
      edge(
        (2, 3),
        "-|>",
        label: $comment(b_(n_1)^((1)))$,
        stroke: colors.comment,
      ),

      nbn((2, 0), $h_1^((1))$),
      nbn((2, 1), $comment(h_2^((1)))$),
      nbn((2, 2), $comment(dots.v)$),
      nbn((2, 3), $comment(h_(n_1)^((1)))$),

      nbn((0, 4), box(width: 6em)[$d$ features]),
      nbn((1, 4), box(width: 6em)[$n_1$ units]),
    )),
    align(center, diagram(
      spacing: (6em, 1em),
      cnode((0, 0), $h_1^((1))$),
      edge((1, 1), "-|>", stroke: colors.comment),
      edge((1, 3), "-|>", stroke: colors.comment),
      edge((1, 0), "-|>", label: $w_(1,1)^((2))$, label-pos: .3),
      cnode((0, 1), $h_2^((1))$),
      edge((1, 1), "-|>", stroke: colors.comment),
      edge((1, 3), "-|>", stroke: colors.comment),
      edge((1, 0), "-|>", label: $w_(1,2)^((2))$, label-pos: .3),
      nbn((0, 2), $dots.v$),
      cnode((0, 3), $h_(n_1)^((1))$),
      edge((1, 1), "-|>", stroke: colors.comment),
      edge((1, 3), "-|>", stroke: colors.comment),
      edge((1, 0), "-|>", label: $w_(1,n_1)^((2))$, label-pos: .3),

      cnode((1, 0), $1$),
      edge((2, 0), "-|>", label: $b_1^((2))$),
      cnode((1, 1), $comment(2)$, stroke: colors.comment),
      edge((2, 1), "-|>", label: $comment(b_2^((2)))$, stroke: colors.comment),
      nbn((1, 2), $comment(dots.v)$),
      cnode((1, 3), $comment(n_2)$, stroke: colors.comment),
      edge(
        (2, 3),
        "-|>",
        label: $comment(b_(n_2)^((2)))$,
        stroke: colors.comment,
      ),

      nbn((2, 0), $h_1^((2))$),
      nbn((2, 1), $comment(h_2^((2)))$),
      nbn((2, 2), $comment(dots.v)$),
      nbn((2, 3), $comment(h_(n_2)^((2)))$),

      nbn((0, 4), box(width: 6em)[$n_1$ outputs]),
      nbn((1, 4), box(width: 6em)[$n_2$ units]),
    )),

    $
      vec(z_1^((1)), comment(dots.v), comment(z_(n_1)^((1)))) = & mat(
        w_(1,1)^((1)), dots, w_(1,d)^((1));
        comment(dots.v), comment(dots.down), comment(dots.v);
        comment(w_(n_1,1)^((1))), comment(dots), comment(w_(n_1,d)^((1)));
      )
      &&dot vec(
        x_1,
        comment(dots.v), comment(x_d),
      )
      &&+ vec(
        b_1^((1)),
        comment(dots.v), comment(b_(n_1)^((1))),
      ) \
      = & W^((1)) &&dot x &&+ b^((1)) \
      z_1^((1)) = & w_(1,1)^((1)) x_1 + ... + w_(1,d)^((1)) &&x_d &&+ b_1^((1)) \
      h^((1)) = & g_1 (z^((1)))
    $,
    $
      vec(
        z_1^((2)),
        comment(dots.v), comment(z_(n_2)^((2))),
      ) = & mat(
        w_(1,1)^((2)), dots, w_(1,n_1)^((2));
        comment(dots.v), comment(dots.down), comment(dots.v), ;
        comment(w_(n_2,1)^((2))), comment(dots),
        comment(w_(n_2,n_1)^((2))), ;
      ) && dot vec(
        h_1^((1)),
        comment(dots.v), comment(h_(n_1)^((1))),
      ) && + vec(
        b_1^((2)),
        comment(dots.v), comment(b_(n_2)^((2))),
      ) \
      = & W^((2)) && dot h^((1)) && + b^((2)) \
      z_1^((2)) = & w_(1,1)^((2)) h_1^((1)) + ... + w_(1,n_1)^((2)) && h_(n_1)^((1)) && + b_1^((2)) \
      h^((2)) = & g_2 (z^((2)))
    $,
  )
}

/ Layer $l$:
  $
        && vec(
             comment(z_1^((l))),
             comment(dots.v),
             z_j^((l)),
             comment(dots.v), comment(z_(n_l)^((l))),
           ) =       & mat(
                         comment(w_(1,1)^((l))), comment(dots), comment(w_(1,n_(l-1))^((l))), ;
                         comment(dots.v), comment(dots.down), comment(dots.v), ;
                         w_(j,1)^((l)), dots, w_(j,n_(l-1))^((l));
                         comment(dots.v), comment(dots.down), comment(dots.v), ;
                         comment(w_(n_l,1)^((l))), comment(dots),
                         comment(w_(n_l,n_(l-1))^((l))), ;
                       )       && dot vec(
                                    comment(h_1^((l-1))),
                                    comment(dots.v),
                                    h_j^((l-1)),
                                    comment(dots.v), comment(h_(n_(l-1))^((l-1))),
                                  )             && + vec(
                                                     comment(b_1^((l))),
                                                     comment(dots.v),
                                                     b_j^((l)),
                                                     comment(dots.v), comment(b_(n_l)^((l))),
                                                   ) \
    <=> && z^((l)) = & W^((l)) && dot h^((l-1)) && + b^((l)) \
  $
  $n_(l−1)$ inputs $-> n_l$ neurons. For any neuron $j$:
  $ z_j^((l)) = sum_(k=1)^(n_(l-1)) w_(j,k)^((l)) h_k^((l-1)) + b_j^((l)) $ For an elementwise activation, such as ReLU: $ h_j^((l)) = g_l (z_j^((l))), quad j in {1, 2, ..., n_l} $
/ Last layer $l = L$: Layer supplies $n_(L-1)$ values, the output layer has
  $n_L$ units.
  $ z_j^((L)) = sum_(k=1)^(n_(l-1)) w_(j,k)^((L)) h_k^((L-1)) + b_j^((L)) $ It provides us with the prediction: $ hat(y) = h^((L)) = g_L (z^((L))) $
  #{
    let cnode = cnode.with(width: 2em, height: 2em)

    align(center, diagram(
      spacing: (6em, 1em),
      cnode((0, 0), $h_1^((L-1))$),
      edge((1, 1), "-|>"),
      edge((1, 3), "-|>"),
      edge((1, 0), "-|>", label: $ w_(1,1)^((L)) $, label-pos: .3),
      cnode((0, 1), $h_2^((L-1))$),
      edge((1, 1), "-|>"),
      edge((1, 3), "-|>"),
      edge((1, 0), "-|>", label: $ w_(1,2)^((L)) $, label-pos: .3),
      nbn((0, 2), $dots.v$),
      cnode((0, 3), $h_(n_(L-1))^((L-1))$),
      edge((1, 1), "-|>"),
      edge((1, 3), "-|>"),
      edge((1, 0), "-|>", label: $ w_(1,n_(L-1))^((L)) $, label-pos: .3),

      cnode((1, 0), $1$),
      edge((2, 0), "-|>", label: $b_1^((L))$),
      cnode((1, 1), $2$),
      edge((2, 1), "-|>", label: $b_2^((L))$),
      nbn((1, 2), $dots.v$),
      cnode((1, 3), $n_L$),
      edge((2, 3), "-|>", label: $b_(n_L)^((L))$),

      nbn((2, 0), $hat(y)_1$),
      nbn((2, 1), $hat(y)_2$),
      nbn((2, 2), $dots.v$),
      nbn((2, 3), $hat(y)_(n_L)$),

      nbn((0, 4), box(width: 6em)[$n_(L-1)$ outputs]),
      nbn((1, 4), box(width: 6em)[$n_L$ units]),
    ))
  }

#exbox(title: "Forward pass by hand", [
  Given an MLP of shape $2 -> 2 "(ReLU)" -> 1 "(identity)"$ and the input $x =
  vec(2, 1)$:

  #grid(
    columns: (3fr, 2fr),
    [
      $
        W^((1)) = & mat(1, -3; 0.5, 2) && b^((1)) = vec(0, -1) \
        W^((2)) = & mat(2, 1)          && b^((2)) = -1 \
      $
      We can compute the two hidden outputs $h^((1))$ and the result $hat(y)$ by hand:
      $
        z^((1)) = & mat(1, -3; 0.5, 2) vec(2, 1) + && (0,-1) = vec(-1, 2) \
        h^((1)) = & "ReLU"(z^((1))) = vec(0, 2) \
         hat(y) = & mat(2, 1) vec(0, 2) - 1 = 1
      $

    ],
    [#diagram(
        spacing: (2em, 1em),

        cnode((-1, 0), $x_1$),
        edge(<s1>, "-|>", label: $1$, label-pos: .3),
        edge(<s3>, "-|>", label: $0.5$, label-pos: .3),
        cnode((-1, 2), $x_2$),
        edge(<s1>, "-|>", label: $-3$, label-pos: .3),
        edge(<s3>, "-|>", label: $2$, label-pos: .3),

        cnode((1, 0), $h_1$, name: <s1>),
        edge((2, 1), "-|>"),

        cnode((1, 2), $h_2$, name: <s3>),
        edge((2, 1), "-|>"),

        cnode((2, 1), $hat(y)$),
        edge("-|>"),
        node((3, 1), stroke: none, [output]),

        nbn((-1, 3.5), box(width: 10em)[input]),
        nbn((1, 3.5), box(width: 10em)[ReLU]),
        nbn((1, -1), box(width: 10em)[$b = 0$]),
        nbn((1, 2.75), box(width: 10em)[$b = -1$]),
        nbn((2, 0.25), box(width: 10em)[$b = -1$]),
      )

      Unit 1 outputs zero; unit 2 outputs 2. The output neuron combines
      these values and adds its bias.
    ],
  )
])

=== Counting parameters

A fully connected layer with $n_(l-1)$ inputs and $n_l$ units has $n_(l-1) dot
n_l$ weights and $n_l$ bias terms.

#exbox(title: [$4 -> 5 -> 7 -> 3$], grid(
  columns: (1fr, 1fr),
  [
    The network $4 -> 5 -> 7 -> 3$ has
    $
        & (4 dot 5 + 5) + (5 dot 7 + 7) + (7 dot 3 + 3) \
      = & 25 + 42 + 24 \
      = & 91
    $
    trainable parameters.
  ],
  {
    let cnode = cnode.with(width: .75em, height: .75em)
    diagram(
      spacing: (4em, .5em),
      ..range(4)
        .map(i => (cnode((0, i + 1.5)), ..range(5).map(i => edge((1, i + 1)))))
        .join(),
      ..range(5)
        .map(i => (cnode((1, i + 1)), ..range(7).map(i => edge((2, i)))))
        .join(),
      ..range(7)
        .map(i => (cnode((2, i)), ..range(3).map(i => edge((3, i + 2)))))
        .join(),
      ..range(3).map(i => cnode((3, i + 2))),

      nbn((0.5, -1), $25$),
      nbn((1.5, -1), $42$),
      nbn((2.5, -1), $24$),

      nbn((0, 7), box(width: 8em)[input]),
      nbn((1, 7), box(width: 8em)[hidden 1]),
      nbn((2, 7), box(width: 8em)[hidden 2]),
      nbn((3, 7), box(width: 8em)[output]),
    )
  },
))

=== Universal approximation theorem

An MLP with one hidden layer of sigmoid units and a linear output can approximate any continuous
function on a closed, bounded input region as closely as we want, given enough
units.

Intuition: steep sigmoids are smoothed steps; their weighted sum approximates a
curve.

Larger networks can fit more complex patterns, but may overfit. Use cross-validation to choose the
network size.


#todo[W13 S41,42]
#todo[W13A S41 diagrams]
#todo[W13A S42 diagrams]

#let stdiag = (..args) => diagram(
  spacing: (4em, 1em),

  ..range(2)
    .map(i => (cnode((0, i + 1.5), $x_#i$), ..range(5).map(i => edge((1, i)))))
    .join(),
  ..range(5)
    .map(i => (cnode((1, i), relu()), ..range(4).map(i => edge((2, i + .5)))))
    .join(),
  ..range(4).map(i => cnode((2, i + .5), relu())),

  nbn((0, 5), box(width: 8em)[2 inputs]),
  nbn((1, 5), box(width: 8em)[5 ReLU]),
  nbn((2, 5), box(width: 8em)[4 ReLU]),

  ..args,
)

== Applications

=== Binary classification

One sigmoid output -- one probability $hat(p) = P(y=1|x)$

#context grid(
  columns: if is-cs.get() { 1 } else { (1fr, 9cm) },
  [
    Task: is the flower setosa? Class 1 = setosa; class 0 = not setosa.
    Example input: sepal length 6.0 cm, petal width 1.5 cm.
    Output score: $z = - 2.94$

    $
      hat(p) = sigma(z) = 1/(1+e^(2.94)) approx 0.05 =>^(tau = 0.5) "not setosa"
    $
    #align(center, diagram2dbx(
      height: 2cm,
      width: 4cm,
      yaxis: (
        ticks: ("setosa", "not setosa").enumerate(),
      ),
      xaxis: (ticks: (0, 0.5, 1), lim: (0, 1)),
      lq.hbar(
        (0.05, 0.95),
        (0, 1),
        width: .5,
        fill: (colors.darkblue, colors.purple),
      ),
    ))
  ],
  align(center, stdiag(
    ..range(4).map(i => edge((2, i + .5), (3, 2))),
    cnode((3, 2), sigm()),
    edge((3, 2), (4, 2), "-|>", label: $hat(p)$),
    nbn((3, 5), box(width: 8em)[1 sigmoid]),
  )),
)

=== Multiclass classification

Softmax output, multiple probabilities, their sum is $1$.

#context grid(
  columns: if is-cs.get() { 1 } else { (1fr, 9cm) },
  [
    Task: which Iris species is it?
    Example input: sepal length 6.0 cm, petal width 1.5 cm.
    Apply softmax to the three output scores
    together to obtain three class probabilities.
    Largest probability in this case: versicolor.
    $
      0.090 + 0.665 + 0.245 = 1
    $
    #align(center, diagram2dbx(
      height: 2cm,
      width: 4cm,
      yaxis: (
        ticks: ("setosa", "versicolor", "virginica").enumerate(),
      ),
      xaxis: (ticks: (0, 0.5, 1), lim: (0, 1)),
      lq.hbar(
        (0.09, 0.665, 0.245),
        (0, 1, 2),
        width: .5,
        fill: (colors.darkblue, colors.purple, colors.green),
      ),
    ))
  ],
  align(center, stdiag(
    ..range(4)
      .map(i => range(3).map(j => edge((2, i + .5), (3, j + 1))))
      .join(),

    ..range(3)
      .map(j => (
        cnode((3, j + 1), $z_#j$),
        edge((3, j + 1), (3.5, j + 1), "-|>"),
        edge((3.5, j + 1), (4, j + 1), "-|>"),
        nbn(height: 1em, (4, j + 1), $hat(p)_#j$),
      ))
      .join(),
    node(enclose: ((3.5, 1), (3.5, 2), (3.5, 3)), inset: 1.5pt),
    nbn((3, 5), box(width: 8em)[3 logits]),
    nbn((4, 5), box(width: 8em)[3 outputs]),
    nbn((3.5, -.5), box(width: 8em)[output\ activation\ (softmax)]),
  )),
)

Output neurons compute _logits_: weighted sums plus biases, before the output activation.
Suppose the output neurons produce $z_1 = 0, z_2 = 2$ and $z_3 = 1$.
$
  hat(p)_k = (e^(z_k))/(sum_(j=1)^3 e^(z_j))
$
Using softmax we exponentiate and normalize the logits to get the probabilities
#table(
  columns: (2fr, 1fr, 1fr, 2fr),
  [species], [logit $z_k$], [$e^(z_k)$], [probability $hat(p)_k$],
  [Setosa], $0$, $1.000$, $1.000/11.107 approx 0.090$,
  [Versicolor], $2$, $7.389$, $7.389/11.107 approx 0.665$,
  [Virginica], $1$, $2.718$, $2.718/11.107 approx 0.245$,
)
=== Regression

One numerical prediction: $hat(y)$

#context grid(
  columns: if is-cs.get() { 1 } else { (1fr, 9cm) },
  [
    Task: predict the flower's petal length in centimeters.
    Example input: sepal length 6.0 cm, petal width 1.5 cm.
    One output unit with identity activation.
    Identity passes the score through:
    $ g(z) = z, quad hat(y) = z $
    Predicted petal length: 4.3 cm.
    The output is a numerical value in the target's
    units.
  ],
  align(center, stdiag(
    ..range(4).map(i => edge((2, i + .5), (3, 2))),
    cnode((3, 2), ident()),
    edge((3, 2), (4, 2), "-|>", label: $hat(y)$),
    nbn((3, 5), box(width: 8em)[1 identity]),
  )),
)

#context no-cs[
  === scikit-learn

  ```py
  from sklearn.datasets import load_iris
  from sklearn.model_selection import StratifiedKFold, cross_val_score
  from sklearn.neural_network import MLPClassifier
  from sklearn.pipeline import make_pipeline
  from sklearn.preprocessing import StandardScaler

  iris = load_iris()
  X, y = iris.data[:, [0, 3]], iris.target
  model = make_pipeline(StandardScaler(),
                        MLPClassifier(hidden_layer_sizes=(10,),
                                      activation="relu", max_iter=2000,
                                      random_state=0))
  cv = StratifiedKFold(5, shuffle=True, random_state=0)
  print(cross_val_score(model, X, y, cv=cv).mean())
  model.fit(X, y)
  ```
  ```py activation="relu"``` sets the hidden activation; this three-class output uses softmax.
]

== Training

=== Recognizing handwritten digits

Recognizing handwritten digits can be done with a $784 -> 128 -> 10$ network
($28 dot 28 = 784$ pixels, $10$ digits). Each image becomes a vector of
784 pixel values. The network outputs a probability for each digit.

There is one hidden layer with $128$ ReLU units and $10$ output units with softmax.
Training learns $101770$ parameters: weights and biases.

#align(center, grid(
  columns: 2,
  align: horizon,
  gutter: 0pt,
  grid(columns: 28, gutter: 1.25pt, ..data-6.map(
      x => box(
        height: 3pt,
        width: 3pt,
        fill: if x == 1 { colors.fg } else { colors.comment },
      ),
    )),
  {
    let cnode = cnode.with(width: .5em, height: .5em)
    diagram(
      spacing: (7em, 1em),
      edge((0, 3), (1, 3), "-|>", label: "flatten"),
      // node(enclose: ((1,0), (1,6)), shape: fletcher.shapes.pill),
      // node(enclose: ((2,.5), (2,5.5)), shape: fletcher.shapes.pill),
      // node(enclose: ((3,1), (3,5)), shape: fletcher.shapes.pill),

      ..range(7)
        .map(i => (
          if i == 5 { cnode((1, i), $dots.v$, stroke: none) } else {
            cnode((1, i))
          },
          ..range(6).map(j => edge((1, i), (2, j + .5))),
        ))
        .join(),
      ..range(6)
        .map(i => (
          if i == 4 { cnode((2, i + .5), $dots.v$, stroke: none) } else {
            cnode((2, i + .5))
          },

          ..range(5).map(j => edge((2, i + .5), (3, j + 1))),
        ))
        .join(),
      ..range(5)
        .map(i => if i == 3 {
          (
            cnode((3, i + 1), $dots.v$, stroke: none),
            cnode((3.5, i + 1), stroke: none, $dots.v$),
          )
        } else {
          (
            cnode((3, i + 1)),
            edge((3, i + 1), (3.4, i + 1), "-|>"),
            cnode(
              (3.5, i + 1),
              stroke: none,
              $hat(p)_#(if i == 4 { 9 } else { i })$,
            ),
          )
        })
        .join(),
      nbn((1, 7), box(width: 10em)[784 inputs]),
      nbn((2, 7), box(width: 10em)[128 hidden\ ReLU]),
      nbn((3, 7), box(width: 10em)[10 outputs\ softmax]),
      nbn((1.5, -1.5), box(width: 10em)[$
          & W^((1)), space b^((1)) \
          & 784 dot 128 + 128 \
        = & 100480
      $]),
      nbn((2.5, -1.5), box(width: 10em)[$
          & W^((2)), space b^((2)) \
          & 128 dot 10 + 10 \
        = & 1290
      $]),
    )
  },
))

The target is a _one-hot_ label, which means the correct class has entry 1; all other entries are 0.
Each output position corresponds to one digit, from 0 to 9.
For an image of the digit 6:

#let histdiagnr = diagram2dbx.with(
  yaxis: (
    subticks: none,
    label: [target $y_k$],
    ticks: (0, 1),
    lim: (0, 1.2),
  ),
  xaxis: (subticks: none, label: [digit class $k$], ticks: range(10)),
  height: 2cm,
  width: 7cm,
)
#grid(
  columns: (1fr, 1fr),
  align(center, histdiagnr(
    title: [label $y_i$ (one-hot): a 6],
    lq.bar(range(10), (..(0,) * 6, 1, 0, 0, 0)),
  )),
  align(center, histdiagnr(
    title: [network output $hat(p)_(i k)$ (softmax)],
    lq.bar(range(10), (4, 1, 1, 3, 1, 7, 22, 1, 8, 2).map(x => x / 50), fill: (
      ..(colors.comment,) * 6,
      colors.darkblue,
      ..(colors.comment,) * 3,
    )),
  )),

  [
    / Categorical cross-entropy (CCE):
      $ L_i = - sum_(k=0)^9 y_(i k) ln(hat(p)_(i k)) $
      With a one-hot target, CCE is the NLL (negative log-likelihood) of the
      true class:
      $
        y_(i 6) = 1, space y_(i k) =^(k != 6) 0 => L_i = - ln(hat(p)_(i 6))
      $
  ],
  [
    / Binary cross-entropy (BCE):
      With two classes, let $y_i in {0,1}$ and $p_i = P(y_i = 1)$
      $
        L_i = - (y_i ln(p_i) + (1 - y_i) ln(1 - p_i)) \
        p_1 = p, space p_0 = 1 - p => L_"CCE" = L_"BCE"
      $
      In other words, BCE is a special case of CCE when there are only two classes
  ],
)

=== Training loop

#{
  let node = node.with(width: 6em, height: 4em)
  align(center, diagram(
    spacing: (1em, 3em),
    node((0, 0), [image $x$\ 784 pixels]),
    edge("-|>"),
    node(
      (1, 0),
      width: 12em,
      [network, hidden layers\ $->$ logits],
      stroke: colors.purple,
    ),
    edge("-|>", stroke: colors.purple),
    node(
      (2, 0),
      width: 10em,
      [softmax\ $hat(p)_1, ..., hat(p)_10$],
      stroke: colors.purple,
    ),
    edge("-|>", stroke: colors.purple),
    node((3, 0), width: 8em, [loss $L$\ cross-entropy], stroke: colors.red),
    edge("-|>", stroke: colors.red, label: tr[backpropagation]),
    node(
      (3, 1),
      width: 8em,
      [gradients\ $(partial L)/(partial w), (partial
        L)/(partial b)$],
      stroke: colors.red,
    ),
    edge("-|>", stroke: colors.red, label: tr[optimizer]),
    node(
      (1, 1),
      width: 12em,
      [update weights, biases\ $w <- w - alpha (partial L)/(partial w)$],
      stroke: colors.red,
    ),
    edge((1, 0), "-|>", stroke: colors.red, label: tr[new weights]),
    node((4, 0), [label $y$\ one-hot], stroke: colors.darkblue),
    edge((3, 0), "-|>", stroke: colors.darkblue),
    node((2, .6), stroke: none, box(width: 12em, [one turn per
      mini-batch\ $arrow.cw$])),
    node((1.5, -.5), height: 1em, stroke: none, box(
      width: 12em,
      tp[forward pass],
    )),
  ))
}
Repeat for each mini-batch: predict $->$ measure error $->$ compute gradients $->$ update parameters.

Training needs three things:
/ Loss: number for how wrong the output is
/ Gradient: direction for every weight
/ Learning rate $alpha$: step size

=== Backpropagation

Before fit our network might look like this (simplified):

#let ns = (7, 3, 2, 5, 4, 7, 4, 6, 9, 3).map(x => x / 50)

#grid(
  columns: (2fr, 3fr),
  align: center + horizon,
  {
    let cnode = cnode.with(width: .5em, height: .5em)
    diagram(
      spacing: (7em, .5em),
      cnode((1.75, 5), stroke: none, text(2em, $...$)),
      ..range(11)
        .map(i => if calc.rem(i, 2) != 0 {
          (cnode((2, i + .5), $dots.v$, stroke: none),)
        } else {
          (
            ..range(10).map(j => edge((2, i + .5), (3, j + 1))),
            cnode((2, i + .5)),
          )
        })
        .join(),
      ..ns
        .enumerate()
        .map(((i, p)) => (
          cnode((3, i + 1), fill: color.mix(
            (colors.bg, (1 - p) * 20%),
            // for dramatic effect
            (colors.darkblue, (p - .05) * 200%),
          )),
          edge((3, i + 1), (3.4, i + 1), "-|>"),
          cnode(
            (3.5, i + 1),
            stroke: none,
            $hat(p)_#i$,
          ),
        ))
        .join(),
    )
  },
  histdiagnr(title: [predicted probabilities], height: 3cm, lq.bar(
    range(10),
    ns,
    fill: (
      ..(colors.comment,) * 6,
      colors.darkblue,
      colors.comment,
      colors.red,
      colors.comment,
    ),
  )),
)

We can see that the number $8$ gets predicted, even though $6$ was the input. We
can also observe that the output probabilities are scattered among all of the numbers
relatively evenly. That is bad :( We don't want that.

Each of the neurons could tell the earlier layers how they should change their
weights so that the loss gets minimized. Backpropagation implements this as follows:

- Every weight and bias gets its own gradient $(partial L)/(partial w)$ on every
  step: $101770$ for this network.
- Backpropagation (Rumelhart, Hinton and Williams, 1986) computes the gradients in one
  backward pass. ```py fit()``` does it during training

#todo[3b1b]

#todo[W13B S11..]

#grid(
  columns: (1fr, auto),
  align: center + horizon,
  {
    let cnode = cnode.with(width: 1.5em, height: 1.5em)
    diagram(
      spacing: (6em, 1em),
      cnode((0, 0), $x_1$),
      edge((1, 0), "-|>", label: $w_(1,1)^((1))$, label-side: left),
      edge(
        (1, 0),
        "<|-",
        label: $tr(dot x_1)$,
        stroke: colors.red,
        shift: -.2,
        label-side: right,
      ),
      edge((1, 2), stroke: colors.comment),
      cnode((1, 0), $h_1$),
      edge((0, 2), stroke: colors.comment),
      edge((2, 1), "-|>", label: $w_1^((2))$, label-side: left),
      edge(
        (2, 1),
        "<|-",
        label: $tr(dot w_1^((2)))$,
        stroke: colors.red,
        shift: -.2,
        label-side: right,
      ),
      cnode((0, 2), $comment(x_2)$, stroke: colors.comment),
      edge((1, 2), stroke: colors.comment),
      cnode((1, 2), $comment(h_2)$, stroke: colors.comment),
      edge((2, 1), stroke: colors.comment),
      cnode((2, 1), $hat(p)$),
      edge("-|>"),
      edge(
        "<|-",
        label: $tr(hat(p) - y)$,
        stroke: colors.red,
        shift: -.2,
        label-side: right,
      ),
      node((3, 1), $L$),
      nbn((1, -1), $tr(dot g' (z_1^((1))))$),
    )
  },

  $
    (partial L)/(partial w_(1,1)^((1))) = (partial L)/(underbrace(
      partial z^((2)),
      tr(hat(p) - y)
    )) dot
    (partial z^((2)))/(underbrace(
      partial h_1,
      tr(w_1^((2)))
    )) dot
    (partial h_1)/(underbrace(
      partial z_1^((1)),
      tr(g' (z_1^((1))))
    )) dot
    (partial z_1^((1)))/(underbrace(
      partial w_(1,1)^((1)),
      tr(x_1)
    ))
  $,
)

/ Compute the shared derivative once: $
    delta_1 = & (partial L)/(partial z_1^((1))) \
    = & (partial L)/(partial z^((2))) dot (partial z^((2)))/(partial h_1) dot (partial h_1)/(partial z_1^((1))) \
    = & (hat(p) - y) dot w_1^((2)) dot g' (z_1^((1)))
  $
/ Use it for both incoming weights: $
    (partial L)/(partial w_(1,1)^((1))) = & delta_1 x_1 \
    (partial L)/(partial w_(1,2)^((1))) = & delta_1 x_2 \
  $

=== Epochs and mini-batches

/ Mini-batch: one gradient step.
  After each mini-batch's gradient is computed, the
  optimizer updates the parameters: Here, $theta$ collects
  all weights and biases.
  $ theta_"new" = theta_"old" - alpha gradient L_"batch" $
  The training loop then processes the next batch.
/ Epoch: one pass over the training data.
  This takes about $n/B$ steps, rounding up.
  MNIST: $54000$ fitting images, $B= 32$. $54000 / 32 = 1687.5$, so round up to
  $1688$ steps per epoch.

  $E= 10$ epochs $=> 16880$ steps.

=== Training and inference

#let bxx = box.with(stroke: 1pt, inset: .25em, width: 9em, height: 4em)
#[
  #set par(justify: false)
  #box(width: 5em)[_Training_]
  #bxx[Input $x$ + label $y$] $->$
  #bxx[Network $->$ logits $->$ softmax $->$ probabilities $hat(p)$] $->$
  #bxx[Cross-entropy compares $hat(p)$ with $y$] $->$
  #bxx[Update weights and biases]

  #box(width: 5em)[_Inference_]
  #bxx[New input $x$] $->$
  #bxx[Trained network $->$ logits $->$ softmax $->$ probabilities] $->$
  #bxx[Choose the class with largest probability] $->$
  #bxx[No loss or parameter update]
]
/ Class prediction: The largest logit and largest softmax probability select the same class. Softmax is needed when
  probabilities are required.

=== Choosing a loss

/ Binary classification: For example $i$, sigmoid gives probability $p_i$ for
  class $1$. _Binary cross-entropy_ (per example):
  $
    L_i = - (y_i ln(p_i) + (1 - y_i) ln(1 - p_i))
  $
/ Multiclass classification: For example $i$, softmax gives $p_(i c)$; the
  one-hot target is $y_(i c)$. _Categorical cross-entropy_ (per example):
  $
    L_i = - sum_(c=1)^C y_(i c) ln(p_(i c))
  $
/ Regression: One output with identity gives numerical prediction $hat(y)_i$.
  _Mean squared error_ (average over examples):
  $
    L = 1/N sum_(i=1)^N (y_i - hat(y)_i)^2
  $
