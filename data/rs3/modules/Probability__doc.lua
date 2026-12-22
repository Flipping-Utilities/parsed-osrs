{{Documentation}}
{{Helper module
|name = Probability

|fname1 = binomialPMF(&nbsp;p, n, k&nbsp;)
|ftype1 = number, integer, integer
|fuse1 = Calculates the binomial probability mass function

* <code>p</code> ∈ ]0, 1] &mdash; Probability of success per trial
* <code>n</code> &mdash; Number of trials
* <code>k</code> &mdash; Number of successful trials

|fname2 = binomialCDF(&nbsp;p, n, startK, endK&nbsp;)
|ftype2 = number, integer, integer, integer
|fuse2 = Calculates the sum of binomialPMF values for each k between <samp>startK</samp> and <samp>endK</samp>

* <code>p</code> ∈ ]0, 1] &mdash; Probability of success per trial
* <code>n</code> &mdash; Number of trials
* <code>startK</code> &mdash; Low value of k (inclusive)
* <code>endK</code> &mdash; High value of k (inclusive)

|fname3 = inverseBinomialCDF(&nbsp;chance, p, k, [threshold]&nbsp;)
|ftype3 = number, number, integer, integer
|fuse3 = Calculates the number of trials needed to reach <samp>chance</samp> CDF value

* <code>chance</code> ∈ [0, 1] &mdash; Chance to reach
* <code>p</code> ∈ ]0, 1] &mdash; Probability of success per trial
* <code>k</code> &mdash; Number of successful trials. If <samp>threshold</samp> is not <samp>nil</samp> then this values is set to 1
* <code>threshold</code> &mdash; Optional, multiplies <samp>p</samp> by ceil(n / threshold) capping at 10

|fname4 = binomialPMFArr(&nbsp;p, n, startK, endK, stepSize&nbsp;)
|ftype4 = number, integer, integer, integer, integer
|fuse4 = Returns an array of binomial PMF values

* <code>p</code> ∈ ]0, 1] &mdash; Probability of success per trial
* <code>n</code> &mdash; Number of trials
* <code>startK</code> &mdash; Low value of <samp>k</samp> (inclusive)
* <code>endK</code> &mdash; High value of <samp>k</samp>
* <code>stepSize</code> &mdash; Step size of <samp>k</samp>

|fname5 = binomialCDFArr(&nbsp;p, n, endK&nbsp;)
|ftype5 = number, integer, integer
|fuse5 = Returns an array of binomial CDF values for each <samp>k</samp> between 0 and <samp>endK</samp>

* <code>p</code> ∈ ]0, 1] &mdash; Probability of success per trial
* <code>n</code> &mdash; Number of trials
* <code>endK</code> &mdash; High value of k

|fname6 = calcAverageKc(&nbsp;droprate, [threshold]&nbsp;)
|ftype6 = number, integer
|fuse6 = Calculates the average kc per drop for drops with thresholds

* <code>droprate</code> ∈ ]0, 1] &mdash; Probability of success per kill
* <code>threshold</code> &mdash; Drop threshold

|fname7 = dropRateAtKillCount(&nbsp;droprate, threshold, kills&nbsp;)
|ftype7 = number, integer, integer
|fuse7 = Returns the modified droprate at <samp>kills</samp> kills

* <code>droprate</code> ∈ ]0, 1] &mdash; Probability of success per kill
* <code>threshold</code> &mdash; Drop threshold
* <code>kills</code> &mdash; Number of kills already completed

|fname8 = noThreshold(&nbsp;droprate, kills&nbsp;)
|ftype8 = number, integer
|fuse8 = Calculates the chance to have at least one drop after <samp>kills</samp> kills

* <code>droprate</code> ∈ ]0, 1] &mdash; Probability of success per kill
* <code>kills</code> &mdash; Number of enemies killed

|fname9 = noThresholdArr(&nbsp;droprate, kills&nbsp;)
|ftype9 = number, integer
|fuse9 = Returns an array of probabilities to have at least one drop after <samp>n</samp> kills where <samp>n</samp> ranges from 1 to <samp>kills</samp>

* <code>droprate</code> ∈ ]0, 1] &mdash; Probability of success per kill
* <code>kills</code> &mdash; Length of the array

|fname10 = withThreshold(&nbsp;droprate, threshold, beginKC, kills&nbsp;)
|ftype10 = number, integer, integer, integer
|fuse10 = Returns the probability to get at least one drop when doing an additional <samp>kills</samp> starting from <samp>beginKC</samp>

* <code>droprate</code> ∈ ]0, 1] &mdash; Probability of success per kill
* <code>threshold</code> &mdash; Drop threshold
* <code>beginKC</code> &mdash; Number of kills previously done
* <code>kills</code> &mdash; Additional number of enemies killed

|fname11 = withThresholdArr(&nbsp;droprate, threshold, beginKC, kills&nbsp;)
|ftype11 = number, integer, integer, integer
|fuse11 = Returns an array of probabilities for the number of kills ranging from 1 to <samp>kills</samp>

|fname12 = multiDropCountArr(&nbsp;droprate, dropcount, kills&nbsp;)
|ftype12 = number, integer, integer
|fuse12 = Returns an array of probabilities to have obtained at least <samp>dropcount</samp> number of drops for the number of kills ranging from 1 to <samp>kills</samp>

* <code>droprate</code> ∈ ]0, 1] &mdash; Probability of success per kill
* <code>dropcount</code> &mdash; Minimum amount of drops obtained
* <code>kills</code> &mdash; Length of the array

|fname13 = dependentDropsArr(&nbsp;args, beginKC, kills&nbsp;)
|ftype13 = table, integer, integer
|fuse13 = Returns an array of probabilities to have obtained all dependent drops

* <code>args</code> &mdash; A table where each element represents a set of drops that need to be obtained before any item of the next set has a chance to drop. A set can take 3 forms, a number ∈ ]0, 1] which represents a single drop, a table of the form <code>{ d=<droprate>, t=<threshold> }</code> which represents a single drop with a threshold or a table containing values of the first or second form. Ex. 
<pre>
{
    1/100,                -- First form
    { d=1/5000, t=1000 }, -- Second form
    {                     -- Third form
        1/1000,
        { d=5000, t=1000 },
        { d=1000, t=200 },
    }
}
</pre>
* <code>beginKC</code> &mdash; Number of kills previously done. Has no effect if none of the drops have a threshold
* <code>kills</code> &mdash; Length of the array
}}