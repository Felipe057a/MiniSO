#include <MiniSO.h>

MiniSO miniso;

void setup() {
  Serial.begin(9600);
  miniso.begin(true);
  delay(500);

  miniso.Vcalc("5+3*2");
  miniso.Ncalc("10/2+7");
  miniso.listCache();
}

void loop() {
  // Comandos via Serial podem ser adicionados aqui
}
