import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

# loading data 
df = pd.read_csv("C:\sonali\loanapproval-selected-columns.csv")

print(df.head())
print(df.info()) 

# finding to null values in the dataset 
print(df.isnull().sum())

# Gender  Distribution
plt.figure(figsize=(6,4))

sns.countplot(
    x='gender',
    data=df,
    palette='Set2'
)

plt.title("Gender Distribution")
plt.show()

# Chart 1 
sns.histplot(df["credit_score"], bins=20)
plt.show()

# Chart 2 
sns.countplot(x="employment_status", data=df)
plt.show()

# chart 3 
df["risk_score"] = (
    (850 - df["credit_score"])
    + (df["existing_loans_count"] * 50)
)
print(df["risk_score"].head())

# Top Risk customers 
df.sort_values(
    "risk_score",
    ascending=False
).head(10)
print(df.sort_values("risk_score", ascending=False).head(10))