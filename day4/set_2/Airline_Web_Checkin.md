# Set 2 – Airline Web Check-in – Blocked Dependency

## 1. Sprint Plan

### Team Capacity

- Team Members: 6
- Working Days: 8
- Focus Factor: 70%

**Calculation:**

6 × 8 × 70% = 33.6 focused person-days.

**Sprint Commitment:** 20 Story Points.

### Sprint Goal

To complete the main airline web check-in process and allow passengers to view their booking, verify details, select seats, and download boarding passes.

### Selected User Stories

| User Story | Story Points | Priority |
|---|---:|---|
| View Booking Details | 3 | High |
| Verify Passenger Details | 5 | High |
| Select Available Seat | 5 | High |
| Complete Web Check-in | 5 | High |
| Download Boarding Pass | 2 | High |
| **Total** | **20** | |

### Definition of Ready (DoR)

| User Story | Definition of Ready Check |
|---|---|
| View Booking Details | Booking information and required fields are clearly defined. |
| Verify Passenger Details | Passenger details and validation rules are available. |
| Select Available Seat | Seat layout and availability rules are defined. |
| Complete Web Check-in | Check-in steps and acceptance criteria are clear. |
| Download Boarding Pass | Boarding pass format and required details are confirmed. |

### Blocked Story

Seat Upgrade – The payment-gateway sandbox is unavailable. The team cannot complete payment testing until access is restored.

---

## 2. Impediment Log

| Field | Details |
|---|---|
| Impediment | Payment-gateway sandbox is unavailable. |
| Impact | Seat upgrade development and payment testing are blocked. |
| Owner | Scrum Master |
| Escalation Path | Scrum Master → Technical Lead → Payment Gateway Support Team |
| Expected Resolution | Within 1 working day |
| Status | Open |

### How Scrum Master Will Remove the Impediment

1. Contact the payment-gateway support team.
2. Raise the issue with the technical lead.
3. Request sandbox access to be restored.
4. Arrange a temporary test environment if available.
5. Inform the Product Owner about the delay.
6. Follow up daily until the issue is resolved.

---

## 3. Backlog Refinement – Next Sprint's Top Five Stories

| User Story | Action | Updated Estimate |
|---|---|---:|
| Manage Booking | Split into view booking and update booking | 3 + 5 |
| Seat Upgrade | Keep as a separate story | 5 |
| Cancel Booking | Review cancellation rules | 5 |
| View Flight Status | Confirm flight status information | 3 |
| Manage Baggage | Clarify baggage selection requirements | 5 |

### Oversized Story Split

**Original Story:** Manage Booking – 13 Story Points.

Split into:

- View Booking Details – 3 points.
- Update Booking Details – 5 points.
- Cancel Booking – 5 points.

The stories are now smaller and easier to develop and test.

---

## 4. Sprint Review Agenda and Demo Script

### Sprint Review Agenda

| Activity | Duration |
|---|---:|
| Welcome and sprint goal | 5 minutes |
| Demonstrate completed stories | 15 minutes |
| Review acceptance criteria | 10 minutes |
| Discuss blocked seat upgrade | 5 minutes |
| Collect stakeholder feedback | 5 minutes |
| Total | 40 minutes |

### Demo Script

**1. View Booking Details**

"Now I will demonstrate how passengers can view their flight booking details."

Acceptance Criteria:
- Passenger can enter booking reference.
- Correct booking details are displayed.

**2. Verify Passenger Details**

"This feature allows passengers to verify their personal details before check-in."

Acceptance Criteria:
- Passenger details are displayed correctly.
- Invalid details show an error message.

**3. Select Available Seat**

"Passengers can view available seats and select their preferred seat."

Acceptance Criteria:
- Available seats are displayed.
- Selected seats are saved correctly.

**4. Complete Web Check-in**

"Passengers can complete the web check-in process after verifying their details."

Acceptance Criteria:
- Required details are validated.
- Check-in confirmation is displayed.

**5. Download Boarding Pass**

"Passengers can download their boarding pass after successful check-in."

Acceptance Criteria:
- Boarding pass is generated.
- Passenger and flight details are correct.

**Blocked Item:** Seat upgrade payment could not be demonstrated because the payment-gateway sandbox was unavailable.

---

## 5. Written Async Stand-up

### Team Stand-up – Day 3

**Team Member 1 – Developer**

- Yesterday: Completed booking details screen.
- Today: Working on passenger verification.
- Blocker: Waiting for payment sandbox access.

**Team Member 2 – Developer**

- Yesterday: Completed seat selection design.
- Today: Developing seat selection functionality.
- Blocker: Need confirmation of seat availability API.

**Team Member 3 – Tester**

- Yesterday: Tested booking details.
- Today: Testing passenger verification.
- Blocker: Waiting for the latest application build.

**Team Member 4 – Developer**

- Yesterday: Started web check-in functionality.
- Today: Continuing check-in development.
- Blocker: No major blocker.

**Team Member 5 – Developer**

- Yesterday: Started boarding pass generation.
- Today: Completing download functionality.
- Blocker: Waiting for sample boarding pass data.

**Team Member 6 – Scrum Master**

- Yesterday: Contacted payment support team.
- Today: Following up on sandbox access and team blockers.
- Blocker: Waiting for external team response.

### Async Stand-up vs Live Stand-up

| Async Stand-up | Live Stand-up |
|---|---|
| Team members post updates in writing. | Team members discuss updates in a meeting. |
| Suitable for different time zones. | Requires everyone to join at the same time. |
| Members can read and reply later. | Questions can be answered immediately. |
| Easy to maintain written records. | Better for quick discussions. |
| May cause delayed responses. | Requires common meeting time. |

**Conclusion:** Async stand-up is useful for a distributed team working across two time zones. Live stand-up is useful for quick discussions and immediate problem-solving.
