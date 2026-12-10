# BusTrack Demo Guide

Follow these steps to demonstrate the complete Admin → Driver/Simulator → Passenger flow end to end.

## Demo Credentials (Created by `backend/scripts/seed.py`)

| Role | Email | Password | Assigned Bus |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@bustrack.app` | `Admin@12345` | — |
| **Driver 1** | `driver1@bustrack.app` | `Driver@12345` | Bus 1207 (`bus-1207`) |
| **Driver 2** | `driver2@bustrack.app` | `Driver@12345` | Bus 2704 (`bus-2704`) |
| **Passenger** | `passenger@bustrack.app` | `Passenger@12345` | — |

## Step-by-Step Demo

1. **Start Backend & Seed Demo Fleet**:
   ```powershell
   cd backend
   .venv\Scripts\python.exe scripts\seed.py
   .venv\Scripts\uvicorn.exe app.main:app --port 8000
   ```
2. **Admin Flow**:
   - Sign in as `admin@bustrack.app`.
   - Open **Fleet CRUD** to view/add buses & provision drivers.
   - Open **Routes & Stops**, select **Route 12 · Riverside Express**, reorder stops, and click **Build OSRM Polyline** to compute the road-following path.
3. **Start Simulated Live Trips**:
   ```powershell
   cd backend
   .venv\Scripts\python.exe scripts\simulator.py --interval 2.0
   ```
   Buses 1207, 1208, 2704, and 0822 begin moving smoothly along their route polylines in Firebase RTDB `/live`, triggering 50 m geofence stop arrivals and proximity alerts.
4. **Passenger Live Tracking & Alert**:
   - Sign in as `passenger@bustrack.app`.
   - Search `"1207"` in **Where is my bus?**, tap **Bus 1207**, enable **Follow bus**, and inspect the live **Route stops** timeline showing `"Bus 1207 is here"`.
   - Tap **Subscribe to Stop Alert**, choose an upcoming stop (e.g. *City Hall* or *Central Station*), and set **5 min before**.
   - As the simulated bus approaches within 5 min (or arrives within 50 m), the backend worker dispatches an FCM push notification and logs the arrival.
5. **Admin Analytics & Trip Replay**:
   - Sign back in as `admin@bustrack.app`, open **Analytics**, select a recorded trip, and scrub the **Trip History Replay** slider.
