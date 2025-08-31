#line 1 "C:/Users/user/Downloads/Micro/projet1.c"


sbit LCD_RS at RD0_bit;
sbit LCD_EN at RD1_bit;
sbit LCD_D4 at RD2_bit;
sbit LCD_D5 at RD3_bit;
sbit LCD_D6 at RD4_bit;
sbit LCD_D7 at RD5_bit;


sbit LCD_RS_Direction at TRISD0_bit;
sbit LCD_EN_Direction at TRISD1_bit;
sbit LCD_D4_Direction at TRISD2_bit;
sbit LCD_D5_Direction at TRISD3_bit;
sbit LCD_D6_Direction at TRISD4_bit;
sbit LCD_D7_Direction at TRISD5_bit;


sbit Buzzer at RB2_bit;
sbit Chauffage at RD6_bit;
sbit RelaisQualiteEau at RD7_bit;
sbit LEDBleue at RC2_bit;
sbit LEDGreen at RC1_bit;
sbit LEDRed at RC0_bit;
sbit Bouton_Distribution at RB0_bit;
sbit Bouton_Lampe at RB6_bit;
sbit Bouton_Buzzer at RB5_bit;
sbit consulter at RB7_bit;
sbit Lamp1 at RC3_bit;
sbit Lamp2 at RC4_bit;


sbit Buzzer_Direction at TRISB2_bit;
sbit Chauffage_Direction at TRISD6_bit;
sbit RelaisQualiteEau_Direction at TRISD7_bit;
sbit LEDBleue_Direction at TRISC2_bit;
sbit LEDGreen_Direction at TRISC1_bit;
sbit LEDRed_Direction at TRISC0_bit;
sbit Bouton_Distribution_Direction at TRISB0_bit;
sbit Bouton_Lampe_Direction at TRISB6_bit;
sbit Bouton_consulter_Direction at TRISB7_bit;
sbit Bouton_Buzzer_Direction at TRISB5_bit;
sbit Lamp1_Direction at TRISC3_bit;
sbit Lamp2_Direction at TRISC4_bit;


unsigned int temp_value, water_quality, luminosity;
volatile unsigned char flag_RB0_interrupt = 0;
volatile unsigned char flag_RBx_interrupt = 0;

volatile int alert_active = 0;
volatile unsigned int timer0_counter = 0;


unsigned short eeprom_address = 0;
unsigned short alert_code;


void enregistrerAlerte(unsigned short c) {
 EEPROM_Write(eeprom_address, c);
 eeprom_address++;
 if (eeprom_address >= 256) {
 eeprom_address = 0;
 }
}

void lireAlertes() {
 unsigned short i, c;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Lecture des Alertes");
 Delay_ms(2000);

 for (i = 0; i < 256; i++) {
 c = EEPROM_Read(i);
 EEPROM_Write(i, 0xFF);
 if (c == 0xFF) {
 break;
 }


 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Alerte:");
 if (c == 1) {
 Lcd_Out(2, 1, "Temperature");

 } else if (c == 2) {
 Lcd_Out(2, 1, "Qualite Eau");
 } else if (c == 3) {
 Lcd_Out(2, 1, "Niveau Eau Bas");
 }
 Delay_ms(2000);
 }
 eeprom_address = 0;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Fin Lecture");
}


void interrupt2();

void main2() {

 TRISA = 0xFF;
 TRISB = 0xFF;
 TRISC = 0x00;
 TRISD = 0x00;


 PORTA = 0x00;
 PORTB = 0x00;
 PORTC = 0x00;
 PORTD = 0x00;


 ADC_Init();
 Lcd_Init();
 Delay_ms(100);
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Cmd(_LCD_CURSOR_OFF);


 INTCON.GIE = 1;
 INTCON.PEIE = 1;
 INTCON.T0IE = 1;
 INTCON.INTE = 1;
 INTCON.RBIE = 1;
 OPTION_REG.INTEDG = 0;
 OPTION_REG.T0CS = 0;
 OPTION_REG.PSA = 0;
 OPTION_REG.PS2 = 1;
 OPTION_REG.PS1 = 1;
 OPTION_REG.PS0 = 1;
 TMR0 = 60;

 Lcd_Out(1, 1, "E.Normal");
 Lcd_Out(2, 1, "Jour");

 while (1) {

 temp_value = ADC_Read(0);
 temp_value = (temp_value * 500) / 1023;

 water_quality = ADC_Read(1);
 water_quality = (water_quality * 100) / 1023;


 if (temp_value < 20) {
 Chauffage = 1;
 LEDBleue = 1;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Temp. Critique");
 Delay_ms(3000);
 Chauffage = 0;
 LEDBleue = 0;
 enregistrerAlerte(1);
 }

 if (water_quality > 70) {
 Buzzer = 1;
 RelaisQualiteEau = 1;
 LEDBleue = 1;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Q.Delicate");
 Delay_ms(4000);
 Buzzer = 0;
 RelaisQualiteEau = 0;
 LEDBleue = 0;
 enregistrerAlerte(2);
 }


 if (flag_RB0_interrupt == 1) {
 flag_RB0_interrupt = 0;

 LEDRed = 1;
 LEDGreen = 1;
 LEDBleue = 1;
 Lamp1 = 0;
 Lamp2 = 0;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Dist...");
 Delay_ms(4000);
 LEDRed = 0;
 LEDGreen = 0;
 LEDBleue = 0;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "E.Normal");
 Lcd_Out(2, 1, "Jour");
 }

 if (flag_RBx_interrupt == 1) {
 flag_RBx_interrupt = 0;

 if (Bouton_Lampe == 0) {
 Lamp1 = 1;
 Lamp2 = 1;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Lampe Allumee");
 enregistrerAlerte(3);
 Delay_ms(3000);
 Lamp1 = 0;
 Lamp2 = 0;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "E.Normal");
 Lcd_Out(2, 1, "Jour");
 }
 }

 if (alert_active) {

 Buzzer = 1;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Buzzer Actif");

 }else{
 Buzzer = 0;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "E.Normal");
 Lcd_Out(2, 1, "Jour");
 }
 if(consulter == 1){
 lireAlertes();
 }
 Delay_ms(500);
 }
}


void interrupt() {
 if (INTCON.INTF == 1) {
 INTCON.INTF = 0;
 flag_RB0_interrupt = 1;
 }

 if (INTCON.RBIF == 1) {
 INTCON.RBIF = 0;
 flag_RBx_interrupt = 1;
 if(Bouton_Buzzer == 0){
 alert_active = 1;
 timer0_counter = 0;
 }
 }

 if (INTCON.TMR0IF == 1) {
 INTCON.TMR0IF = 0;
 TMR0 = 60;

 if (alert_active == 1) {
 timer0_counter++;
 if (timer0_counter >= 120) {
 alert_active = 0;
 }
 }
 }
}
