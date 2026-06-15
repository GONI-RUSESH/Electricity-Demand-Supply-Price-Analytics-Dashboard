import numpy as np
import seaborn as sns
import pandas as pd
import matplotlib.pyplot as plt  
import plotly.express as px 
import bokeh.plotting as bp
import bokeh.models as bm

# load  the dataset 1 # IEX_combined as df 
df = pd.read_excel(r"G:/study materials/PROJECT/PROJECT NO 2/MAIN PROJECT DATA SETS/IEX_combined.xlsx")
df.head()
df.info()
df.describe()
# load  the dataset 2  # IEX_Weather_final as data 
df = pd.read_excel(r"G:/study materials/PROJECT/PROJECT NO 2/MAIN PROJECT DATA SETS/IEX_Weather_final.xlsx")

# Basic Info
df.info()
df.shape
df.columns
df.dtypes
df.select_dtypes(include='number').columns
df.select_dtypes(include='object').columns
df.describe()

# Rename Columns
df.rename(columns={
    'Purchase Bid (MW)': 'Demand',
    'Sell Bid (MW)': 'Supply',
    'MCP (Rs/MWh) *': 'Price'
}, inplace=True)


df.drop_duplicates(inplace=True)
# Check Missing Values
df.isnull().sum()

# Separate Numerical & Categorical Columns
numerical_cols = df.select_dtypes(include='number').columns.tolist()


for col in numerical_cols:
   print(f"\\nStatistics for {col}:")
   print(f"Mean : {df[col].mean()}")
   print(f"Median : {df[col].median()}")
   print(f"Mode : {df[col].mode()[0]}")
   print(f"Variance : {df[col].var()}")
   print(f"Standard Deviation : {df[col].std()}")
   print(f"Range : {df[col].max() - df[col].min()}")
   print(f"Skewness : {df[col].skew()}")
   print(f"Kurtosis : {df[col].kurt()}")

# Select only numeric columns
numeric_df = df.select_dtypes(include=['number'])

# Create summary table
summary = pd.DataFrame()
summary["Mean"] = numeric_df.mean()
summary["Median"] = numeric_df.median()
summary["Mode"] = numeric_df.mode().iloc[0]
summary["Range"] = numeric_df.max() - numeric_df.min()
summary["STD"] = numeric_df.std()
summary["Variance"] = numeric_df.var()
summary["Skewness"] = numeric_df.skew()
summary["Kurtosis"] = numeric_df.kurt()

# Add variable names
summary["Variable"] = summary.index
summary = summary.reset_index(drop=True)

# Statistical Insight Function
def statistical_insight(row):
    mean = row["Mean"]
    median = row["Median"]
    std = row["STD"]
    skew = row["Skewness"]
    kurt = row["Kurtosis"]

    # Distribution shape
    if abs(mean - median) < 0.01:
        dist = "Symmetric"
    elif mean > median:
        dist = "Positively skewed"
    else:
        dist = "Negatively skewed"

    # Variability
    if std > 0.5 * abs(mean):
        var_text = "high variability"
    else:
        var_text = "moderate/low variability"

    # Kurtosis
    if kurt > 1:
        kurt_text = "with extreme spikes"
    elif kurt < -1:
        kurt_text = "very stable (no extremes)"
    else:
        kurt_text = "normal distribution"

    return f"{dist}, {var_text}, {kurt_text}"

# Business Insight Function
def business_insight(row):
    var = row["Variable"].lower()
    kurt = row["Kurtosis"]
    std = row["STD"]

    if "demand" in var:
        return "Demand shows variability affecting load planning"
    elif "supply" in var:
        return "Supply fluctuations impact reliability"
    elif "price" in var or "mcp" in var:
        return "Price variability affects market risk and trading"
    elif "wind" in var:
        return "Wind variability impacts renewable generation"
    elif "radiation" in var:
        return "Solar radiation variability affects plant output"
    elif "temperature" in var:
        return "Temperature influences generation efficiency"
    else:
        if kurt > 1:
            return "Highly volatile with sudden spikes"
        elif std < 0.2 * abs(row["Mean"]):
            return "Stable and predictable system"
        else:
            return "Moderate variability"

# ⚙️ Apply insights
summary["Statistical Insight"] = summary.apply(statistical_insight, axis=1)
summary["Business Insight"] = summary.apply(business_insight, axis=1)

# 📤 Output
print(summary)

import dtale
import os
df = pd.read_excel("G:\study materials\PROJECT\PROJECT NO 2\EDA_Report.xlsx")
file_name = "EDA_Report.xlsx"
df.to_csv(file_name, index=False)
# Optional: Save to Excel
summary.to_excel("EDA_Report.xlsx", index=False)
print(os.path.abspath(file_name))

import pandas as pd

test = pd.DataFrame({"A": [1,2,3]})
test.to_excel("test.xlsx", index=False)

import os

path = os.path.join(os.getcwd(), "EDA_Report.xlsx")
summary.to_excel(path, index=False)

print("Saved at:", path)


plt.figure(figsize = (12,6))
sns.heatmap(df.isnull(), cbar = 'viridis', xticklabels = True)
plt.xticks(rotation = 45, ha = 'right')
plt.title('missing values heatmap')
plt.show() 

# Univariate Analysis & Outlier Detection
# Histograms in One Window (Two Panes)
# Calculate the number of rows needed for subplots
n_rows = (len(numerical_cols) + 1) // 2
fig, axes = plt.subplots(n_rows, 2, figsize = (11, n_rows * 4))
axes = axes.flatten()
for i, col in enumerate(numerical_cols):
    sns.histplot(df[col], kde = True, ax = axes[i])
    axes[i].set_xlabel(col, fontsize = 10) 
    axes[i].tick_params(axis = 'x', rotation = 45) 
# Adjust layout to prevent overlap
plt.tight_layout()
plt.show()
# Histogram
for col in numeric_df:
    plt.figure()
    sns.histplot(df[col], kde=True)
    plt.title(f"{col} Distribution")
    plt.xlabel(col)
    plt.ylabel("Frequency")
    plt.show()
    
for col in numeric_df:
    plt.figure()
    sns.histplot(df[col], kde=True)
    plt.title(f"{col} Distribution")
    plt.savefig(f"{col}_hist.png")
    plt.close()

# Boxplot
fig, axes = plt.subplots(n_rows, 2, figsize = (12, n_rows * 4))
axes = axes.flatten() 
for i, col in enumerate(numerical_cols):
    sns.boxplot(x = df[col], ax = axes[i])  
    axes[i].set_xlabel(col, fontsize = 10)  
    axes[i].tick_params(axis = 'x', rotation = 45) 

# Adjust layout to prevent overlap
plt.tight_layout()
plt.show()

for col in numeric_df:
    plt.figure()
    sns.boxplot(x=df[col])
    plt.title(f"{col} Boxplot")
    plt.show()

# BIVARIATE ANALYSIS
# Code (Scatter Plot)
plt.figure()
sns.scatterplot(x=df["Demand"], y=df["Price"])
plt.title("Demand vs Price")
plt.show()

plt.figure()
sns.lineplot(x=df["Hour"], y=df["Demand"])
plt.title("Demand over Time")
plt.show()

# Price Trend
plt.figure()
plt.plot(df['Price'])
plt.title("Electricity Price Trend")
plt.xlabel("Time")
plt.ylabel("Price")
plt.show()


# Supply vs Price
plt.figure()
sns.scatterplot(x='Supply', y='Price', data=df)
plt.title("Supply vs Price")
plt.show()


# Hourly Price Pattern
hour_avg = df.groupby('Hour')['Price'].mean()

hour_avg.plot(kind='line')
plt.title("Average Price by Hour")
plt.xlabel("Hour")
plt.ylabel("Price")
plt.show()

# Daily Trend
date_avg = df.groupby('Date')['Price'].mean()

date_avg.plot()
plt.title("Daily Average Price")
plt.show()

# Volume vs Price
plt.figure()
sns.scatterplot(x='Final Scheduled Volume (MW)', y='Price', data=df)
plt.title("Volume vs Price")
plt.show()

# MULTIVARIATE ANALYSIS
plt.figure()
corr = df.corr(numeric_only=True)
sns.heatmap(corr, annot=True, fmt=".2f")
plt.title("Correlation Heatmap")
plt.show()

# Correlation Analysis
plt.figure(figsize=(8,5))
sns.heatmap(df[['Demand','Supply','MCV (MW)','Price']].corr(), annot=True)
plt.title("Correlation Matrix")
plt.show()

# Demand-Supply Imbalance
df['Imbalance'] = df['Demand'] - df['Supply']

plt.figure()
sns.scatterplot(x='Imbalance', y='Price', data=df)
plt.title("Imbalance vs Price")
plt.show()

# Select numeric columns
numeric_df = df.select_dtypes(include=['number'])

outlier_summary = []

for col in numeric_df.columns:
    Q1 = numeric_df[col].quantile(0.25)
    Q3 = numeric_df[col].quantile(0.75)
    IQR = Q3 - Q1

    lower = Q1 - 1.5 * IQR
    upper = Q3 + 1.5 * IQR

    # Count outliers
    outliers = numeric_df[(numeric_df[col] < lower) | (numeric_df[col] > upper)][col]
    
    total = len(numeric_df[col])
    outlier_count = len(outliers)
    percent = (outlier_count / total) * 100

    outlier_summary.append([col, outlier_count, percent])

# Create DataFrame
outlier_df = pd.DataFrame(outlier_summary, columns=["Variable", "Outlier Count", "Outlier %"])

print(outlier_df)
outlier_df.info()

for col in numerical_cols:
    Q1 = df[col].quantile(0.25)
    Q3 = df[col].quantile(0.75)
    IQR = Q3 - Q1
    
    lower = Q1 - 1.5 * IQR
    upper = Q3 + 1.5 * IQR
    
    outlier_count = ((df[col] < lower) | (df[col] > upper)).sum()
    print(f"{col} → Number of outliers: {outlier_count}")
    
# CALCULATE OUTLIER %
    total_rows = len(df)
    

outlier_df["Outlier %"] = (outlier_df["Outlier Count"] / total_rows) * 100
#RISK CLASSIFICATION LOGIC

def classify_risk(p):
    if p > 10:
        return "High Risk 🔴"
    elif p > 5:
        return "Medium Risk 🟡"
    else:
        return "Low Risk 🟢"

outlier_df["Risk Level"] = outlier_df["Outlier %"].apply(classify_risk)
# TOP 5 MOST RISKY VARIABLES
top_risky = outlier_df.sort_values(by="Outlier %", ascending=False).head(5)

print("Top 5 High Risk Variables:\n")
print(top_risky)

outlier_df = outlier_df.sort_values(by="Outlier %", ascending=False)
print(outlier_df)

import matplotlib.pyplot as plt
# VISUALIZATION
top10 = outlier_df.head(10)

plt.figure(figsize=(10,6))
plt.barh(top10["Variable"], top10["Outlier %"])
plt.xlabel("Outlier %")
plt.title("Top 10 Most Volatile Variables")
plt.gca().invert_yaxis()
plt.show()

numeric_df = df.select_dtypes(include=['number'])

for col in numeric_df.columns:
    Q1 = numeric_df[col].quantile(0.25)
    Q3 = numeric_df[col].quantile(0.75)
    IQR = Q3 - Q1

    lower = Q1 - 1.5 * IQR
    upper = Q3 + 1.5 * IQR

    # Cap values
    df[col] = df[col].clip(lower, upper)

import numpy as np

numeric_df = df.select_dtypes(include=['number'])

for col in numeric_df.columns:
    Q1 = df[col].quantile(0.25)
    Q3 = df[col].quantile(0.75)
    IQR = Q3 - Q1

    lower = Q1 - 1.5 * IQR
    upper = Q3 + 1.5 * IQR

    df[col] = df[col].clip(lower, upper)

# Log transform for highly skewed
df["Price"] = np.log1p(df["Price"])
df["Demand"] = np.log1p(df["Demand"])

df["Price"] = np.log1p(df["Price"])

skewness = df[numerical_cols].skew()
print(skewness)

df_original = df.copy()

df_cleaned = df.copy()

for col in numerical_cols:
    Q1 = df_cleaned[col].quantile(0.25)
    Q3 = df_cleaned[col].quantile(0.75)
    IQR = Q3 - Q1

    lower = Q1 - 1.5 * IQR
    upper = Q3 + 1.5 * IQR

    df_cleaned[col] = df_cleaned[col].clip(lower, upper)
    
col = 'Price'   # change column name

plt.figure()
plt.boxplot(df_original[col].dropna())
plt.title(f'Before Outlier Treatment - {col}')
plt.show()

plt.figure()
plt.boxplot(df_cleaned[col].dropna())
plt.title(f'After Outlier Treatment - {col}')
plt.show()

cols_to_plot = ['Price', 'Demand', 'Supply', 'MCV (MW)']

for col in cols_to_plot:
    plt.figure()
    plt.boxplot(df_original[col].dropna())
    plt.title(f'Before - {col}')
    plt.show()

    plt.figure()
    plt.boxplot(df_cleaned[col].dropna())
    plt.title(f'After - {col}')
    plt.show()
    

plt.figure()
sns.histplot(df_original[col], kde=True)
plt.title(f'Before Outlier Treatment - {col}')
plt.xlabel(col)
plt.ylabel("Frequency")
plt.show()

plt.figure()
sns.histplot(df_cleaned[col], kde=True)
plt.title(f'After Outlier Treatment - {col}')
plt.xlabel(col)
plt.ylabel("Frequency")
plt.show()

col = 'Price'

plt.figure(figsize=(10,4))

plt.subplot(1,2,1)
sns.boxplot(y=df_original[col])
plt.title("Before")

plt.subplot(1,2,2)
sns.boxplot(y=df_cleaned[col])
plt.title("After")

plt.suptitle(f'Outlier Treatment Comparison - {col}')
plt.show()

plt.figure()

sns.histplot(df_original[col], color='blue', label='Before', kde=True)
sns.histplot(df_cleaned[col], color='orange', label='After', kde=True)

plt.legend()
plt.title(f'Before vs After Distribution - {col}')
plt.show()

cols = ['Price', 'Demand', 'Supply', 'MCV (MW)']

for col in cols:
    plt.figure(figsize=(10,4))

    plt.subplot(1,2,1)
    sns.boxplot(y=df_original[col])
    plt.title(f'Before - {col}')

    plt.subplot(1,2,2)
    sns.boxplot(y=df_cleaned[col])
    plt.title(f'After - {col}')

    plt.show()
    
# Select only numeric columns
df_numeric = df_cleaned.select_dtypes(include=['int64', 'float64'])
plt.figure(figsize=(12,8))
sns.heatmap(df_numeric.corr(), cmap='coolwarm')
plt.title("Correlation Heatmap")
plt.show()

df['Hour'] = df['Time Block'].str[:2].astype(int)
df['Time Block'] = df['Time Block'].astype('category')
cols = ['Price', 'Demand', 'Supply', 'MCV (MW)']

for col in cols:
    plt.figure(figsize=(10,4))

    plt.subplot(1,2,1)
    sns.boxplot(y=df_original[col])
    plt.title(f'Before Outlier Treatment - {col}')

    plt.subplot(1,2,2)
    sns.boxplot(y=df_cleaned[col])
    plt.title(f'After Outlier Treatment - {col}')

    plt.tight_layout()
    plt.show()
    
df_cleaned.info()
df_cleaned.describe()
df_cleaned.isnull().sum()

# Feature Engineering

print(df.columns.tolist())

df.columns = df.columns.str.strip()

# Feature Engineering
df['Demand_Supply_Gap'] = df['Demand'] - df['Supply']
df['Price_per_MW'] = df['Price'] / df['MCV (MW)']

temp_cols = [col for col in df.columns if 'temperature' in col.lower()]
df['Avg_Temperature'] = df[temp_cols].mean(axis=1)

humidity_cols = [col for col in df.columns if 'humidity' in col.lower()]
df['Avg_Humidity'] = df[humidity_cols].mean(axis=1)

numeric_df = df.select_dtypes(include=['number'])

plt.figure(figsize=(14,10))
sns.heatmap(numeric_df.corr(), cmap='coolwarm')
plt.title("Correlation Heatmap")
plt.show()

sns.scatterplot(x='Demand', y='Price', data=df)
sns.scatterplot(x='Avg_Temperature', y='Price', data=df)
numeric_df = df.select_dtypes(include=['number'])

df_cleaned = df.copy()

# Drop unnecessary columns
df_cleaned = df_cleaned.drop(columns=['Time Block'], errors='ignore')
df_cleaned = df_cleaned.apply(pd.to_numeric, errors='ignore')
df_cleaned.to_csv("IEX_Cleaned_Data.csv", index=False)
df_cleaned.to_excel("IEX_Cleaned_Data.xlsx", index=False)
df.info()


import dtale
import os
df = pd.read_excel("G:\study materials\PROJECT\PROJECT NO 2\EDA_Report.xlsx\data_set_cleaned_set_project_321")
file_name = ("Cleaned_Data_project_321.xlsx")
df.to_csv(file_name, index=False)

# Save cleaned dataset
output_path = r"G:\study materials\PROJECT\PROJECT NO 2\Cleaned_Data_Project.xlsx"

df.to_excel(output_path, index=False)

print("✅ File saved successfully at:", output_path)
