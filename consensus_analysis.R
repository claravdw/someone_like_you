library(ggplot2)
library(plm)
library(stargazer)
library(plyr)
library(xtable)

d_lng <- read.csv("consensus.csv")


##Opinion effect sizes

#model with issue and party/level fixed effects
fit_basic <- plm(prior ~ opinion*CueLevel*InOut + CueParty*CueLevel*state,
                 data=d_lng, index=c("id"), model = "within")

#coefficient (combinations) corresponding to in-party and out-party opinion effects
coef_combos <- list("in_mass" = "opinion",
                    "in_elite" = c("opinion",
                                   "opinion:CueLevelpoliticians"),
                    "out_mass" = c("opinion",
                                   "opinion:InOutout-party"),
                    "out_elite" = c("opinion",
                                    "opinion:InOutout-party",
                                    "opinion:CueLevelpoliticians",
                                    "opinion:CueLevelpoliticians:InOutout-party"))

#main and interaction effect sizes
coef_basic <- fit_basic$coefficients
est <- sapply(coef_combos, function(c) sum(coef_basic[c]))

#clustered SEs
vcov_basic <- vcovHC(fit_basic) #cluster robust by default; HC3
se <- sapply(coef_combos, function(c) sqrt(sum(vcov_basic[c,c])))

#CIs
crit <- qt(.975, nrow(d_lng))
ci <- t(sapply(names(coef_combos), function(c) est[c] + se[c]*crit*c(-1,1)))
colnames(ci) <- c("CI_lo", "CI_hi")

#plot effect sizes
forplot <- data.frame(InOut = rep(c("in-party", "out-party"), each=2),
                      CueLevel = c("citizens", "politicians"),
                      est = est,
                      ci)
pdf("effect_CI.pdf", 5, 3)
ggplot(forplot, aes(x=InOut, y=est, color=CueLevel)) + 
  geom_errorbar(aes(ymin=CI_lo, ymax=CI_hi), width=.1, position=position_dodge(width=.2)) +
  geom_point(position=position_dodge(width=.2), aes(shape=CueLevel)) +
  theme_bw() +
  #geom_abline(slope=0, intercept=0) +
  theme(axis.title.x=element_blank(),
        axis.title.y=element_text(size=9),
        legend.title=element_blank(),
        legend.position="bottom") +
  labs(y= "Effect on Perceived Agreement (%)")
dev.off()

#consensus (in- and out-group homogeneity)
consensus <- abs(d_lng$prior - 50) #consensus, a.k.a. distance from a 50-50 split
mean(consensus[d_lng$InOut == "in-party"], na.rm=T) #average perceived consensus, in-party
mean(consensus[d_lng$InOut == "out-party"], na.rm=T) #average perceived consensus, out-party
t.test(consensus[d_lng$InOut == "in-party"], consensus[d_lng$InOut == "out-party"])


##MTurk

d_MT_full <- read.csv("mass_joint_long.csv")
d_MT_full$therm <- d_MT_full$therm_15 - 50 #makes no difference for model/figure, only for stargazer
d_MT <- d_MT_full[d_MT_full$Cued != 1 & !is.na(d_MT_full$Cued),] #no treated issues
nrow(d_MT)
prop.table(table(d_MT$PID))

#model with issue and party/level fixed effects
fit_MT <- plm(prior ~ opinion*CueLevel*therm + CueParty*CueLevel*issue,
                 data=d_MT, index=c("id"), model = "within")

#coefficient (combinations) corresponding to opinion--feeling interaction
#at each level
coef_combos_MT <- list("mass" = c("opinion:therm"),
                    "elite" = c("opinion:therm", "opinion:CueLevelpoliticians:therm"))

#main and interaction effect sizes
coef_MT <- fit_MT$coefficients
est <- sapply(coef_combos_MT, function(c) sum(coef_MT[c]))

#clustered SEs
vcov_MT <- vcovHC(fit_MT)
se <- sapply(coef_combos_MT, function(c) sqrt(sum(vcov_MT[c,c])))

#CIs
crit <- qt(.975, nrow(d_MT))
ci <- t(sapply(names(coef_combos_MT), function(c) est[c] + se[c]*crit*c(-1,1)))
colnames(ci) <- c("CI_lo", "CI_hi")

#plot effect sizes
forplot_MT <- data.frame(CueLevel = c("citizens", "politicians"), est = est, ci)
pdf("effect_CI_MT.pdf", 6, 3)
ggplot(forplot_MT, aes(x=CueLevel, y=est, color=CueLevel)) + 
  geom_errorbar(aes(ymin=CI_lo, ymax=CI_hi), width=.1) +
  geom_point(aes(shape=CueLevel)) +
  #geom_abline(slope=0, intercept=0) +
  theme_bw() +
  theme(axis.title.x=element_blank(),
        axis.title.y=element_blank(),
        legend.position = "none") +
  ylim(0, .2)
dev.off()

#effect sizes for citizens and example thermometer levels
inparty_cit_therm <-  mean(d_MT_full$therm[d_MT_full$InOut == "in-party" &
                                                d_MT_full$CueLevel == "citizens"], na.rm=T)
outparty_cit_therm <-  mean(d_MT_full$therm[d_MT_full$InOut == "out-party" &
                                                 d_MT_full$CueLevel == "citizens"], na.rm=T)
coef_MT["opinion"] + coef_MT["opinion:therm"]*inparty_cit_therm
coef_MT["opinion"] + coef_MT["opinion:therm"]*outparty_cit_therm

#party relationship instead of feeling thermometer
fit_MT_PID <- plm(prior ~ opinion*CueLevel*InOut + CueParty*CueLevel*issue,
              data=d_MT, index=c("id"))
coef_MT_PID <- fit_MT_PID$coefficients
est <- sapply(coef_combos, function(c) sum(coef_MT_PID[c]))
se <- sapply(coef_combos, function(c) sqrt(sum(vcovHC(fit_MT_PID)[c,c])))
ci <- t(sapply(names(coef_combos), function(c) est[c] + se[c]*crit*c(-1,1)))
data.frame(InOut = rep(c("in-party", "out-party"), each=2),
           CueLevel = c("citizens", "politicians"), est = est, ci)


##Appendix

star_se <- list(sqrt(diag(vcov_basic))) #cluster-robust SEs
stargazer(fit_basic, se=star_se, omit=c("state","CueParty","opinion:InOutindep","opinion:CueLevelpoliticians:InOutindep"),
          covariate.labels = c("opinion","opinion x politicians","opinion x outparty","opinion x politicians x outparty"),
          out="tex/regtable.tex", omit.stat=c("adj.rsq","f"),
          title="Coefficients of personal opinion and its interactions with in/out-party status
          and target group in a model of party perceptions.",
          label="regtable",
          dep.var.labels = "Perceived policy agreement")

star_se_MT <- list(sqrt(diag(vcov_MT)))
stargazer(fit_MT, se=star_se_MT, omit=c("issue","CueParty","opinion:InOutindep"),
          covariate.labels = c("opinion","opinion x politicians","opinion x feeling","opinion x politicians x feeling"),
          out="tex/regtable2.tex", omit.stat=c("adj.rsq","f"),
          title="Coefficients of personal opinion and its interactions with feeling thermometer scores
          and target groups in a model of party perceptions.",
          label="regtable2",
          dep.var.labels = "Perceived policy agreement")

#rerun model
d_lng$hiknow <- d_lng$knowledge >= 3 #mean is 2.5
fit_hiknow <- plm(prior ~ opinion*CueLevel*InOut + CueParty*CueLevel*state,
                  data=d_lng[d_lng$hiknow, ], index=c("id"), model = "within")
coef_hiknow <- fit_hiknow$coefficients
est <- sapply(coef_combos, function(c) sum(coef_hiknow[c]))
est
vcov_hiknow <- vcovHC(fit_hiknow) #cluster robust by default; HC3
se <- sapply(coef_combos, function(c) sqrt(sum(vcov_hiknow[c,c])))
crit <- qt(.975, nrow(d_lng))
ci <- t(sapply(names(coef_combos), function(c) est[c] + se[c]*crit*c(-1,1)))
colnames(ci) <- c("CI_lo", "CI_hi")
data.frame(InOut = rep(c("in-party", "out-party"), each=2),
           CueLevel = c("citizens", "politicians"), est = est, ci)

# #table with errors
# library(reshape2)
# real_citizen <- priors_real[priors_real$CueLevel == "citizens", c("CueParty","issue","prop")]
# d_lng_citizen <- d_lng[d_lng$CueLevel == "citizens",]
# avgprior_citizen <- tapply(d_lng_citizen$prior, list(d_lng_citizen$CueParty, d_lng_citizen$issue),
#                            function(x) round(mean(x, na.rm=T)))
# avgprior_citizen <- melt(avgprior_citizen)
# colnames(avgprior_citizen) <- c('CueParty', 'issue','avgprior')
# citizen <- merge(real_citizen, avgprior_citizen)
# write.csv(citizen[order(citizen$issue),], "citizen_errors.csv", row.names=F)
