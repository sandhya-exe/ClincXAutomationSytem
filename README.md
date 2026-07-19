# ClinicX Automation System

A multi-role clinic management web application built with **ASP.NET MVC 5** and **Entity Framework 6**, designed to automate the day-to-day operations of a clinic — from patient registration and appointment scheduling to drug inventory management and supplier procurement.

---

## Table of Contents

- [Overview](#overview)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [User Roles](#user-roles)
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
- [NuGet Packages / Dependencies](#nuget-packages--dependencies)
- [Getting Started](#getting-started)
- [Folder Structure](#folder-structure)

---

## Overview

**ClinicX** is a clinic automation platform that connects five types of stakeholders:

| Role | Responsibility |
|------|----------------|
| **Admin** | Manages all entities — patients, physicians, chemists, suppliers, and appointments |
| **Patient** | Books appointments, views medical advice & prescriptions, updates profile, logs symptoms |
| **Physician** | Reviews appointments, writes advice and prescriptions for patients |
| **Chemist** | Manages drug inventory, raises purchase orders to suppliers |
| **Supplier** | Views and fulfils purchase orders from the clinic chemist |

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| **Language** | C# (.NET Framework 4.8) |
| **Web Framework** | ASP.NET MVC 5.2.9 |
| **View Engine** | Razor (`.cshtml`) |
| **ORM** | Entity Framework 6.4.4 (Database-First) |
| **Database** | Microsoft SQL Server (via EF `ClinicDBEntitiess` context) |
| **Authentication** | ASP.NET Forms Authentication (`FormsAuthentication`) |
| **Session Management** | ASP.NET Session (`HttpSessionState`) |
| **Front-end CSS** | Bootstrap 5.3.3 (CDN) |
| **Front-end JS** | jQuery 3.7.1, Bootstrap Bundle JS |
| **Validation** | jQuery Validation 1.21.0 + Microsoft Unobtrusive Validation 4.0.0 |
| **Icons** | Font Awesome 5.15.4 (CDN) |
| **Compiler** | Roslyn (`Microsoft.CodeDom.Providers.DotNetCompilerPlatform` 2.0.1) |

---

## Project Structure

```
ClinicXAutomationSystem/
├── App_Start/
│   └── RouteConfig.cs              # Default MVC routing configuration
├── Content/
│   ├── Site.css                    # Custom application styles
│   ├── bootstrap*.css              # Bootstrap CSS variants (grid, reboot, utilities)
│   └── images/                     # All application image assets
├── Controllers/
│   ├── AdminController.cs          # Admin CRUD operations for all entities
│   ├── AppointmentsController.cs   # Full appointment CRUD (admin-level)
│   ├── ChemistController.cs        # Drug management & purchase orders
│   ├── HomeController.cs           # Public pages (landing, features, drug list)
│   ├── PatientController.cs        # Patient dashboard, appointments, advice, symptoms
│   ├── PhysicianController.cs      # Physician dashboard, advice, prescriptions
│   ├── RegisterController.cs       # New patient self-registration
│   ├── SecurityCredIController.cs  # Login / Logout (Forms Authentication)
│   └── SupplierController.cs       # Supplier order view & status update
├── Models/
│   ├── ClinicModel.edmx            # Entity Data Model (Database-First)
│   ├── ClinicModel.Context.cs      # EF DbContext (ClinicDBEntitiess)
│   ├── Appointment.cs              # Appointment entity
│   ├── advice.cs                   # Medical advice entity
│   ├── chemist.cs                  # Chemist entity
│   ├── drug.cs                     # Drug entity
│   ├── patient.cs                  # Patient entity
│   ├── patientHistory.cs           # Patient history entity
│   ├── patientReport.cs            # Patient report entity
│   ├── PatientSymptom.cs           # Patient–symptom join entity
│   ├── physician.cs                # Physician entity
│   ├── POHeader.cs                 # Purchase order header entity
│   ├── PODrugLine.cs               # Purchase order line item entity
│   ├── prescription.cs             # Prescription entity
│   ├── supplier.cs                 # Supplier entity
│   ├── symptom.cs                  # Symptom catalogue entity
│   ├── User.cs                     # System user (credentials) entity
│   ├── UserViewModel.cs            # Login form view model
│   ├── AppointmentScheduleViewModel.cs  # Splits appointments into past/upcoming
│   ├── PaitientSymptomsViewModel.cs     # Symptom selection view model
│   └── ValidateConfig.cs           # Validation configuration helpers
├── Views/
│   ├── Admin/                      # Admin views for all entity management
│   ├── Appointments/               # Full CRUD appointment views
│   ├── Chemist/                    # Drug & purchase order views
│   ├── Home/                       # Public landing pages
│   ├── Patient/                    # Patient portal views
│   ├── Physician/                  # Physician portal views
│   ├── Register/                   # Self-registration form
│   ├── SecurityCredI/              # Login view
│   ├── Supplier/                   # Supplier order views
│   └── Shared/
│       └── _Layout.cshtml          # Master layout (navbar, footer)
├── Scripts/                        # jQuery, Bootstrap JS, validation scripts
├── Global.asax / Global.asax.cs    # Application startup & route registration
├── Web.config                      # App configuration (EF, auth, connection string)
└── packages.config                 # NuGet package manifest
```

---

## User Roles

The system supports five roles. After login, users are redirected to their role-specific dashboard (`/RoleName/Index`).

| Role | Login Username Format | Default Password Format |
|------|-----------------------|------------------------|
| Admin | `admin` | (manually set) |
| Physician | `[first4chars]@ClinicB` | `[first4chars][ddMM]` |
| Patient | `[nameLen-1]@ClinicB` | `[nameLen-1][ddMM]` |
| Chemist | `[first4chars]@ClinicB` | `[first4chars][ddMM]` |
| Supplier | `[first4chars]@ClinicB` | `[first4chars][ddMM]` |

---

## Features

### Public / Home

- **Landing page** — clinic introduction with banner imagery
- **Features page** — highlights system capabilities
- **Services page** — clinic services overview
- **Drug catalogue** — publicly browsable drug list with name, description, price, stock, and expiry
- **Support page** — help and contact information
- **Contact Us page** — clinic contact form/details

### Authentication

- **Login** (`/SecurityCredI/Login`) — username/password authentication using Forms Authentication; session stores `CurrentUserModel` with role, username, and reference ID
- **Logout** — clears authentication cookie and redirects to login
- **Self-registration** (`/Register/Register`) — new patients can register; account is created in `INACTIVE` state pending admin approval

### Admin

Full CRUD management for all system entities:

- **Physicians** — create, view, edit, delete; auto-generates system credentials on creation
- **Patients** — create, view, edit, delete, activate registered patients; auto-generates system credentials
- **Chemists** — create, view, edit, delete; auto-generates system credentials
- **Suppliers** — create, view, edit, delete; auto-generates system credentials
- **Appointments** — view all appointments across the clinic

### Patient

- **Dashboard** (`/Patient/Index`) — personalised greeting and navigation hub
- **Book Appointment** — submit appointment requests with date, criticality level, reason, and notes; status defaults to `Pending`
- **View Appointments** — tabbed view separating **upcoming** vs **past** appointments (with assigned physician)
- **View Advice & Prescriptions** — see medical advice given by physician; toggle to show/hide drug prescriptions per advice record
- **Edit Profile** — update name, contact, email, and address
- **Medical History / Symptoms** — select symptoms from a categorised list; selections are stored and viewable by their physician

### Physician

- **Dashboard** (`/Physician/Index`) — greeting and navigation
- **View Appointments** — list of all appointments assigned to the logged-in physician
- **Create Advice** — write a consultation note (advice) for a patient appointment; add one or more drug prescriptions inline using a dynamic partial-view form
- **View Advice** — review previously written advice for a specific appointment; toggle drug prescription details
- **Patient Details** — view a patient's reported symptom history grouped by category

### Chemist

- **Dashboard** (`/Chemist/Index`)
- **Drug Management** — full CRUD for the drug catalogue (name, description, price, stock, expiry); expiry date validation prevents past dates
- **Create Purchase Order** — select a supplier and add multiple drug line items dynamically; each line item has quantity and drug selection
- **View Purchase Orders** — see all raised POs with supplier and drug-line details
- **Purchase Order landing** — navigation hub for PO operations

### Supplier

- **Dashboard** (`/Supplier/Index`)
- **View Pending Orders** — see all purchase order lines assigned to the logged-in supplier that have not yet been supplied
- **Update Order Status** — mark individual drug order lines as `Supplied`
- **View Supplied Orders** — history of all previously fulfilled order lines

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
- A **supplier** manages the fulfilment status of each **PODrugLine**

---

## Database

The project uses **Entity Framework 6 Database-First** approach with an `.edmx` model file ([`ClinicModel.edmx`](Models/ClinicModel.edmx)). The `DbContext` class is [`ClinicDBEntitiess`](Models/ClinicModel.Context.cs).

The connection string is configured in [`Web.config`](Web.config) and points to a SQL Server instance.

**Core tables:**

| Table | Description |
|-------|-------------|
| `patients` | Patient demographics and account status |
| `physicians` | Physician profiles and specialisation |
| `chemists` | Chemist staff records |
| `suppliers` | Drug supplier records |
| `Appointments` | Clinic appointments linking patients and physicians |
| `advices` | Physician consultation notes per appointment |
| `prescriptions` | Drug prescriptions linked to advice records |
| `drugs` | Drug catalogue with pricing, stock, and expiry |
| `symptoms` | Master list of symptoms grouped by category |
| `PatientSymptoms` | Patient–symptom associations |
| `POHeaders` | Purchase order headers |
| `PODrugLines` | Purchase order line items per drug |
| `Users` | System user credentials and role mapping |

---

## NuGet Packages / Dependencies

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

CDN dependencies (loaded in layout):
- **Bootstrap 5.3.3** — responsive grid and UI components
- **Font Awesome 5.15.4** — icons

---

## Getting Started

### Prerequisites

- Visual Studio 2019 / 2022
- .NET Framework 4.8
- SQL Server (LocalDB or full instance)

### Setup Steps

1. **Clone / open** the project in Visual Studio.
2. **Restore NuGet packages** — right-click the solution → _Restore NuGet Packages_.
3. **Configure the connection string** in [`Web.config`](Web.config) to point to your SQL Server instance.
4. **Apply the database** — the project uses Database-First EF; run your existing SQL schema script or use the `.edmx` to generate the database.
5. **Build** the solution (`Ctrl+Shift+B`).
6. **Run** (`F5`) — the application starts at the Home landing page (`/Home/Index`).
7. **Seed an Admin user** directly in the `Users` table with `Role = 'Admin'` to bootstrap the system.

---

## Folder Structure Summary

```
Controllers/   → Business logic & HTTP request handling (9 controllers)
Models/        → EF entities, view models, and data context
Views/         → Razor .cshtml templates organised by controller
Content/       → CSS stylesheets and static image assets
Scripts/       → JavaScript files (jQuery, Bootstrap, validation)
App_Start/     → Application startup configuration (routing)
```

---

*ClinicX Automation System — © 2024 ClinicX*
