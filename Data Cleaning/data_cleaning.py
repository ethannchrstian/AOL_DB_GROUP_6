import pandas as pd
import numpy as np

print("Starting process")

# 1. Load Data
df = pd.read_csv('online_retail_data.csv').drop_duplicates()

# 2. Cleaning Steps
# Fill empty descriptions
df['Description'] = df['Description'].fillna('No Description').str.strip()
# Fill empty Customer IDs with 0
df['Customer ID'] = df['Customer ID'].fillna(0).astype(int)
# Remove negative/zero prices
df = df[df['Price'] > 0]

# 3. Map Countries
unique_countries = sorted(df['Country'].unique())
ms_country = pd.DataFrame({
    'CountryID': range(1, len(unique_countries) + 1), 
    'CountryName': unique_countries
})
country_map = dict(zip(ms_country['CountryName'], ms_country['CountryID']))

# 4. Map Customers
# Get unique customers
unique_cust = df[['Customer ID', 'Country']].drop_duplicates(subset=['Customer ID'])

unique_cust = unique_cust.sort_values(by='Customer ID')

ms_customer = pd.DataFrame({
    'CustomerID': ['C{:06d}'.format(i+1) for i in range(len(unique_cust))],
    'CountryID': unique_cust['Country'].map(country_map),
    #Name ID 0 as "Guest Customer"
    'CustomerName': ['Guest Customer' if rid == 0 else 'Customer ' + str(int(rid)) for rid in unique_cust['Customer ID']],
    'CustomerPhone': ['62812-{:04d}-{:04d}'.format(np.random.randint(1000,9999), np.random.randint(1000,9999)) for _ in range(len(unique_cust))]
})

cust_map = dict(zip(unique_cust['Customer ID'], ms_customer['CustomerID']))

# 5. Map Items
unique_items = df[['StockCode', 'Description', 'Price']].drop_duplicates(subset=['StockCode'])
item_stock = pd.DataFrame({
    'StockCode': ['I{:06d}'.format(i+1) for i in range(len(unique_items))],
    'StoreID': 'S000001',
    'Description': unique_items['Description'].str[:100],
    'Price': unique_items['Price'], 
    'StockCount': 1000
})
item_map = dict(zip(unique_items['StockCode'], item_stock['StockCode']))

# 6. Map Invoices
unique_inv = df[['Invoice', 'Customer ID', 'InvoiceDate']].drop_duplicates(subset=['Invoice'])
invoice_tab = pd.DataFrame({
    'InvoiceID': ['O{:06d}'.format(i+1) for i in range(len(unique_inv))],
    'CustomerID': unique_inv['Customer ID'].map(cust_map),
    'InvoiceDate': pd.to_datetime(unique_inv['InvoiceDate'])
})
inv_map = dict(zip(unique_inv['Invoice'], invoice_tab['InvoiceID']))

# 7. TransactionDetail
df['InvoiceID'] = df['Invoice'].map(inv_map)
df['NewStockCode'] = df['StockCode'].map(item_map)
transaction_detail = df.groupby(['InvoiceID', 'NewStockCode']).agg({'Quantity': 'sum'}).reset_index()
transaction_detail.columns = ['InvoiceID', 'StockCode', 'Quantity']

# 8. Create Store Table
ms_store = pd.DataFrame({
    'StoreID': ['S000001'], 
    'StoreName': ['Main Retail Store']
})

# 9. Export Files
print("Saving")
ms_country.to_csv('MsCountry.csv', index=False)
ms_store.to_csv('MsStore.csv', index=False)
ms_customer[['CustomerID', 'CountryID', 'CustomerName', 'CustomerPhone']].to_csv('MsCustomer.csv', index=False)
item_stock[['StockCode', 'StoreID', 'Description', 'Price', 'StockCount']].to_csv('ItemStock.csv', index=False)
invoice_tab[['InvoiceID', 'CustomerID', 'InvoiceDate']].to_csv('Invoice.csv', index=False)

# divide transaction_detail into 5 parts for easier import
chunks = np.array_split(transaction_detail, 5)

for i, chunk in enumerate(chunks):
    filename = f'TransactionDetail_Part{i+1}.csv'
    print(f"Saving {filename}")
    chunk.to_csv(filename, index=False)

print("Success!")