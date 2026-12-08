//EARWIG Technology OSC mixer Demo for REAPER
//This sketch connects to Reaper using OSC and lets the user 
//Control the channels volumes, pan, transport buttons and ReaEQ settings from a Processing UI

import oscP5.*;
import netP5.*;

OSCManager oscManager;                        //OSC communication manager
vu vuMeters;
//Number of tracks controlled by the mixer
//Arrays that are track dependant use this count so that they have the same number of tracks
//Master channel is handled separately

//stores the channel objects and there associated buttons
Channel[] channels = new Channel[8];
MasterChannel[] MasterChannels = new MasterChannel[1];
Knob[] panKnobs = new Knob[channels.length];
Knob masterPanKnob;
Button[] transportButtons = new Button[5];
Button[] recordArm = new Button[channels.length];

//EQ values are stored separatyely for each track, band aswell as parameter.
Knob[] eqBand1 = new Knob[3];
Knob[] eqBand2 = new Knob[3];
Knob[] eqBand3 = new Knob[3];
Knob[] eqBand4 = new Knob[3];
Button[] eqonButtons = new Button[channels.length];
Button[] eqSelectButtons = new Button[channels.length];
float[][][] eqTrackValues = new float[channels.length][4][3];

int selectedEQTrack = 1;
int colEQ1 = 670;
  int colEQ2 = 720;      
  int colEQ3 = 770;
  int colEQ4 = 820;


  int buttonW = 55;
  int buttonH = 20;

void setup() {
  size(1080, 720);
  pixelDensity(2);

  surface.setTitle("REAPER OSC Mixer");

//Connects to the REAPER instance over OSC
//Incoming messages update the UI, and outoging messages send control changes such as volume, pan, mute and transport controls.
  oscManager = new OSCManager(this, "127.0.0.1", 8000);        //creates OSC manager


//passes the number of channels to the vu meter to create a meter fort each channel and the master channel

  vuMeters = new vu(channels.length);

  //Creates the mixer channel strips 
  //Each channel represents one track in reaper and has volume, solo, record arm, pan and mute controls in the visual mixer.
  float stripWidth = 75;
  float spacing = 1;

  //Creates the pan knob per track. the loop calculates each knobs horizontal position from the track index so that the controls line up with the channel strips
  //j+1 converts the zero based array index to reapers track numbering
  for (int j = 0; j < panKnobs.length; j++) {
    float x = 10 + j * (stripWidth + spacing) + stripWidth / 2;
    float y = 370;

    panKnobs[j] = new Knob(
      x, y, 15, j + 1, oscManager
      );
  }

  //Creates the channel object for each reaper track
  //The Horizontal position increases for eahc track so that they are side by side
  //i+1 assigns the corresponding Reaper track number
  for (int i = 0; i < channels.length; i++) {
    float startX = 10 + i * (stripWidth + spacing);

    channels[i] = new Channel(
      i + 1, startX, 00, stripWidth, 320, oscManager
      );
      
  }
//Creates the record arm button for each channel
for (int i = 0; i < recordArm.length; i++) {
  recordArm[i] = new Button(
    channels[i].x + 10,
    channels[i].y + 200,
    channels[i].w - 20,
    20,
    "ARM",
    "RECARM",
    i + 1,
    oscManager
  );
}

//TRANSPORT CONTROLS
//the transport controls map directly to Reaper actions.
//these button ID's are specific to Reapers Default OSC mappings and allow the UI to trigger 
//rewind, forward, play, pause and record functions.
  String[] labels = {
    "FORWARD", "REWIND", "PLAY", "STOP", "RECORD",
  };
  String[] addresses = {
    "/action/40085", "/action/40084", "/play", "/stop", "/record"
  };
  for (int i = 0; i < transportButtons.length; i++) {
    transportButtons[i] = new Button(980, 10+i*90, labels[i], addresses[i], oscManager);
  };

  //Reaper treats play and pause as separate OSC addresses.
  //the Play/Pause button is configured to toggle between play and pause and 
  //uses a separate pause command when pause is active.
  transportButtons[2].isPlayPauseButton = true;
transportButtons[2].pauseOscAddress = "/pause";



//MASTER CHANNEL
//Represents the master track in reaper and has volume and pan controls in the visual mixer.
  for (int i = 0; i < MasterChannels.length; i++) {
    float startX = 900 + i * (stripWidth + spacing);

    MasterChannels[i] = new MasterChannel(0,
      startX, 0, stripWidth, 320, oscManager
      );
  }

  masterPanKnob = new Knob(
    937.5, 370, 15, 0, oscManager
    );





    //ReaEQ CONTROLS
//EQ controls are grouped by channel and band.
//The UI allows the user to edit the selected tracks EQ settings
//without having to recreate the entire EQ panel for each channel.

  //EQ knob positioning
int rowEQstart = 150; //EQ Knob rows start height

  //EQ knob settings
  //EQ knob values are defined in ranges compatible with Reaper
  //Gain is in dB, Frequency is in Hz, and Octave is a multiplier used to determine the EQ filter band response.
  //these arrays use matching indexes to deifne each EQ control
  //Index 0 represents gain, index 1 represents frequency and index 2 represents the octave.
  //the matching minimum, maximum and starting values are used when the knob is created.
  String[] eqLabels = {"GAIN", "FREQ", "OCT"};
  float[] minValues = {-120, 20, 0.01};
  float[] maxValues = {12, 24000, 4.00};
  float[] starteqValues = {0, 1000, 1};

  //EQ Band 1
  //creates the three controls for the EQ band 1 by looping through the parameter arrays.
  //the control index selects the correct label, value range and starting value.
  //The eqBand property identifiess which Reaper EQ band the knob controls.
  for (int control = 0; control < 3; control++) {
    eqBand1[control] = new Knob(
      colEQ1, rowEQstart + control * 70, 15,
      eqLabels[control], minValues[control],
      maxValues[control], starteqValues[control],
      selectedEQTrack, oscManager
      );
    eqBand1[control].eqBand = 1;
  }

  //EQ Band 2
  // Create the three controls for EQ band 2 using the shared parameter settings.

  for (int control = 0; control < 3; control++) {
    eqBand2[control] = new Knob(
      colEQ2, rowEQstart + control * 70, 15,
      eqLabels[control], minValues[control],
      maxValues[control], starteqValues[control],
      selectedEQTrack, oscManager
      );
    eqBand2[control].eqBand = 2;
  }

  //EQ Band 3
  // Create the three controls for EQ band 3 using the shared parameter settings.

  for (int control = 0; control < 3; control++) {
    eqBand3[control] = new Knob(
      colEQ3, rowEQstart + control * 70, 15,
      eqLabels[control], minValues[control],
      maxValues[control], starteqValues[control],
      selectedEQTrack, oscManager
      );
    eqBand3[control].eqBand = 3;
  }

  //EQ Band 4
  // Create the three controls for EQ band 4 using the shared parameter settings.

  for (int control = 0; control < 3; control++) {
    eqBand4[control] = new Knob(
      colEQ4, rowEQstart + control * 70, 15,
      eqLabels[control], minValues[control],
      maxValues[control], starteqValues[control],
      selectedEQTrack, oscManager
      );
    eqBand4[control].eqBand = 4;
  }

  //Groups the four arrays of EQ knobs into a two-dimensional array
  //The first index selects the EQ band and the second index selects a paramater within that band.
  //The nested Loops copy each knob's initial value into the storage array
  //eqTrackValues uses three dimensions for track, band and parameter. Keeping the EQ setting compartmentalised to each track.
  Knob[][] eqBands = {eqBand1, eqBand2, eqBand3, eqBand4};
  for (int track = 0; track < channels.length; track++) {
    for (int band = 0; band < eqBands.length; band++) {
      for (int control = 0; control < eqBands[band].length; control++) {
        eqTrackValues[track][band][control] = eqBands[band][control].pan;
      }
    }
  }

  //Each channel gets a button to turn the REAEQ on or off 
  //aswell as a button to select the channel to change its ReaEQ.
  //both the EQ on and off button aswell as the SEL button use the tracks position and track number to control the correct reaper track.
  for (int i = 0;i<eqonButtons.length; i++) {
    
    //EQ on/off button
    eqonButtons[i] = new Button(channels[i].x + 10, channels[i].y + 150, "EQ", i+1, oscManager);
    eqonButtons[i].buttonW = buttonW;
  eqonButtons[i].buttonH = buttonH;

//EQ select button
eqSelectButtons[i] = new  Button(channels[i].x + 10, channels[i].y + 100, "SEL", i+1, oscManager);
  eqSelectButtons[i].buttonW = buttonW;  
eqSelectButtons[i].buttonH = buttonH;  
}
oscManager.startListening(this);

oscManager.sendTrigger("/action/41743");
}
//Restores the stored ReaEQ knob values when a track is selected
// track -1 converts the reaper track number into the corresponding zero based array index.
void loadEQTrackValues(int track) {
  if (track < 1 || track > channels.length) return;

  Knob[][] bands = {eqBand1, eqBand2, eqBand3, eqBand4};
  for (int band = 0; band < bands.length; band++) {
    for (int control = 0; control < bands[band].length; control++) {
      bands[band][control].pan = eqTrackValues[track - 1][band][control];
    }
  }
}
//Saves ReaEQ values in the array position for the corresponding track, band and control.
//The range checks prevent a invalid index from accessing the storage array
//track and band numbers are converted to zero based indexes before being stored
void storeEQTrackValue(int track, int band, int control, float value) {
  if (track < 1 || track > channels.length ||
      band < 1 || band > 4 || control < 0 || control > 2) return;
  eqTrackValues[track - 1][band - 1][control] = value;
}

//Draws the full Mixer UI each frame.
//This includes track strips, transport controls aswell as ReaEQ controls.
void draw() {
  background(25);
  frameRate(60);
//draws every channel using the same display method. uses loops to avoid 
//repeating drawing code separately for each track
  for (Channel channel : channels) {
    channel.display();
  }
  for (Button button : recordArm) {
  button.display();
}
  for (MasterChannel masterchannel : MasterChannels) {
    masterchannel.display();
  }
  for (int j = 0; j < panKnobs.length; j++) {
    panKnobs[j].display();
  }

  for (Button button : transportButtons) {
    button.display();
  }
 transportButtons[0].repeatAction(); // FORWARD
transportButtons[1].repeatAction(); // REWIND
  vuMeters.display();
  masterPanKnob.display();

  //ReaEQ
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(15);
  text("CHANNEL " + selectedEQTrack + " EQ", 740, 100);


  for (Knob knob : eqBand1) knob.display();
  for (Knob knob : eqBand2) knob.display();
  for (Knob knob : eqBand3) knob.display();
  for (Knob knob : eqBand4) knob.display();

  int bandLabel = 120; 
textSize(12);
text("BAND 1", colEQ1, bandLabel);
text("BAND 2", colEQ2, bandLabel);
text("BAND 3", colEQ3, bandLabel);
text("BAND 4", colEQ4, bandLabel);


  for (Button button : eqonButtons) {
  button.display();
}
for (Button button : eqSelectButtons) {
  button.display();
}
}

//Forward mouse events into the individual features
//Each widget handles its own hit testing and value updates, keeping the interaction logic modular and easier to maintain.
void mousePressed() {

  for (int i = 0; i < channels.length; i++) {
    channels[i].mousePressed();
  }
  for (int j = 0; j < panKnobs.length; j++) {
    panKnobs[j].mousePressed();
  }
  for (Button button : recordArm) {
  button.mousePressed();
}
  for (Button button : transportButtons) {
    button.mousePressed();
  }
  for (MasterChannel masterchannel : MasterChannels) {
    masterchannel.mousePressed();
  }
  masterPanKnob.mousePressed();
  
  //ReaEQ stuff
  
  for (Knob knob : eqBand1) knob.mousePressed();
for (Knob knob : eqBand2) knob.mousePressed();
for (Knob knob : eqBand3) knob.mousePressed();
for (Knob knob : eqBand4) knob.mousePressed();
  for (Button button : eqonButtons) {
  button.mousePressed();
}
for (Button button : eqSelectButtons) {
  button.mousePressed();
}
}
//Forwards drag events to the controls, 
//Each control only updates if a drag began with as mouse press inside it.
void mouseDragged() {
  for (int i = 0; i < channels.length; i++) {
    channels[i].mouseDragged();
  }
  for (int j = 0; j < panKnobs.length; j++) {
    panKnobs[j].mouseDragged();
  }
  for (MasterChannel masterchannel : MasterChannels) {
    masterchannel.mouseDragged();
  }
  masterPanKnob.mouseDragged();
  
  for (Knob knob : eqBand1) knob.mouseDragged();
for (Knob knob : eqBand2) knob.mouseDragged();
for (Knob knob : eqBand3) knob.mouseDragged();
for (Knob knob : eqBand4) knob.mouseDragged();
}
//Tells faders, knobs and buttons to sotp there current interaction.
void mouseReleased() {
  for (int i = 0; i < channels.length; i++) {
    channels[i].mouseReleased();
  }
  for (int j = 0; j < panKnobs.length; j++) {
    panKnobs[j].mouseReleased();
  }
  for (MasterChannel masterchannel : MasterChannels) {
  masterchannel.mouseReleased();
}

  masterPanKnob.mouseReleased();
  
  for (Knob knob : eqBand1) knob.mouseReleased();
for (Knob knob : eqBand2) knob.mouseReleased();
for (Knob knob : eqBand3) knob.mouseReleased();
for (Knob knob : eqBand4) knob.mouseReleased();

transportButtons[0].mouseReleased();
transportButtons[1].mouseReleased();


}




//Handles incoming Messages from REAPER
//and updates these parameters in the UI to sync with changes which happen in Reaper

void oscEvent(OscMessage theOscMessage) {

  vuMeters.oscEvent(theOscMessage);

  
  String address = theOscMessage.addrPattern();
  println("Received OSC: " + theOscMessage.addrPattern()
        + " type: " + theOscMessage.typetag());
  
//Updates per track values from REAPERs OSC Messages
//Each address corresponds to a specific track property and is mapped to the appropriate UI element.
 for (int i = 0; i < channels.length; i++) {
    if (address.equals("/track/" + (i + 1) + "/volume") &&
        theOscMessage.checkTypetag("f")) {
      channels[i].volume =
        constrain(theOscMessage.get(0).floatValue(), 0, 1);
        }
         if (address.equals("/track/" + (i + 1) + "/mute") &&
        theOscMessage.checkTypetag("f")) {
      channels[i].muteButton.active = theOscMessage.get(0).floatValue() != 0;
    }

    if (address.equals("/track/" + (i + 1) + "/solo") &&
        theOscMessage.checkTypetag("f")) {
      channels[i].soloButton.active = theOscMessage.get(0).floatValue() != 0;
    }
     if (address.equals("/track/" + (i + 1) + "/pan") &&
        theOscMessage.checkTypetag("f")) {
      panKnobs[i].pan = map(theOscMessage.get(0).floatValue(), 0, 1, -1, 1);
    }
      if (address.equals("/track/" + (i + 1) + "/recarm") &&
    theOscMessage.checkTypetag("f")) {
  recordArm[i].active =
    theOscMessage.get(0).floatValue() != 0;
}

      }

      //Master Channel
      //Updates the Master channel from the same OSC protocol
      //the Master channel is treated separately from the normal channels as it represents the overall mix rather than a single input.
      if (address.equals("/master/volume") &&
    theOscMessage.checkTypetag("f")) {
println("Master volume received: " +
          theOscMessage.get(0).floatValue());

  MasterChannels[0].volume =
    constrain(theOscMessage.get(0).floatValue(), 0, 1);
} 
    
if (address.equals("/master/pan") &&
    theOscMessage.checkTypetag("f")) {
  masterPanKnob.pan =
    map(theOscMessage.get(0).floatValue(), 0, 1, -1, 1);
}


//ReaEQ stuff
//ReaEQ bypass state is sent as a normalized float from REAPER
//that float is converted into the buttons active state so that the UI reflects whether ReaEQ is enabled or
for (int i = 0; i < channels.length; i++) {
 if (address.equals("/track/" + (i + 1) + "/fxeq/bypass") &&
    theOscMessage.checkTypetag("f")) {
  eqonButtons[i].active = theOscMessage.get(0).floatValue() != 0;
}

    }
//Sends ReaEQ band feedback to the parser, other OSC messages are handled above.
    if (address.contains("/fxeq/band/")) {
    updateEqKnobFromReaper(theOscMessage);
  }

  }
  //Matches an incoming ReaEQ address to its matching track, band and parameter
  //Stored the values for the track and updates the knobs if that track is selected.
  void updateEqKnobFromReaper(OscMessage msg) {
  String[] parts = split(msg.addrPattern().substring(1), '/');
int track;
  int band;
  String parameter;
//Reaper may include the track number in the address
  if (parts.length == 7 &&
      parts[0].equals("track") &&
      parts[2].equals("fxeq") &&
      parts[3].equals("band")){
  track = int(parts[1]);
    band = int(parts[4]);
    parameter = parts[5] + "/" + parts[6];
  }
//Some addresses omit the track number, hence use the currently selected one.
  else if (parts.length == 5 &&
           parts[0].equals("fxeq") &&
           parts[1].equals("band")) {
    track = selectedEQTrack;
    band = int(parts[2]);
 parameter = parts[3] + "/" + parts[4];
  } else {
    return;
  }

  if (track < 1 || track > channels.length || band < 1 || band > 4) return;

  //Groups the EQ knob arrays so that the parsed band and parameter
  //Can be used to Locate the correct knob.
  //This avoids needing a separate lookup for each of the four EQ bands.

  Knob[][] bands = {eqBand1, eqBand2, eqBand3, eqBand4};
  Knob knob;
  int control;


if (parameter.equals("gain/db") || parameter.equals("gain/str")) {
    knob = bands[band - 1][0];
    control = 0;
} else if (parameter.equals("freq/hz") || parameter.equals("freq/str")) {
    knob = bands[band - 1][1];
    control = 1;
} else if (parameter.equals("q/oct") || parameter.equals("q/str")) {
    knob = bands[band - 1][2];
    control = 2;
  } else {
    return;
  }


//Constrains the inco,ming value to the knobs permitted range and stores it.
//Only updates the visible know when its track is selected.
float value;
if (msg.checkTypetag("f")) {
  value = msg.get(0).floatValue();
} else if (msg.checkTypetag("s") && parameter.endsWith("/str")) {
  value = parseEqStringValue(msg.get(0).stringValue(), control == 1);
  if (Float.isNaN(value)) return;
} else {
  return;
}
value = constrain(value, knob.minValue, knob.maxValue);
  storeEQTrackValue(track, band, control, value);
  if (knob.dragging) return;
  if (track == selectedEQTrack) {
    knob.pan = value;
  }
}
//Converts formatted EQ text into a number, removing units and converts kHz to Hz. 
//returns NaN (Not a Number) if the text cannot be parsed.
float parseEqStringValue(String rawValue, boolean isFrequency) {
String valueText = rawValue.trim().toLowerCase()
  .replace(',', '.')
  .replace('\u2212', '-');
boolean isKiloHertz = valueText.contains("khz");
valueText = valueText.replace("khz", "")
  .replace("hz", "")
  .replace("db", "")
  .replace("octaves", "")
  .replace("oct", "")
  .replace(" ", "");

try {
  float value = Float.parseFloat(valueText);
  return isFrequency && isKiloHertz ? value * 1000 : value;
} catch (NumberFormatException e) {
  println("Could not parse ReaEQ value: " + rawValue);
  return Float.NaN;
}
}
