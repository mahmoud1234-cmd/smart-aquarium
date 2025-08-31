// Configuration des pins pour le LCD
sbit LCD_RS at RD0_bit;
sbit LCD_EN at RD1_bit;
sbit LCD_D4 at RD2_bit;
sbit LCD_D5 at RD3_bit;
sbit LCD_D6 at RD4_bit;
sbit LCD_D7 at RD5_bit;

// Directions des pins LCD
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

//Variable globale.

unsigned int temp_value, water_quality;
unsigned int alert_addr = 0;

volatile unsigned int alert_dist = 0;
volatile unsigned int mode_nuit = 0;
volatile unsigned int alerte_niv_eau = 0;
volatile unsigned int timer0_counter = 0; // Compteur pour le Timer0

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
        c = EEPROM_Read(i); // Lire le code ? l'adresse i
        EEPROM_Write(i, 0xFF);
        if (c == 0xFF) {    // Fin de données (EEPROM effacée par défaut)
            break;
        }

        // Afficher le type d'alerte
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
    // Configuration des directions
    TRISA = 0xFF; // Entrées analogiques (capteurs)
    TRISB = 0xFF; // Port B en entrée
    TRISC = 0x00; // Port C en sortie (LEDs et lampes)
    TRISD = 0x00; // Port D en sortie (LCD)

    // Initialisation des ports
    PORTA = 0x00;
    PORTB = 0x00;
    PORTC = 0x00;
    PORTD = 0x00;
    
    // Initialisation des modules
    ADC_Init();      // Initialisation de l'ADC
    Lcd_Init();      // Initialisation du LCD
    Delay_ms(100);   // Délai pour stabilisation
    Lcd_Cmd(_LCD_CLEAR);
    Lcd_Cmd(_LCD_CURSOR_OFF);
    
    // Configuration des interruptions
    INTCON.GIE = 1;        // Active les interruptions globales
    INTCON.PEIE = 1;       // Active les interruptions périphériques
    INTCON.T0IE = 1;       // activation interruptions timer
    INTCON.INTE = 1;       // Active l'interruption externe sur RB0
    INTCON.RBIE = 1;       // Active l'interruption sur changement sur RB4 à RB7
    OPTION_REG.INTEDG = 1; // Détection d'une transition descendante sur RB0
    OPTION_REG.T0CS = 0;   //mode timer
    OPTION_REG.PSA = 0;    //prediviseur utilisé
    OPTION_REG.PS2 = 1;
    OPTION_REG.PS1 = 1;
    OPTION_REG.PS0 = 1;
    
    // Affichage initial
    Lcd_Out(1, 1, "E.Normal");
    Lcd_Out(2, 1, "Jour");
    
    while(1){
    
        Lcd_Cmd(_LCD_CLEAR);
        Lcd_Out(1, 1, "E.Normal");
        
        // Surveillance de la température
        temp_value = ADC_Read(1); // Lecture du capteur de température (AN1)
        temp_value = (temp_value * 500) / 1023; // Conversion en degré Celsius

        water_quality = ADC_Read(0);
        water_quality = (water_quality * 100) / 1023;
        
        /*WordToStr(water_quality, text);

        Lcd_Cmd(_LCD_CLEAR);
        Lcd_Out(1, 1, text);
        delay_ms(1000);   */
        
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
            //affichage
            alerte_niv_eau = 1;
            timer0_counter = 0;
        }
    }
    
        // Gestion du Timer0
    if (INTCON.TMR0IF == 1) {
        INTCON.TMR0IF = 0; // Réinitialisation du drapeau d'interruption
        TMR0 = 60;         // Recharge la valeur initiale du Timer0

        if (alerte_niv_eau == 1) {
            timer0_counter++; // Incrémentation du compteur
            if (timer0_counter >= 120) {
                alerte_niv_eau = 0; // Désactive l'alerte
                buzzer = 0;
                led_rouge = 0;
            }
        }
    }
}