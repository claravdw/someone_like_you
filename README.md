# someone_like_you
Replication data for Someone like you: False consensus in perceptions of Democrats and Republicans

This replication package contains three csv files with data: consensus.csv (for the 2019 study, the main study in the paper), mass_joint_long.csv (for the 2018 study, used as a robustness check) and realpriors.csv (for the true information, which was obtained from Broockman (2016) as noted in the paper).

It also includes the main analysis script for the paper (consensus_analysis.R) and a separate analysis script investigating people's errors compared to reality (consensus_reality.R).

The consensus.csv file contains the following columns:

* CueParty: party that the person is being asked about
* CueLevel: whether they are being asked about politicians or citizens
* PID: the person's own party identification
* InOut: whether the person is being asked about their in- or out-party
* knowledge: political knowledge scale
* statement: rank order of the statement (in the list of statements the person rated)
* prior: person's estimate of % agreement with the statement
* opinion: person's own opinion about the statement on a 7-point scale
* state: statement that they are being asked about
* id: participant ID
 

The mass_joint_long.csv file contains the following columns:

* id, CueParty, InOut, CueLevel, PID, prior, opinion: same as above
* issue: same as "state" above
* know: same as "knowledge" above
* CueIssue, Cued, recall_correct, trust, poll_trust: relevant to an experiment built into the survey\*
* therm_15: feeling thermometer about the CueParty CueLevel (e.g. Democrat citizens)
 

The realpriors.csv file contains the following columns:

* CueLevel, CueParty, issue: same as above
* prop: proportion of partisans (e.g. Democrat citizens) who agree with the statement
* rec_prop, direction: not relevant to this analysis

\* this was an experiment comparing the effects of eliter and mass party cueing. in wave 2, before I asked people about their own opinions about all the issues, I gave them (false) information about the real level of partisan agreement with one of the issues. That is, for one of the issues I "corrected" the estimates they gave in wave 1; this is why those estimates are called "priors" in the datasets (i.e. participants' prior beliefs). See footnote 1 in the paper. Line 69 in the main analysis script is where we drop all issues that received a cue treatment.
