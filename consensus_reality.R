library(plm)
library(plyr)
library(dplyr)
library(xtable)

##Bias versus reality

#get data
d_lng <- read.csv("consensus.csv")
priors_real <- read.csv("realpriors.csv")
priors_real$state <- priors_real$issue
d_lng <- merge(d_lng, priors_real, all.x=T)

#accuracy
mean(abs(d_lng$prop - d_lng$prior), na.rm=T) #average difference between guess and reality
mean(abs(d_lng$prop - d_lng$prior)[d_lng$CueLevel == "citizens"], na.rm=T) #average difference between guess and reality
mean(abs(d_lng$prop - d_lng$prior)[d_lng$CueLevel == "politicians"], na.rm=T) #average difference between guess and reality

#correlation of perceptions with reality
get_realitycor <- function(xx)
{
  return(data.frame(cor = cor(xx$prior, xx$prop, use="complete.obs")))
}
cor_reality <- ddply(d_lng, .(InOut), get_realitycor)
cor_reality <- cor_reality[cor_reality$InOut != "indep",]
cor_reality %>% mutate_if(is.numeric, round, 2)

#correlation of perceptions with opinions
get_opinioncor <- function(xx)
{
  return(data.frame(cor = cor(xx$prior, xx$opinion, use="complete.obs")))
}
cor_opinion <- ddply(d_lng, .(InOut, CueParty, CueLevel, state), get_opinioncor)
cor_opinion <- ddply(cor_opinion, .(InOut), summarize, cor=mean(cor))
cor_opinion <- cor_opinion[cor_opinion$InOut != "indep",]
cor_opinion %>% mutate_if(is.numeric, round, 2)
#note:
#in the case of opinion, we need to hold statement, CueLevel and CueParty
#constant in order to control for the effect of reality


#Appendix: high-knowledge respondents

#high-knowledge
d_lng$hiknow <- d_lng$knowledge >= 3 #mean is 2.5
mean(d_lng$hiknow)

#reality
cor_reality_hiknow <- ddply(d_lng[d_lng$hiknow,], .(InOut), get_realitycor)
cor_reality_hiknow <- cor_reality_hiknow[cor_reality_hiknow$InOut != "indep",]
cor_reality_hiknow %>% mutate_if(is.numeric, round, 2)

#opinion
cor_opinion_hiknow <- ddply(d_lng[d_lng$hiknow,], .(InOut, CueParty, CueLevel, state), get_opinioncor)
cor_opinion_hiknow <- ddply(cor_opinion_hiknow, .(InOut), summarize, cor=mean(cor))
cor_opinion_hiknow <- cor_opinion_hiknow[cor_opinion_hiknow$InOut != "indep",]
cor_opinion_hiknow %>% mutate_if(is.numeric, round, 2)
