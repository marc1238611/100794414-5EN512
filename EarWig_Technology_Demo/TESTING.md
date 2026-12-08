TESTING

This files gives a list of most tests that were performed to check functionality. the 
file gives the test number, the test procedure as well as the expected and actual results and whether it failed the test or passed it.

 Test ID | Test Procedure | Expected result | Actual result

1.1 Application and OSC Communication

 T01 | Start the application with the required libraries and configuration | The interface opens without any run time errors | The application started correctly without any runtime errors | Pass
 T02 | Start REAPER and configure the OSC config settings | The application and reaper can communicate using the OSC ports configured | REAPER started correctly and the application communicated with REAPER using the correct ports | Pass
 T03 | Operate a control in the interface while observing REAPER | the relevant OSC message is sent and responds in REAPER correctly | REAPER responded correctly and the correct OSC message was sent | Pass

1.2 Channel  Volume and Panning

T04 | Move the volume fader on a channel in the application | the corresponding REAPER tracks volume changes | The corresponding channels REAPER tracks level changed | Pass
T05 | Move the fader to its minimum, maximum and middle positions | the fader responds correctly across its usable range. | The fader moved across its range without any issues | Pass
T06 | Adjust the Pan control on a channel | the corresponding REAPER tracks pan position changes | The corresponding channels Pan control changed across its range from -1 which is left to plus 1 which is Right | Pass
T07 | Change the volume or pan in REAPER and check feedback to the interface works correctly | the Corresponding value in the interface updates to match REAPERS value | The corresponding value in the interface updated to match REAPERS value | Pass

1.3 Mute and Solo Controls

T08 | toggle the mute button on a channel | the corresponding REAPER channel becomes muted | The corresponding REAPER Channel Muted and the mute button turned red | Pass
T09 | Deactivate the mute button | the corresponding REAPER channel becomes unmuted | The corresponding REAPER Channel unmuted and the mute buttons color changed to grey | Pass
T10 | toggle the solo button on a channel | the corresponding REAPER channel is soloed | The corresponding channel soloed in REAPER and its button turned orange| Pass
T11 | Deactivate the solo button | The channels solo state is removed | The corresponding channel unsoloed in REAPER and its button turned grey | Pass

1.4 Transport and record controls

T12 | Press Play in the interface | REAPER starts playback | Playback started in REAPER | Pass 
T13 | Press Pause in the interface | REAPER stops playback | Playback stopped in REAPER | Pass
T14 | Press Stop in the interface | REAPER stops playback | Playback stopped in REAPER | Pass
T15 | Press Record in the interface | REAPER starts recording the armed tracks | REAPER started recording the armed tracks | Pass
T16 | Press the Rewind button in the interface | REAPER starts rewinding the playback position | REAPER moved  the playback position backwards | Pass
T17 | Press the Forward button in the interface | REAPER starts Forwarding the playback position | REAPER moved the playback position forward | Pass
T18 |  Toggle the Record-Arm button on a channel | The corresponding REAPER channel's Record-Arm state changes | The corresponding REAPER channel armed | Pass

1.5 EQ Functionality

T19 | Select the Channel for EQ editing | The corresponding tracks EQ controls are available to edit in the interface | The track selected for EQ editing changed on the surface and the knobs changed to represent that channels EQ values | Pass
T20 | Adjust the Frequency of an EQ band | The corresponding EQ bands frequency changes in REAPER | The corresponding EQ bands frequency changed in REAPER | Pass
T21 | Adjust the Gain of an EQ band | The intended EQ bands gain changes in Reaper | The intended EQ bands gain changed in REAPER | Pass
T22 | Adjust the Octave of an EQ band | The intended EQ bands Octave changes | The intended EQ bands octave changed in REAPER | Pass
T23 | Test each of the four EQ bands individually| Each band controls the intended parameters | Each bands controls affected the corresponding EQ band in REAPER | Pass
T24 | Change the selected channel and repeat an EQ adjustment | The EQ controls affect the corresponding track | The corresponding channels EQ controls updated to reflect the selected channels EQ adjustments aswell as REAPER updated | Pass
T25 | Toggle the EQ button | the Intended Channels ReaEq bypasses or is enabled when the button is toggled |  The intended channels ReaEq bypassed when the button is grey and was enabled when the button was green | Pass

1.6 VU Meter and Visual feedback

T26 | Play a audio signal through the REAPER channel well observing is VU meter in processing | The meter responds to the incoming level information | The VU meters responded to the incoming level information | Pass
T27 | Stop playback | The VU meter responds accordingly | The VU meter stopped | Pass
T28 | Change a supported parameter directly in REAPER | The interface reflects the received feedback from REAPER | The interface reflected the change in REAPER | Pass
T29 | Change a parameter in the interface | the corresponding REAPER parameter updates accordingly | the corresponding REAPER parameter updated | Pass

TEST METHOD 

The tests 

TESTING RESULTS 

All conducted Tests were passed