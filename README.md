# Flutter Test Case — TotalX 2026

## Overview

Flutter application built for the TotalX Flutter Test Case. The app implements mobile OTP login, add user (with image), user search, age-category sorting, and lazy-loaded user list.

## Features

- **Login Page**
  - Mobile number input and OTP verification flow.
  - MSG91 integration approach: `sendotp_sdk` is included; production must proxy OTP requests through a backend so `widgetId` / `tokenAuth` never live in the client.
  - For this demo, OTP is mocked with **`123456`** so the app runs without exposing credentials.
- **Add User**
  - Name, 10-digit phone number, age, and optional profile image via `image_picker`.
- **User List**
  - Lazy loading pagination (10 users per page).
  - Loads more when scrolling near the bottom.
- **Search User**
  - Search by name or phone number with 300ms debounce.
- **Sorting**
  - Sort by age category:
    - **Above 60 — Older**
    - **Below 60 — Younger**
    - **All**

## Architecture

**MVVM + BLoC**
