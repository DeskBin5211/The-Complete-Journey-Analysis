# The Complete Journey Analysis
<img width="1144" height="725" alt="image" src="https://github.com/user-attachments/assets/e8cf949d-c4d0-4465-ade0-33bee11a9038" />

Full dashboard can be found here
https://public.tableau.com/views/Book2_17982334559200/Dashboard1

**Estimated Lift** - The difference in change in average weekly sales value (in $) from targeted households during a campaign vs. untargeted households. Higher = better. Can be negative.

For example, a lift score of 3 means that the change in average weekly sales value from targeted households was $3 higher than the change in untargeted households.

This measures the impact on revenue of each campaign, while accounting for fluctuations in overall spending from the wider population.


**Redemption Rate** - The percentage of unique households which redeemed at least one coupon among the households targeted during a campaign. Higher = better.

For example, a redemption score of 5% means 5% of the households targeted by the campaign redeemed at least one coupon while it was running. It does not measure the number of coupons redeemed.

This measures how much people engaged with the campaign.

### Conclusions:
- Estimated lift and redemption rate don't appear to have any positive correlation
- In TypeA campaigns, those who redeemed coupons had a history of redemption in previous campaigns
- In 3/5 TypeA campaigns, coupon redeemers produced a significantly higher amount of sales value than non-redeemers

Households with a history of coupon redemption should be a target of interest for future campaigns.

### Limitations:
- Increased spending during campaigns (estimated lift) does not prove causation
- Information about each campaign is limited, external factors may have influenced certain campaigns
- Many campaigns overlapped; the exact impact of each campaign could not be identified through estimated lift alone
- Sample sizes for TypeB and TypeC campaigns were too low to analyze
- Some transactions had a quantity and sale value of 0, these were kept for redemption rate (they are still a proof of transaction), but excluded for estimated lift as they interfere with averages
