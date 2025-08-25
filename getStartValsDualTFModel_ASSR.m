function [startPoint,lowerbound,upperbound] = getStartValsDualTFModel_ASSR

lowerbound = [0 0 1 0 0 0.1];
upperbound = [4 15 40 Inf Inf 1];

sigmaStart = 0.53;
LampStart =0.25;
cutOffStart = 7;
alpha1Start = 3;
alpha2Start = 0.00000000000000001;
scalingFactor =0.85;

startPoint = [sigmaStart LampStart cutOffStart alpha1Start alpha2Start scalingFactor];

end