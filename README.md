# Modeling Emergent Behaviors in Human-Robot Teaming

Our team used Monterey Phoenix to model how remote operators, unmanned
aircraft, and a UAS service supplier interact in a proposed air taxi system.
We examined how multiple operators could supervise multiple aircraft and
used event traces to identify unexpected behaviors.

## My contribution

I modeled the remote operator’s login and authentication workflow.
After verifying credentials, the authentication system follows one of
two branches:

- **Valid credentials:** The system grants access.
- **Invalid credentials:** The system denies access and may then collect
  login credentials.

I used a `COORDINATE` rule to require the operator’s `Logs_In` event to
precede the authentication system’s `Credentials_Valid` event.

I also modeled the operator’s workflow from login to logout. The operator
reviews and accepts assigned aircraft, monitors the status dashboard and
aircraft data, may provide guidance or route adjustments, confirms the
aircraft’s landing, and logs out.

## What the model showed

- **Routine flight:** A remote operator confirms takeoff clearance. The
  aircraft takes off and later lands after receiving landing clearance.
- **Missing landing clearance:** The aircraft remains in a holding pattern
  when it receives no landing clearance. This raised a design question:
  what should the aircraft do if clearance never arrives?
- **Weather advisory:** In one trace, remote operations detects bad weather
  and issues an advisory. The aircraft decides no action is needed, sends
  a help request, and lands. This trace gave the team a concrete sequence
  for reviewing how the aircraft responds to advisories and requests help.

## Run the model

1. Open [MP-Firebird](https://firebird.nps.edu/).
2. Copy the contents of `Human_Robot_Tracking.mp` into the editor.
3. Set the run scope to `1` and run the model.
4. Look for the trace in which the aircraft remains in a holding pattern
   after receiving no landing clearance.

## Credits

Chidera Uzoma, Sriram Agaram, Jessica Vinh, and Tierney Denny-Lybbert.
Mentored by Dr. John James. Presented July 30, 2026.
