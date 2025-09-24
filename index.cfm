<cfparam name="form.action" default="">
<cfparam name="form.orderID" default="">
<cfparam name="form.newStatus" default="">

<!--- Delete Order Action --->
<cfif form.action eq "delete" AND len(form.orderID)>
    <cfquery datasource="#application.datasource#">
        DELETE FROM orders
        WHERE order_id = <cfqueryparam value="#form.orderID#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cfset session.message = "Order #form.orderID# has been deleted successfully!">
    <cflocation url="index.cfm" addtoken="false">
</cfif>

<!--- Change Status Action --->
<cfif form.action eq "changestatus" AND len(form.orderID) AND len(form.newStatus)>
    <cfquery datasource="#application.datasource#">
        UPDATE orders
        SET status = <cfqueryparam value="#form.newStatus#" cfsqltype="cf_sql_varchar">,
            updated_date = <cfqueryparam value="#Now()#" cfsqltype="cf_sql_timestamp">
        WHERE order_id = <cfqueryparam value="#form.orderID#" cfsqltype="cf_sql_integer">
    </cfquery>
    <cfset session.message = "Order #form.orderID# status changed to #form.newStatus#!">
    <cflocation url="index.cfm" addtoken="false">
</cfif>

<!--- Get Orders Data --->
<cfquery name="getOrders" datasource="#application.datasource#">
    SELECT order_id, customer_name, order_date, total_amount, status, created_date
    FROM orders
    ORDER BY order_date DESC, order_id DESC
</cfquery>

<!DOCTYPE html>
<html>
<head>
    <title>Legacy Order Management System</title>
    <style type="text/css">
        body {
            font-family: Arial, sans-serif;
            background-color: #f5f5f5;
            margin: 20px;
        }
        .header {
            background-color: #4F9890;
            color: white;
            padding: 15px;
            text-align: center;
            margin-bottom: 20px;
            animation: flashColors 2s infinite;
        }

        @keyframes flashColors {
            0% { background-color: #E2E8F0; color: #167A32; transform: scale(1); }
            25% { background-color: #B22222; color: #E2E8F0; transform: scale(1.05); }
            50% { background-color: #167A32; color: #B22222; transform: scale(1.1); }
            75% { background-color: #555555; color: #E2E8F0; transform: scale(1.05); }
            100% { background-color: #E2E8F0; color: #167A32; transform: scale(1); }
        }

        .message {
            background-color: #90EE90;
            padding: 10px;
            margin: 10px 0;
            border: 1px solid #006400;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background-color: white;
        }
        th, td {
            border: 1px solid #B22222;
            padding: 8px;
            text-align: left;
        }
        th {
            background-color: #B22222;
            color: white;
        }
        .status-pending { 
            color: #FFA500; 
            font-weight: bold; 
        }
        .status-shipped { 
            color: #167A32; 
            font-weight: bold; 
        }
        .status-cancelled { 
            color: #B22222; 
            font-weight: bold; 
        }
        .action-buttons { 
            white-space: nowrap; 
        }
        .btn {
            padding: 5px 10px;
            margin: 2px;
            border: none;
            cursor: pointer;
            font-size: 12px;
        }
        .btn-delete { 
            background-color: #B22222; 
            color: white; 
        }
        .btn-status { 
            background-color: #4F9890; 
            color: white; 
        }
        .footer {
            margin-top: 20px;
            text-align: center;
            color: #555555;
            font-size: 12px;
        }
    </style>

    <script type="text/javascript">
        function confirmDelete(orderID, customerName) {
            if (confirm('Are you sure you want to delete Order #' + orderID + ' for ' + customerName + '?')) {
                document.getElementById('actionForm').action.value = 'delete';
                document.getElementById('actionForm').orderID.value = orderID;
                document.getElementById('actionForm').submit();
            }
        }

        function changeStatus(orderID, currentStatus) {
            var statusOptions = ['pending', 'processing', 'shipped', 'delivered', 'cancelled'];
            var newStatus = prompt('Enter new status for Order #' + orderID + ':\n\nAvailable options: ' + statusOptions.join(', '), currentStatus);

            if (newStatus != null && newStatus != '' && newStatus != currentStatus) {
                if (statusOptions.indexOf(newStatus.toLowerCase()) > -1) {
                    document.getElementById('actionForm').action.value = 'changestatus';
                    document.getElementById('actionForm').orderID.value = orderID;
                    document.getElementById('actionForm').newStatus.value = newStatus.toLowerCase();
                    document.getElementById('actionForm').submit();
                } else {
                    alert('Invalid status! Please use one of: ' + statusOptions.join(', '));
                }
            }
        }

        function highlightRow(row) {
            row.style.backgroundColor = '#ffffcc';
        }

        function unhighlightRow(row) {
            row.style.backgroundColor = '';
        }
    </script>
</head>
<body>
    <div class="header">
        <h1>📦 Legacy Order Management System</h1>
        <p>Total Orders: <cfoutput>#getOrders.recordCount#</cfoutput> | Last Updated: <cfoutput>#DateFormat(Now(), "mm/dd/yyyy")# #TimeFormat(Now(), "h:mm tt")#</cfoutput></p>
    </div>

    <!--- Display Messages --->
    <cfif isDefined("session.message")>
        <div class="message">
            <cfoutput>#session.message#</cfoutput>
        </div>
        <cfset structDelete(session, "message")>
    </cfif>

    <!--- Hidden Form for Actions --->
    <form id="actionForm" method="post" action="index.cfm" style="display: none;">
        <input type="hidden" name="action" value="">
        <input type="hidden" name="orderID" value="">
        <input type="hidden" name="newStatus" value="">
    </form>

    <!--- Orders Table --->
    <table>
        <thead>
            <tr>
                <th>Order ID</th>
                <th>Customer Name</th>
                <th>Order Date</th>
                <th>Total Amount</th>
                <th>Status</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <cfif getOrders.recordCount GT 0>
                <cfloop query="getOrders">
                    <tr onmouseover="highlightRow(this)" onmouseout="unhighlightRow(this)">
                        <td><cfoutput>#order_id#</cfoutput></td>
                        <td><cfoutput>#customer_name#</cfoutput></td>
                        <td><cfoutput>#DateFormat(order_date, "mm/dd/yyyy")#</cfoutput></td>
                        <td><cfoutput>$#NumberFormat(total_amount, "999,999.99")#</cfoutput></td>
                        <td>
                            <span class="status-<cfoutput>#status#</cfoutput>">
                                <cfoutput>#UCase(status)#</cfoutput>
                            </span>
                        </td>
                        <td class="action-buttons">
                            <button type="button" class="btn btn-status"
                                    onclick="changeStatus(<cfoutput>#order_id#</cfoutput>, '<cfoutput>#status#</cfoutput>')">
                                Change Status
                            </button>
                            <button type="button" class="btn btn-delete"
                                    onclick="confirmDelete(<cfoutput>#order_id#</cfoutput>, '<cfoutput>#JSStringFormat(customer_name)#</cfoutput>')">
                                Delete
                            </button>
                        </td>
                    </tr>
                </cfloop>
            <cfelse>
                <tr>
                    <td colspan="6" style="text-align: center; font-style: italic; color: #999;">
                        No orders found in the system.
                    </td>
                </tr>
            </cfif>
        </tbody>
    </table>

    <script type="text/javascript">
        // Set start time for page rendering calculation
        <cfset request.startTime = GetTickCount()>

        // Legacy inline JavaScript for additional functionality
        window.onload = function() {
            console.log('Orders page loaded with ' + <cfoutput>#getOrders.recordCount#</cfoutput> + ' orders');

            // Auto-refresh every 5 minutes (legacy pattern)
            setTimeout(function() {
                return;
                if (confirm('Auto-refresh: Would you like to reload the orders?')) {
                    window.location.reload();
                }
            }, 300000);
        };

        // Legacy browser compatibility check
        if (navigator.userAgent.indexOf('MSIE') > -1) {
            alert('Warning: You are using Internet Explorer. Some features may not work properly.');
        }
    </script>

    <div class="footer">
        <p>Legacy Order System v1.0 | Powered by ColdFusion |
        <cfoutput>Page rendered in #GetTickCount() - request.startTime# ms</cfoutput></p>
    </div>
</body>
</html>