# Nine. - Privacy Statement

**Application Version:** v1.2.2  
**Database Schema Version:** v1.2.0  
**Last Updated:** 2026-12-16

## Contents

- [Privacy Summary](#privacy-summary)
- [Information Stored](#information-stored)
- [Database Encryption and Credentials](#database-encryption-and-credentials)
- [Optional External Integrations](#optional-external-integrations)
- [Network Behavior and External Links](#network-behavior-and-external-links)
- [Cookies](#cookies)
- [Backups, Exports, and Retention](#backups-exports-and-retention)
- [Analytics, Crash Reporting, and Logging](#analytics-crash-reporting-and-logging)
- [User Responsibilities and Data Deletion](#user-responsibilities-and-data-deletion)
- [Third-Party Software](#third-party-software)
- [Changes to This Statement](#changes-to-this-statement)
- [Contact](#contact)

## Privacy Summary

Nine is a desktop application designed to operate on your computer. Information
entered or captured through the application is stored locally on that computer.
The current release does not use analytics, advertising, background telemetry, or
crash-reporting services.

- **Application data is stored locally.** Nine stores user-entered information
  primarily in a local database, with other application data in configuration,
  backup, document, or operating-system credential files.
- **Offline operation.** The main application workflow does not require a network
  connection.
- **You are in control.** You decide what to enter, back up, export or delete.

## Information Stored

### User and Business Information

Nine stores the information you enter so that you can manage your rental properties. Depending on how you use it, this
can include:

- Property details and expenses
- Tenant details, such as names, email addresses, phone numbers, dates of birth, identification numbers and emergency
  contacts
- Leases, invoices, payments, security deposits, inspections, repairs, checklists, notes and calendar events
- Documents you upload or generate, such as lease and receipt PDFs
- User accounts for the people who sign in to Nine (names, email addresses, and passwords stored as one-way hashes, not as
  readable text)
- Application and organization settings
- Generated reports, backups, diagnostic output, and encryption settings

### Local Storage

Most of this information is stored in a local SQLite database. Some application
data, generated documents, backups, and local configuration are stored as separate
files on the computer. Database encryption is optional; see
[Database Encryption and Credentials](#database-encryption-and-credentials) below.

## Database Encryption and Credentials

### Optional Database Encryption

Database encryption is optional. When you turn it on through **Application -> Manage
Database**, Nine encrypts the database with a password that you choose.

### Windows Credential Storage

- On Windows, Nine protects the password with the user's Windows Data Protection
  API (DPAPI) credentials and stores the protected value under `%APPDATA%\Nine`.
  It can normally be recovered only by the same Windows user on the same computer.

### Linux Credential Storage

- On Linux, Nine stores the password in the user's configured desktop keychain.

### Password Recovery

If the password and all recoverable copies are lost, the encrypted database cannot
be recovered. Keep the password in a safe place. If encryption is not enabled, the
database is protected only by the computer's file permissions and operating-system
security.

## Optional External Integrations

### Email and SMS

Email and SMS provider libraries are present in the current release, but no
current user workflow sends data through them. Nine does not currently send email
or text messages through the application.

If a future release enables an external integration, this statement will identify
the data sent, the purpose of the connection, and the third-party provider involved.

## Network Behavior and External Links

### Local Web Server

Nine runs a small web server on your computer. As with any local service, other
programs running on the computer can reach it. The Nine window is configured to
limit requests from the application to the local computer.

### External Links

Links to external websites, such as release notes and documentation, are handed to
your default web browser. When you open one, the browser connects to the website,
and the website's and browser's privacy practices apply. Email links are handed to
the default mail application if one is installed, and that application's privacy
practices apply.

## Cookies

### Session and Security Cookies

Nine uses a small number of cookies inside its own application window for signing in, keeping your session, and protecting
forms from forged requests. They stay on your computer and are not used for tracking.

## Backups, Exports, and Retention

### Backups and Exports

Backups, downloaded documents, and database exports are files on your computer.
Nine does not upload them. If you copy them to an external drive or a cloud storage
service, you decide where they go and are responsible for protecting them.

### Retention

Information remains in the database until you archive or delete it. Archived or
deleted data may remain in older backups until those backups are removed.

## Analytics, Crash Reporting, and Logging

### Analytics and Crash Reporting

- Nine does not use analytics, advertising, behavioral tracking, or crash-reporting
  services.
- It does not check for updates in the background.

### Diagnostic Logging

- When Nine is launched from a terminal, it may write operational and error
  information to standard output. Nine does not upload that output.

### Data Sharing

- Nine does not sell, rent, or share application information.

## User Responsibilities and Data Deletion

### User Responsibilities

If you use Nine to keep information about tenants and applicants, you may have legal obligations for how you collect, store,
and protect that information. Nine gives you the tools (local storage, optional encryption, backups, and archive or delete),
but you decide how to use them. Good practice includes:

- **Turning on database encryption and using a strong password**
- **Keeping your computer's operating system up-to-date and disk protected**
- **Keeping backups in a safe place, and removing ones you no longer need**
- **Archiving or deleting records you no longer need to keep**

### Data Deletion

To remove all Nine data from a computer, uninstall Nine and then delete its data folder as described in the [Installation Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Install-Guide.md). Deleting records inside Nine removes them from the database, and deleted records
may still exist in older backups until you delete those too. For more information on how to completely remove Nine from your computer, refer to the [Installation Guide](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Install-Guide.md).

## Third-Party Software

### Included Components

Nine includes third-party components that provide application functionality. See
[Third-Party Licensing Notices](https://github.com/xnodeoncode/Nine/blob/main/Documentation/Third-Party-Licensing-Notices.md),
or the **Third-Party Licenses** page in the application, for the component list and
licenses. Nine does not enable telemetry or data collection from these components
merely by including them.

## Changes to This Statement

### Future Changes

If a future version of Nine changes how it handles information, for example by adding an optional feature that connects
to the internet, this statement will be updated and the version at the top will change. The statement installed with the
application describes the version you are running.

## Contact

### Privacy Questions

Questions about this statement can be sent to
[cisguru@outlook.com](mailto:cisguru@outlook.com?subject=Nine%20Support%20-%20Privacy%20Statement).

**This statement is informational and is not legal advice.**

---

**Start with Nine.** <img src="https://raw.githubusercontent.com/xnodeoncode/Nine/main/Documentation/images/icons/house.svg" width="16" height="16" alt="">
