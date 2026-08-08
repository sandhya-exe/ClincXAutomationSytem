# ClinicX Automation System

A multi-role clinic management web application built with **ASP.NET MVC 5** and **Entity Framework 6**, designed to automate the day-to-day operations of a clinic — from patient registration and appointment scheduling to drug inventory management and supplier procurement.

---

## Table of Contents

- [Overview](#overview)
- [Tech Stack](#tech-stack)
- [User Roles & Credentials](#user-roles--credentials)
- [Features](#features)
  - [Public / Home](#public--home)
  - [Authentication](#authentication)
  - [Admin](#admin)
  - [Patient](#patient)
  - [Physician](#physician)
  - [Chemist](#chemist)
  - [Supplier](#supplier)
- [Data Models](#data-models)
- [Database](#database)
- [NuGet Packages](#nuget-packages)
- [Getting Started](#getting-started)
- [Folder Structure](#folder-structure)

---

## Overview

**ClinicX** is a clinic automation platform that connects five types of stakeholders:

| Role | Responsibility |
|------|----------------|
| **Admin** | Manages all entities — patients, physicians, chemists, suppliers; assigns physicians to appointments |
| **Patient** | Books and cancels appointments, views medical advice & prescriptions, updates profile, logs symptoms, views medical history & reports |
| **Physician** | Reviews appointments, writes advice and prescriptions, marks appointments complete |
| **Chemist** | Manages drug inventory with stock/expiry alerts, raises purchase orders to suppliers |
| **Supplier** | Accepts, rejects, or fulfils purchase order lines from the clinic chemist |

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| **Language** | C# (.NET Framework 4.8) |
| **Web Framework** | ASP.NET MVC 5.2.9 |
| **View Engine** | Razor (`.cshtml`) |
| **ORM** | Entity Framework 6.4.4 (Database-First) |
| **Database** | Microsoft SQL Server / LocalDB (`ClinicDB`) |
| **Authentication** | ASP.NET Forms Authentication + `[Authorize]` on all protected controllers |
| **Session Management** | ASP.NET Session (`HttpSessionState` — `CurrentUserModel`) |
| **Front-end CSS** | Bootstrap 5.3.3 (CDN) |
| **Front-end JS** | jQuery 3.7.1, Bootstrap Bundle JS |
| **Validation** | jQuery Validation 1.21.0 + Microsoft Unobtrusive Validation 4.0.0 |
| **Icons** | Font Awesome 5.15.4 (CDN) |
| **Compiler** | Roslyn (`Microsoft.CodeDom.Providers.DotNetCompilerPlatform` 2.0.1) |

---

## User Roles & Credentials

All protected controllers require login. Unauthenticated requests are redirected to `/SecurityCredI/Login`.

| Role | Username | Password |
|------|----------|----------|
| **Admin** | `admin` | `admin@123` |
| **Physician** | `Arju@ClinicB` | `Arju0101` |
| **Patient** | `9@ClinicB` | `90101` |
| **Chemist** | `Deep@ClinicB` | `Deep0101` |
| **Supplier** | `Medi@ClinicB` | `Medi0101` |

> A **? (help) icon** in the navbar shows all demo credentials in a modal on any page.

**Credential generation rules (for new records created by Admin):**

| Role | Username format | Password format |
|------|-----------------|-----------------|
| Physician | `first4chars@ClinicB` | `first4chars` + `ddMM` |
| Patient | `(nameLen-1)@ClinicB` | `(nameLen-1)` + `ddMM` |
| Chemist | `first4chars@ClinicB` | `first4chars` + `ddMM` |
| Supplier | `first4chars@ClinicB` | `first4chars` + `ddMM` |

---

## Features

### Public / Home

- **Landing page** — clinic introduction with banner imagery
- **Features page** — highlights system capabilities
- **Services page** — clinic services overview
- **Drug catalogue** — publicly browsable drug list with name, description, price, stock, and expiry
- **Support page** — help and contact information
- **Contact Us page** — clinic contact details
- **Demo credentials modal** — `?` icon in navbar shows login credentials for all roles

### Authentication

- **Login** (`/SecurityCredI/Login`) — username/password authentication; session stores `CurrentUserModel` with role, username, and reference ID
- **Logout** — clears authentication cookie and redirects to login
- **Self-registration** (`/Register/Register`) — new patients register; account starts as `INACTIVE` pending admin approval
- **Route protection** — `[Authorize]` applied at class level on all role controllers; unauthenticated hits redirect to login automatically

### Admin

**Dashboard** (`/Admin/Index`) — summary stat cards:
- Total Patients · Total Physicians · Pending Appointments
- Total Drugs · Low-Stock Drugs (highlighted red if > 0) · Total Suppliers

**Physicians** — Create, View (paginated, 10/page), Edit, Delete; auto-generates login credentials on creation  
**Patients** — Create, View (paginated), Edit, Delete, Activate registered patients; auto-generates login credentials  
**Chemists** — Create, View, Edit, Delete; auto-generates login credentials  
**Suppliers** — Create, View, Edit, Delete; auto-generates login credentials  
**Appointments** — View all appointments; **assign a physician** to any pending appointment via inline dropdown → status changes to `CONFIRMED`

### Patient

- **Dashboard** (`/Patient/Index`) — personalised greeting and navigation hub
- **Book Appointment** — submit requests with date, criticality (`LOW`/`MED`/`HIGH`), reason, notes; status defaults to `Pending`
- **View Appointments** — tabbed view separating **upcoming** vs **past**; **Cancel** button on `PENDING` appointments (with confirmation prompt)
- **View Advice & Prescriptions** — see medical advice from physician; toggle to show/hide drug prescriptions per advice record; **Print Prescription** button (browser print, formatted for A4)
- **Medical History & Reports** (`/Patient/ViewHistory`) — two cards: Medical History (artifacts + notes) and Reports (type, date, details)
- **Edit Profile** — update name, contact, email, address
- **Symptoms** (`/Patient/AddViewHistory`) — select symptoms from a categorised checklist; stored and visible to the assigned physician

### Physician

- **Dashboard** (`/Physician/Index`) — greeting and navigation
- **View Appointments** (`/Physician/ViewAppointment`) — paginated list of all appointments assigned to the logged-in physician; **Mark Complete** button on `CONFIRMED` rows → status becomes `COMPLETED`
- **Create Advice** — write a consultation note for a patient appointment; add multiple drug prescriptions inline using a dynamic partial-view form
- **View Advice** — review previously written advice; toggle drug prescription details; **Print Prescription** button
- **Patient Details** — view a patient's reported symptom history grouped by category

### Chemist

- **Dashboard** (`/Chemist/Index`) — alert banners:
  - 🔴 Out-of-stock drugs count
  - 🟡 Drugs expiring within 90 days
  - ⚫ Already-expired drugs
- **Drug Management** — full CRUD for the drug catalogue (paginated, 10/page); expiry date validation prevents past dates
- **Create Purchase Order** — select a supplier and add multiple drug lines dynamically
- **View Purchase Orders** — all raised POs with supplier and drug-line details

### Supplier

- **Dashboard** (`/Supplier/Index`) — navigation hub
- **View Pending Orders** — all non-supplied order lines for the logged-in supplier with three action buttons per line:
  - ✅ **Accept** — marks line as `Accepted`
  - ❌ **Reject** — marks line as `Rejected` (with confirmation)
  - 📦 **Supplied** — marks line as `Supplied`
- **View Supplied Orders** — history of all fulfilled order lines

---

## Data Models

```
patient ──< Appointment >── physician
patient ──< PatientSymptom >── symptom
patient ──< patientHistory
patient ──< patientReport
Appointment ──< advice ──< prescription >── drug
supplier ──< POHeader ──< PODrugLine >── drug
User (UserId, UserName, Password, Role, ReferenceId)
chemist
```

Key relationships:
- A **patient** can have many **Appointments**; each Appointment is optionally assigned to a **physician**
- A **physician** creates **advice** records linked to an Appointment, each with one or more **prescriptions** (linking to a **drug**)
- A **chemist** raises **POHeaders** (purchase orders) against a **supplier**, with individual **PODrugLines** per drug
- A **supplier** manages the fulfilment status (`Pending` → `Accepted` / `Rejected` → `Supplied`) of each **PODrugLine**

---

## Database

The project uses **Entity Framework 6 Database-First** with an `.edmx` model file. The `DbContext` class is `ClinicDBEntitiess`. The connection string targets `(localdb)\MSSQLLocalDB` → `ClinicDB`.

### Tables (15)

| Table | Description |
|-------|-------------|
| `patients` | Patient demographics and account status |
| `physicians` | Physician profiles and specialisation |
| `chemists` | Chemist staff records |
| `suppliers` | Drug supplier records |
| `Appointment` | Clinic appointments linking patients and physicians; Status: `PENDING` / `CONFIRMED` / `COMPLETED` |
| `advice` | Physician consultation notes per appointment |
| `prescription` | Drug prescriptions linked to advice records |
| `drugs` | Drug catalogue with pricing, stock (`YES`/`NO`), and expiry |
| `symptoms` | Master list of 33 symptoms across 7 categories |
| `PatientSymptoms` | Patient–symptom associations |
| `patientHistory` | Patient historical medical artifacts and notes |
| `patientReports` | Patient diagnostic reports with type, date, and details |
| `POHeaders` | Purchase order headers |
| `PODrugLines` | PO line items per drug; Status: `Pending` / `Accepted` / `Rejected` / `Supplied` |
| `User` | System user credentials and role mapping |

### Check Constraints

| Table | Column | Allowed Values |
|-------|--------|----------------|
| `Appointment` | `Status` | `PENDING`, `CONFIRMED`, `COMPLETED` |
| `Appointment` | `Criticality` | `LOW`, `MED`, `HIGH` |
| `drugs` | `Stock` | `YES`, `NO` |
| `patients` | `gender` | `MALE`, `FEMALE`, `OTHER` |
| `patients` | `status` | `ACTIVE`, `INACTIVE` |
| `PODrugLine` | `orderStatus` | `Pending`, `Accepted`, `Rejected`, `Supplied` |

---

## NuGet Packages

| Package | Version | Purpose |
|---------|---------|---------|
| `EntityFramework` | 6.4.4 | ORM / database access |
| `Microsoft.AspNet.Mvc` | 5.2.9 | ASP.NET MVC web framework |
| `Microsoft.AspNet.Razor` | 3.2.9 | Razor view engine |
| `Microsoft.AspNet.WebPages` | 3.2.9 | Web pages helpers |
| `jQuery` | 3.7.1 | Client-side scripting |
| `jQuery.Validation` | 1.21.0 | Client-side form validation |
| `Microsoft.jQuery.Unobtrusive.Validation` | 4.0.0 | Unobtrusive MVC validation bridge |
| `Microsoft.CodeDom.Providers.DotNetCompilerPlatform` | 2.0.1 | Roslyn compiler support |
| `Microsoft.Web.Infrastructure` | 2.0.0 | Web infrastructure helpers |

CDN dependencies (loaded in `_Layout.cshtml`):
- **Bootstrap 5.3.3** — responsive grid and UI components
- **Font Awesome 5.15.4** — icons

---

## Getting Started

### Prerequisites

- Visual Studio 2019 / 2022
- .NET Framework 4.8
- SQL Server (LocalDB — ships with Visual Studio)

### Setup Steps

1. **Clone / open** the solution `ClinicXAutomationSystem.sln` in Visual Studio.

2. **Restore NuGet packages** — right-click solution → *Restore NuGet Packages*, or run:
   ```
   nuget restore ClinicXAutomationSystem.sln
   ```

3. **Create the database** — run the single all-in-one script against LocalDB:
   ```
   sqlcmd -S "(localdb)\MSSQLLocalDB" -i "ClinicX_Setup.sql"
   ```
   This creates `ClinicDB`, all 15 tables, constraints, and inserts all seed data (physicians, patients, drugs, appointments, prescriptions, history, reports, purchase orders, and all user credentials).

4. **Verify `Web.config`** — the connection string should already point to LocalDB:
   ```xml
   <add name="ClinicDBEntitiess"
        connectionString="...data source=(localdb)\MSSQLLocalDB;initial catalog=ClinicDB;..." />
   ```

5. **Build** the solution (`Ctrl+Shift+B`).

6. **Run** (`F5`) — application starts at `http://localhost:55351/Home/Index`.

7. **Log in** using any demo credential (visible via the `?` icon in the navbar):
   - Admin: `admin` / `admin@123`
   - Physician: `Arju@ClinicB` / `Arju0101`
   - Patient: `9@ClinicB` / `90101`
   - Chemist: `Deep@ClinicB` / `Deep0101`
   - Supplier: `Medi@ClinicB` / `Medi0101`

### SQL File

Run `ClinicX_Setup.sql` — single file that creates `ClinicDB`, all 15 tables, constraints, and all seed data.

---

## Folder Structure

```
ClinicXAutomationSystem/
├── App_Start/
│   └── RouteConfig.cs              # Default MVC routing (Home/Index)
├── Content/
│   ├── Site.css                    # Custom application styles
│   ├── bootstrap*.css              # Bootstrap CSS variants
│   └── images/                     # All application image assets
├── Controllers/
│   ├── AdminController.cs          # [Authorize] — dashboard stats, CRUD for all entities, assign physician
│   ├── AppointmentsController.cs   # [Authorize] — full appointment CRUD
│   ├── ChemistController.cs        # [Authorize] — drug management + POs + stock/expiry alerts
│   ├── HomeController.cs           # Public — landing, features, drug catalogue
│   ├── PatientController.cs        # [Authorize] — appointments, advice, history, reports, symptoms
│   ├── PhysicianController.cs      # [Authorize] — appointments, advice, prescriptions, mark complete
│   ├── RegisterController.cs       # Public — self-registration
│   ├── SecurityCredIController.cs  # Public — login / logout
│   └── SupplierController.cs       # [Authorize] — view/accept/reject/supply orders
├── Models/
│   ├── ClinicModel.edmx            # Entity Data Model (Database-First)
│   ├── ClinicModel.Context.cs      # EF DbContext (ClinicDBEntitiess)
│   ├── [entity].cs                 # EF-generated entity classes
│   ├── UserViewModel.cs            # Login form + CurrentUserModel (session)
│   ├── AppointmentScheduleViewModel.cs  # Splits appointments into past/upcoming
│   ├── PaitientSymptomsViewModel.cs     # Symptom selection view model
│   └── ValidateConfig.cs
├── Views/
│   ├── Admin/                      # Dashboard, CRUD views, appointment assignment
│   ├── Appointments/               # Full CRUD appointment views
│   ├── Chemist/                    # Drug CRUD, PO creation/view, alert dashboard
│   ├── Home/                       # Public landing pages
│   ├── Patient/                    # Dashboard, appointments, advice, history, reports, symptoms
│   ├── Physician/                  # Dashboard, appointments, advice, prescriptions
│   ├── Register/                   # Self-registration form
│   ├── SecurityCredI/              # Login view
│   ├── Supplier/                   # Order management (accept/reject/supply)
│   └── Shared/
│       ├── _Layout.cshtml          # Master layout (navbar with ? help icon, footer)
│       └── ErrorHttpStatus.cshtml  # Error page
├── Scripts/                        # jQuery, Bootstrap JS, validation scripts
├── Global.asax / Global.asax.cs    # Application startup & route registration
├── Web.config                      # EF, auth, connection string configuration
└── packages.config                 # NuGet package manifest

ClinicX_Setup.sql                   # One-file DB setup: schema + constraints + all seed data
```

---

*ClinicX Automation System — © 2024 ClinicX*
