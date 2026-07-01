import os
import sqlite3
import openpyxl
import datetime
import time

excel_path = "Online Retail.xlsx"
db_path = "online_retail.db"
table_name = "online_retail"

def load_data():
    start_time = time.time()
    print(f"Opening Excel file: {excel_path} in read-only mode...")
    
    if not os.path.exists(excel_path):
        print(f"Error: {excel_path} not found.")
        return
        
    wb = openpyxl.load_workbook(excel_path, read_only=True)
    if "Online Retail" in wb.sheetnames:
        sheet = wb["Online Retail"]
    else:
        sheet = wb.active
        
    print(f"Active sheet: {sheet.title}")
    
    # Connect to SQLite
    print(f"Connecting to SQLite database: {db_path}...")
    conn = sqlite3.connect(db_path)
    cursor = conn.cursor()
    
    # Drop table if exists
    cursor.execute(f"DROP TABLE IF EXISTS {table_name}")
    
    # Schema Definition
    cursor.execute(f"""
        CREATE TABLE {table_name} (
            InvoiceNo TEXT,
            StockCode TEXT,
            Description TEXT,
            Quantity INTEGER,
            InvoiceDate TEXT,
            UnitPrice REAL,
            CustomerID INTEGER,
            Country TEXT
        )
    """)
    conn.commit()
    
    rows = sheet.iter_rows(values_only=True)
    header = next(rows)
    print("Columns found in Excel:", header)
    
    # Insert in chunks of 10000 rows
    chunk = []
    chunk_size = 10000
    total_loaded = 0
    
    insert_query = f"""
        INSERT INTO {table_name} 
        (InvoiceNo, StockCode, Description, Quantity, InvoiceDate, UnitPrice, CustomerID, Country)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    """
    
    # Optimize SQLite settings for fast load
    cursor.execute("PRAGMA synchronous = OFF")
    cursor.execute("PRAGMA journal_mode = MEMORY")
    
    print("Loading rows into SQLite in batches...")
    for row in rows:
        if not any(row):  # skip completely empty rows
            continue
            
        inv_no = str(row[0]) if row[0] is not None else None
        stock_code = str(row[1]) if row[1] is not None else None
        desc = str(row[2]) if row[2] is not None else None
        qty = int(row[3]) if row[3] is not None else 0
        
        inv_date = row[4]
        if isinstance(inv_date, datetime.datetime):
            inv_date_str = inv_date.strftime("%Y-%m-%d %H:%M:%S")
        elif inv_date is not None:
            inv_date_str = str(inv_date)
        else:
            inv_date_str = None
            
        price = float(row[5]) if row[5] is not None else 0.0
        
        try:
            cust_id = int(float(row[6])) if row[6] is not None else None
        except ValueError:
            cust_id = None
            
        country = str(row[7]) if row[7] is not None else None
        
        chunk.append((inv_no, stock_code, desc, qty, inv_date_str, price, cust_id, country))
        
        if len(chunk) >= chunk_size:
            cursor.executemany(insert_query, chunk)
            conn.commit()
            total_loaded += len(chunk)
            print(f"Loaded {total_loaded} rows...")
            chunk = []
            
    if chunk:
        cursor.executemany(insert_query, chunk)
        conn.commit()
        total_loaded += len(chunk)
        print(f"Loaded {total_loaded} rows...")
        
    # Create indexes for faster analytical querying
    print("Creating indexes on InvoiceNo, StockCode, CustomerID, InvoiceDate...")
    cursor.execute(f"CREATE INDEX idx_invoice ON {table_name} (InvoiceNo)")
    cursor.execute(f"CREATE INDEX idx_customer ON {table_name} (CustomerID)")
    cursor.execute(f"CREATE INDEX idx_date ON {table_name} (InvoiceDate)")
    
    # Create view 'sales' for easy query compatibility
    print("Creating view 'sales' for queries.sql compatibility...")
    cursor.execute(f"CREATE VIEW IF NOT EXISTS sales AS SELECT * FROM {table_name}")
    
    conn.commit()
    
    # Print verify count
    cursor.execute(f"SELECT COUNT(*) FROM {table_name}")
    count = cursor.fetchone()[0]
    print(f"Database successfully loaded. Total rows in table: {count}")
    
    conn.close()
    wb.close()
    
    end_time = time.time()
    print(f"Process completed in {end_time - start_time:.2f} seconds.")

if __name__ == "__main__":
    load_data()
