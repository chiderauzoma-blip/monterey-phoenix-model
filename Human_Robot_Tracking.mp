SCHEMA Human_Robot_Tracking
/* Authentication */

ROOT Authentication_System: Verify_credentials 
( Credentials_Valid Grant_access | 
Credentials_Invalid Deny_access 
[ Collect_login_credentials ]);
/* Operator Behavior - This Section */

ROOT Remote_Operators: Logs_In 
( Review_Assigned_Aircrafts_and_Accepts_Aircraft 
Monitors_status_dashboard_and_Check_Aircrafts_data
[Provide_guidance] [Provide_route_adjustments] /*can add probability*/
Confirm_Aircrafts_Landing /*only if it lands*/ 
Logs_Out )
;

COORDINATE $a: Logs_In  FROM Remote_Operators,
  $b: Credentials_Valid FROM Authentication_System
  DO ADD $a PRECEDES $b; OD;
  
/* eVTOL Aircraft - This Section */
ROOT eVTOL_Aircraft: Perform_current_state
Broadcast [Receive_strategic_deconfliction_advisories]
;


Broadcast: ( Broadcast_current_state );

Perform_current_state: (Takeoff  Cruise Approach  Land) 
;
/* UAS Service Supplier - This Section */
ROOT UAS_Service_Supplier: Receive Detect_trajectory [Resolve_Trajectory
Generate_strategic_deconfliction_advisories]
;

Detect_trajectory: ( Overlapping_Trajectory | No_Overlapping_Trajectory);
/*
Have an IF statement to resolve the overlapping trajectory with the resolve trajectory function
*/

/* Aircraft Automation System - This Section */
/* needs to give status reports*/
ROOT eVTOL_Aircraft_Automation_System: Evaluate_Strategic_Deconfliction_Advisories 
(Decide_tactical_adjustment_is_needed | Decide_tactical_adjustment_is_not_needed);
 /*from UAS Service supplier and in house DAA sensor*/  


/* Remote Operations Center - This Section */
ROOT Remote_Operations_Center: Receive Evaluate_Strategic_Deconfliction_Advisories [Receive_strategic_deconfliction_advisories];
 
Receive: (Receive_eVTOL_current_state Receive_eVTOL_intended_trajectory)
;


UAS_Service_Supplier, Remote_Operations_Center SHARE ALL Receive;
/* DAA System - This Section */
ROOT DAA_System: Scans_Proximate_traffic 
(Well_Clear_Alert | Resolution_Advisory) 
;
/*
IF #Generate_strategic_deconfliction_advisories > 0 THEN ENSURE #Generate_strategic_deconfliction_advisories > 0; FI;

IF #Evaluate_Strategic_Deconfliction_Advisories > 0 THEN ENSURE #Evaluate_Strategic_Deconfliction_Advisories > 0; FI;
*/
IF #No_Overlapping_Trajectory > 0 THEN ENSURE #Evaluate_Strategic_Deconfliction_Advisories == 0; FI;

IF #Overlapping_Trajectory > 0 THEN ENSURE #Resolve_Trajectory > 0;
FI; 

IF #Overlapping_Trajectory > 0 THEN 
COORDINATE $a:
Scans_Proximate_traffic FROM DAA_System,
$b: (Decide_tactical_adjustment_is_needed | Decide_tactical_adjustment_is_not_needed) FROM eVTOL_Aircraft_Automation_System
DO ADD $a PRECEDES $b; OD;
FI; 


IF #Overlapping_Trajectory == 0 THEN ENSURE #Resolve_Trajectory == 0;
FI; 


COORDINATE $a:
Broadcast FROM eVTOL_Aircraft,
$b: Receive FROM UAS_Service_Supplier,
$c: Receive FROM Remote_Operations_Center

DO ADD $a PRECEDES $b, $a PRECEDES $c; OD; 


