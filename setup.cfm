<!--- Reset Database Script --->
<cfparam name="url.confirm" default="">

<!--- Only execute if confirmed --->
<cfif url.confirm eq "yes">
    <cftry>
        <!--- Create orders table if it doesn't exist --->
        <cfquery datasource="#application.datasource#">
            CREATE TABLE IF NOT EXISTS orders (
                order_id INTEGER PRIMARY KEY AUTOINCREMENT,
                customer_name VARCHAR(100) NOT NULL,
                order_date DATE NOT NULL,
                total_amount DECIMAL(10, 2) NOT NULL,
                status VARCHAR(50) NOT NULL,
                created_date DATETIME DEFAULT CURRENT_TIMESTAMP,
                updated_date DATETIME
            )
        </cfquery>

        <!--- Delete all existing orders --->
        <cfquery datasource="#application.datasource#">
            DELETE FROM orders
        </cfquery>

        <!--- Insert 10 test orders --->
        <cfquery datasource="#application.datasource#">
            INSERT INTO orders (customer_name, order_date, total_amount, status, created_date)
            VALUES
            ('John Smith', '2025-01-15', 299.99, 'shipped', '2025-01-15 10:30:00'),
            ('Sarah Johnson', '2025-01-16', 149.50, 'pending', '2025-01-16 14:22:00'),
            ('Mike Wilson', '2025-01-17', 89.99, 'processing', '2025-01-17 09:15:00'),
            ('Lisa Davis', '2025-01-18', 199.99, 'delivered', '2025-01-18 16:45:00'),
            ('Tom Brown', '2025-01-19', 349.99, 'cancelled', '2025-01-19 11:30:00'),
            ('Jennifer Lee', '2025-01-20', 75.25, 'pending', '2025-01-20 13:15:00'),
            ('David Martinez', '2025-01-21', 425.00, 'shipped', '2025-01-21 08:45:00'),
            ('Amanda Garcia', '2025-01-22', 189.99, 'processing', '2025-01-22 15:30:00'),
            ('Robert Chen', '2025-01-23', 99.95, 'delivered', '2025-01-23 12:00:00'),
            ('Michelle Taylor', '2025-01-24', 275.50, 'pending', '2025-01-24 16:20:00')
        </cfquery>

        <cfset resetSuccess = true>
        <cfset message = "Database setup successful!">

        <cfcatch>
            <cfdump var="#cfcatch#" abort>
            <cfset resetSuccess = false>
            <cfset message = "Error configuring database: #cfcatch.message#">
        </cfcatch>
    </cftry>
</cfif>

<!DOCTYPE html>
<html>
<head>
    <title>Database Setup</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
            background-color: #f5f5f5;
        }
        .container {
            background: white;
            padding: 20px;
            border-radius: 5px;
            max-width: 600px;
            margin: 0 auto;
        }
        .warning {
            background: #fff3cd;
            color: #856404;
            padding: 15px;
            border: 1px solid #ffeaa7;
            border-radius: 4px;
            margin: 20px 0;
        }
        .success {
            background: #d4edda;
            color: #155724;
            padding: 15px;
            border: 1px solid #c3e6cb;
            border-radius: 4px;
            margin: 20px 0;
        }
        .error {
            background: #f8d7da;
            color: #721c24;
            padding: 15px;
            border: 1px solid #f5c6cb;
            border-radius: 4px;
            margin: 20px 0;
        }
        .btn {
            padding: 10px 20px;
            margin: 10px 5px;
            border: none;
            border-radius: 4px;
            text-decoration: none;
            display: inline-block;
            cursor: pointer;
        }
        .btn-danger {
            background: #dc3545;
            color: white;
        }
        .btn-secondary {
            background: #6c757d;
            color: white;
        }
        .btn-primary {
            background: #007bff;
            color: white;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>Legacy Talk Database Setup</h1>

        <p>This script will create the necessary SQLite table and records to run the demo. <strong>You can re-run the setup at any time to start over.</strong></p>

        <cfif isDefined("resetSuccess")>
            <cfif resetSuccess>
                <div class="success">
                    ✅ <cfoutput>#message#</cfoutput>
                </div>
            <cfelse>
                <div class="error">
                    ❌ <cfoutput>#message#</cfoutput>
                </div>
                <p>
                    <a href="setup.cfm" class="btn btn-secondary">Try Again</a>
                </p>
            </cfif>
        <cfelse>
            <p>
                <a href="setup.cfm?confirm=yes" class="btn btn-danger"
                   onclick="return confirm('Are you sure you want to reset the database? This will delete ALL existing orders!')">
                    Setup Database
                </a>
            </p>
        </cfif>

        <hr>
        <p style="text-align: center; color: #666; font-size: 12px;">
            Database Reset Utility | <a href="index.cfm">Go to Orders</a>
        </p>
    </div>
</body>
</html>