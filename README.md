# SpendSense – Project Summary (Analysis + Frontend)

## Overview
SpendSense is a financial wellness app that combines AI-driven transaction classification with behavioral psychology (Nudge Theory) to reduce impulsive spending. This document summarizes the current implementation of the **Analysis + Frontend** layer.

## Tech Stack
- **Framework**: Flutter (Dart)
- **IDE**: VS Code
- **Platforms**: Android (emulator/physical), Web, Linux desktop
- **State Management**: StatefulWidget + setState (simple)
- **Data Source**: Mock JSON (assets/mock_ml_data.json)

## File Structure & Responsibilities

| File | Purpose | Key Logic / Thresholds |
|------|---------|------------------------|
| `lib/main.dart` | App entry point, bottom navigation bar | Switches between 4 screens |
| `lib/screens/dashboard_screen.dart` | Main dashboard – spending snapshot, alerts, goals, impulse radar | Displays total spent, impulse count, weekend spike (≥40% increase), late-night spending (after 11PM), progress bars (0.0–1.0 clamped) |
| `lib/screens/transaction_history_screen.dart` | Lists all transactions | Highlights impulse transactions with orange warning icon |
| `lib/screens/spending_insights_screen.dart` | Behavioral insights generated from ML patterns | Uses `InsightGenerator` to create weekend spike, late-night, velocity, forecast alerts |
| `lib/screens/budget_goals_screen.dart` | Shows savings goals and progress | Linear progress indicators |
| `lib/analysis/insight_generator.dart` | Converts ML outputs into user-friendly insights | **Thresholds**: weekend spike >40% increase, late-night after 10PM, velocity ≥2 transactions/hour, overspend probability >60% |
| `lib/services/mock_ml_service.dart` | Simulates AI/backend responses | Loads `mock_ml_data.json`, provides transactions, radar, patterns, budget, trends |
| `lib/models/transaction.dart` | Transaction data model | Fields: amount, merchant, timestamp, category (enum), anomalyScore, isImpulse |
| `lib/models/impulse_radar.dart` | Impulse radar state | Risk score (0–100), risk level (LOW/MEDIUM/HIGH/CRITICAL), top trigger |
| `lib/models/behavioral_insight.dart` | Insight model with severity | Severity: low/medium/high/critical |
| `lib/models/category.dart` | Spending categories (Food, Shopping, Transport, Entertainment, Bills, Health, Other) | Maps each category to display name and icon |
| `lib/widgets/positive_friction_dialog.dart` | 5-second delay dialog for impulse control | Forces user to wait before confirming a risky purchase; shows goal reminder |
| `assets/mock_ml_data.json` | Mock AI predictions | Contains transactions, behavioral patterns (weekend spike 45%, late-night ₹1500 total), impulse radar (risk 72 HIGH), budget goals, monthly trend data |

## Key Thresholds Used in Analysis

| Insight | Threshold | Source |
|---------|-----------|--------|
| Weekend spending spike | >40% increase compared to weekday avg | `behavioral_patterns.weekend_spike.percentage_increase` |
| Late-night impulse | Transaction after 10 PM, category Food | `behavioral_patterns.late_night_impulse` |
| Spending velocity | ≥2 food transactions within 1 hour | `_checkVelocity()` in `insight_generator.dart` |
| Overspend risk | LSTM forecast probability >60% | `lstm_forecast.overspend_probability` |
| Impulse risk level | Score >70 = HIGH, >40 = MEDIUM, else LOW | `impulse_radar.current_risk_score` |
| Progress clamping | Progress values clamped to 0.0–1.0 | All `LinearProgressIndicator` usage |

## How the Mock AI Integration Works
1. `MockMLService` reads `mock_ml_data.json` from assets.
2. Screens call methods like `getTransactions()`, `getImpulseRadar()`, etc.
3. `InsightGenerator` processes raw patterns + transactions to produce behavioral insights.
4. UI widgets display the enriched data.

## Running the App
```bash
flutter pub get
flutter run
# Select emulator, Chrome, or physical device
