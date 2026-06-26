const fs = require("fs");
let out_sdas = fs.openSync("src/sound_driver_note_table_whole.s", "w+");

fs.writeSync(out_sdas, "#include <wonderful.h>\n");
fs.writeSync(out_sdas, "#include <ws.h>\n");
fs.writeSync(out_sdas, '#include "cygnals.h"\n');
fs.writeSync(out_sdas, "\n");
fs.writeSync(out_sdas, ".code16\n");
fs.writeSync(out_sdas, ".arch i186\n");
fs.writeSync(out_sdas, ".intel_syntax noprefix\n");
fs.writeSync(out_sdas, "\n");
fs.writeSync(out_sdas, ".global sound_note_table_whole\n");
fs.writeSync(out_sdas, "\n");
fs.writeSync(out_sdas, "#ifdef __IA16_CMODEL_IS_FAR_TEXT\n");
fs.writeSync(out_sdas, '.section .fartext.sound_driver, "ax"\n');
fs.writeSync(out_sdas, "#else\n");
fs.writeSync(out_sdas, '.section .text.sound_driver, "ax"\n');
fs.writeSync(out_sdas, "#endif\n");
fs.writeSync(out_sdas, "\n");
fs.writeSync(out_sdas, "sound_note_table_whole:\n");

var divisors = [];

// each note
for (var i = 24; i < 128; i++) {
 
    // calculate the frequency of the note in hz
    frequency = Math.pow(2, (i - 69.0) / 12.0) * 440.0;

    // calculate the value for the wonderswan registers which will result in this frequency
    divisor = Math.floor((2048.0 * frequency - 96000.0) / frequency);

    if (divisor < 88) {
      divisor = 88;
    }

    if (divisor > 2040) {
      divisor = 2040;
    }

    divisors.push(divisor)
}

// write values and amount to next note
for (var i = 0; i < divisors.length; i++) {

  var divisor = divisors[i];
  var next = ((i + 1) < divisors.length) ? divisors[i + 1] : divisor;

  fs.writeSync(out_sdas, "# note " + i + "\n");
  fs.writeSync(out_sdas, ".short " + divisor + "\n");
  fs.writeSync(out_sdas, ".byte " + (next - divisor) + "\n");
}

fs.closeSync(out_sdas);
