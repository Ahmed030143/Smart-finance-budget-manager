Finora - Smart Finance App
This app has been built using Flutter and is used to allow users to record finances, control expenditure, set budgets and define savings aims. It offers functionality to analyse financial data and provide automatic analysis.

Overview

Finora is a smart finance app which combines many elements together to allow users to easily analyse and control their finances. Users may enter financial information and can then view their account balance. Budgets can be controlled and savings can be planned for.
There is a dashboard, with access to transaction details, analysis, budgets, bill alerts and tailored financial advice.

To summarise, Finora allows individuals to better analyse and control their financial situation.
Features
1. User Login
Login and sign up functionality.
Validation on sign-up and login screens.
Log-out, allowing a user to change their account.
In-app user accounts.
2. Dashboard
Summary of income and expenditure information.
Automatic calculation of account balance.
Budget usage analysis.
Recent transaction information.
Upcoming bills.
Automatic financial analysis.
3. Income and Expenditure
Enter income and/or expenditure.
Update income and/or expenditure items.
Delete (with undo functionality) income and/or expenditure items.
Categorise income and/or expenditure.
Enter dates and/or add notes to income and/or expenditure items.
Automatic account balance calculation.
4. Transactions
Access to entered income and/or expenditure.
Search for specific transaction(s), by category and/or note.
Separate income and expenditure.
Analyse expenditure by category.
See the value and date of each transaction.
5. Budgets
Define an overall monthly budget.
Define and modify sub-budgets per category.
Analyse budget usage.
Identify warning and overage budget situations.
Define budget alert criteria.
6. Bill Alerts
Establish bespoke bill alerts.
Enter bill title, value and due date.
Alerts can be for single or regular bills.
Recognise both past due and soon due bills.
Record payment of bills as expenditure.
Automatically update regular bills to their next due date.
7. Savings Aims
Establish savings aims.
Specify desired savings value.
Contribute to savings aims.
Analyse savings.
Recognise completed savings aims and associated savings values.
8. Financial Analysis
Review financial analysis on a weekly and monthly basis.
Analyse overall income and expenditure.
Show how expenditure is allocated across different categories.
Present expenditure information in a donut graph.
Provide a 7 day bar graph to show recent expenditure trends.
View financial analysis.
9. Financial Analysis
Recognise expenditure categories nearing their budget.
Identify over expenditure.
Analyse monthly savings rate.
Provide suggestions for further savings.
Show forthcoming bills.
Note: Financial analysis is currently produced using a set of defined formulae and rules. There is currently no integration with external AI or machine learning technology.
10. Personalisation
Choice of light and dark mode.
Ability to alter user name.
Choice of currency type.
Definition of budget alerts.
Ability to amend alert criteria.
Personalisation of bill alert settings.
Log-out and account switching functionality.
11. Report Functionality
Access to financial analysis.
Production of analysed financial information in text format.
Export transaction data in CSV format.
Copy text and CSV data to the system clipboard.
Paste CSV data into Microsoft Excel or Google Sheets.
Note: Whilst a PDF report can currently be viewed and text copied, there is no functionality to generate and download PDF reports. CSV data is also only copied to the system clipboard and not exported to file.
Technology
Technology Type Description --- | --- Flutter | Cross-platform development environment Dart | Language Material Design 3 | UI design CustomPainter | Graphical financial data representation StatefulWidget | App data handling Dart Collections | In-app data handling
Application Structure
Currently, the app is split into the following functional sections:
SmartFinanceApp – App and account functionality.
AuthScreen – Login and sign up functionality.
MainShell – Navigation and data handling.
TransactionFormSheet – Transaction entry and amendment.
Data Models – User, transaction, bill and savings aim and analysis Data Models.
Custom Chart Painters – Graphical financial data representation using Flutter Canvas.
In-app, in-memory data handling is used for both account and financial data.
Financial Categories
Expenditure
Food
Transport
Education
Bills
Shopping
Health
Other
Income
Salary
Allowance
Freelance
Other Income
Currency Options
Pakistani Rupee (Rs.)
US Dollar ($)
Euro (€)
British Pound (£)
UAE Dirham (AED)
Currently, only the symbol for the selected currency is altered. There is no live currency exchange functionality.
Getting Started
Requirements
An installed Flutter SDK.
Included with Flutter, there is also a Dart SDK.
Android Studio or Visual Studio Code.
An Android emulator, Android device or compatible desktop platform.
Installation
1. Clone the app’s GitHub repository:
```bash
git clone https://github.com/YOUR_USERNAME/finora-smart-finance-manager.git
```
2. Change to the relevant project folder:
```bash
cd finora-smart-finance-manager
```
3. Install project dependencies:
```bash
flutter pub get
```
4. Execute the app:
```bash
flutter run
```
Current App Constraints
Whilst the app is currently fully working, it utilises in-memory data handling.
There is currently no connection to a back-end server or cloud database.
User account data is not saved between sessions.
User login is locally based and is not securely configured for a production environment.
User passwords are stored in plain text within in-app memory.
There is no actual push notification or timer-based alert functionality.
PDF reports are only viewed and text copied. There is no functionality to generate and download PDF reports.
CSV reports are only copied to the system clipboard. There is no functionality to export CSV reports to file.
Currency exchange rate conversion is not undertaken.
Financial analysis is based on rules. There is no true AI financial analysis.
All of these can be enhanced in future by introducing secure login and password encryption, connecting to a cloud-based database, utilising notification facilities and implementing real report generation functionality.
Enhancements
Add integration with Firebase or Supabase.
Implement secure login process and password encryption.
Enable cloud-based synchronisation of financial data.
Add in-app database functionality (for example, SQLite or Hive).
Enable genuine PDF and Excel file generation.
Implement real push notifications for bill alerts.
Further financial analysis and graphical data representation.
Introduce AI to provide personalised financial advice.
Enable multi-device account synchronisation.
Project Aim
Finora aims to offer an easy to use and well structured financial management tool. This enables individuals to recognise expenditure behaviour, manage monthly expenditure, handle bill payments and work towards their savings aims.

License

This project is currently being worked on as an academic project. An appropriate open source license can then be added once decisions have been made regarding how the project will be distributed.


Finora – Manage Your Money. Plan effectively. Save intelligently.