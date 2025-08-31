#line 1 "C:/Users/user/Downloads/Micro/main.c"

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

sbit dist at RB0_bit;
sbit dist_dir at TRISB0_bit;

sbit consultation at RB1_bit;
sbit distribuer_dir at TRISB1_bit;

sbit niveau_eau at RB5_bit;
sbit niveau_eau_dir at TRISB5_bit;

sbit luminosite at RB6_bit;
sbit luminosite_dir at TRISB6_bit;

sbit lamps at RC0_bit;
sbit lamps_dir at TRISC0_bit;

sbit led_rouge at RC1_bit;
sbit led_rouge_dir at TRISC1_bit;

sbit led_bleu at RC2_bit;
sbit led_bleu_dir at TRISC2_bit;

sbit led_vert at RC3_bit;
sbit led_vert_dir at TRISC3_bit;

sbit buzzer at RC4_bit;
sbit buzzer_dir at TRISC4_bit;

sbit chuaffeur at RC6_bit;
sbit chauffeur_dir at TRISC6_bit;

sbit distributeur at RC5_bit;
sbit distributeur_dir at TRISC5_bit;



unsigned int temp_value, water_quality;
unsigned int alert_addr = 0;

volatile unsigned int alert_dist = 0;
volatile unsigned int mode_nuit = 0;
volatile unsigned int alerte_niv_eau = 0;
volatile unsigned int timer0_counter = 0;

char text[7];

void EnfilerAlerte(int code_alerte){
 EEPROM_Write(alert_addr, code_alerte);
 ++alert_addr;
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
 alert_addr = 0;
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Fin Lecture");
}
void main(){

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
 OPTION_REG.INTEDG = 1;
 OPTION_REG.T0CS = 0;
 OPTION_REG.PSA = 0;
 OPTION_REG.PS2 = 1;
 OPTION_REG.PS1 = 1;
 OPTION_REG.PS0 = 1;


 Lcd_Out(1, 1, "E.Normal");
 Lcd_Out(2, 1, "Jour");

 while(1){

 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "E.Normal");


 temp_value = ADC_Read(1);
 temp_value = (temp_value * 500) / 1023;

 water_quality = ADC_Read(0);
 water_quality = (water_quality * 100) / 1023;
#line 151 "C:/Users/user/Downloads/Micro/main.c"
 if(temp_value < 22){
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "T. Critique");
 EnfilerAlerte(1);
 chuaffeur = 1;
 led_bleu = 1;
 delay_ms(3000);
 led_bleu = 0;
 chuaffeur = 0;
 }

 if(water_quality < 30){
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Q. Delicate");
 led_bleu = 1;
 buzzer = 1;
 EnfilerAlerte(2);
 delay_ms(4000);
 buzzer = 0;
 led_bleu = 0;
 }

 if(mode_nuit == 1){
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Mode nuit");
 EnfilerAlerte(3);
 delay_ms(2000);
 mode_nuit = 0;
 }
 if(alert_dist){
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Distribution...");
 delay_ms(2000);
 alert_dist = 0;
 led_rouge = 0;
 led_bleu = 0;
 led_vert = 0;
 distributeur = 0;
 }
 if(alerte_niv_eau){
 Lcd_Cmd(_LCD_CLEAR);
 Lcd_Out(1, 1, "Niveau eau bas");
 delay_ms(1000);
 }

 if(consultation){
 lireAlertes();
 }

 delay_ms(250);
 }
}

void interrupt(){
 if(INTCON.INTF){
 INTCON.INTF = 0;
 led_rouge = 1;
 led_bleu = 1;
 led_vert = 1;
 distributeur = 1;
 alert_dist = 1;
 }
 if(INTCON.RBIF){
 INTCON.RBIF = 0;
 if(luminosite){
 lamps = 1;
 mode_nuit = 1;
 delay_ms(5000);
 }else{
 lamps = 0;
 }
 if(niveau_eau){
 led_rouge = 1;
 buzzer = 1;

 alerte_niv_eau = 1;
 timer0_counter = 0;
 }
 }


 if (INTCON.TMR0IF == 1) {
 INTCON.TMR0IF = 0;
 TMR0 = 60;

 if (alerte_niv_eau == 1) {
 timer0_counter++;
 if (timer0_counter >= 120) {
 alerte_niv_eau = 0;
 buzzer = 0;
 led_rouge = 0;
 }
 }
 }
}
