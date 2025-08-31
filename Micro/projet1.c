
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

// Autres configurations
sbit Buzzer at RB2_bit;
sbit Chauffage at RD6_bit;
sbit RelaisQualiteEau at RD7_bit;
sbit LEDBleue at RC2_bit;
sbit LEDGreen at RC1_bit;
sbit LEDRed at RC0_bit;
sbit Bouton_Distribution at RB0_bit;  // Bouton pour la distribution
sbit Bouton_Lampe at RB6_bit;         // Bouton pour gérer les lampes
sbit Bouton_Buzzer at RB5_bit;        // Bouton pour activer le buzzer
sbit consulter at RB7_bit;
sbit Lamp1 at RC3_bit;                // Lampe 1
sbit Lamp2 at RC4_bit;                // Lampe 2

// Directions des pins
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

// Variables
unsigned int temp_value, water_quality, luminosity;
volatile unsigned char flag_RB0_interrupt = 0;  // Drapeau pour RB0
volatile unsigned char flag_RBx_interrupt = 0;  // Drapeau pour RB6 et RB7

volatile int alert_active = 0;            // Indicateur d'alerte active
volatile unsigned int timer0_counter = 0; // Compteur pour le Timer0

// Variables globales
unsigned short eeprom_address = 0; // Adresse courante dans l'EEPROM
unsigned short alert_code;         // Code d'alerte

// Fonction pour enregistrer une alerte
void enregistrerAlerte(unsigned short c) {
    EEPROM_Write(eeprom_address, c); // Écrire le code dans l'EEPROM
    eeprom_address++;                  // Incrémenter l'adresse
    if (eeprom_address >= 256) {       // Si l'adresse dépasse la mémoire EEPROM
        eeprom_address = 0;            // Réinitialiser à 0 (écrasement circulaire)
    }
}

void lireAlertes() {
    unsigned short i, c;
    Lcd_Cmd(_LCD_CLEAR);
    Lcd_Out(1, 1, "Lecture des Alertes");
    Delay_ms(2000);

    for (i = 0; i < 256; i++) {
        c = EEPROM_Read(i); // Lire le code à l'adresse i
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
    eeprom_address = 0;
    Lcd_Cmd(_LCD_CLEAR);
    Lcd_Out(1, 1, "Fin Lecture");
}

// Prototypes
void interrupt2();

void main2() {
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
    OPTION_REG.INTEDG = 0; // Détection d'une transition descendante sur RB0
    OPTION_REG.T0CS = 0;   //mode timer
    OPTION_REG.PSA = 0;    //prediviseur utilisé
    OPTION_REG.PS2 = 1;
    OPTION_REG.PS1 = 1;
    OPTION_REG.PS0 = 1;
    TMR0 = 60;
    // Affichage initial
    Lcd_Out(1, 1, "E.Normal");
    Lcd_Out(2, 1, "Jour");

    while (1) {
        // Surveillance de la température
        temp_value = ADC_Read(0); // Lecture du capteur de température (AN0)
        temp_value = (temp_value * 500) / 1023; // Conversion en degré Celsius
                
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
    
        // Gestion des interruptions RB0 et RB4-RB7
        if (flag_RB0_interrupt == 1) {
            flag_RB0_interrupt = 0; // Réinitialisation du drapeau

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
            flag_RBx_interrupt = 0; // Réinitialisation du drapeau

            if (Bouton_Lampe == 0) { // Bouton RB6 pressé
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

            if (alert_active) { // Bouton RB7 pressé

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
        Delay_ms(500); // Pause pour stabilisation
    }
}

// Routine d'interruption
void interrupt() {
    if (INTCON.INTF == 1) { // Vérifie si l'interruption sur RB0 a été déclenchée
        INTCON.INTF = 0;    // Réinitialise le drapeau d'interruption sur RB0
        flag_RB0_interrupt = 1; // Active un drapeau pour signaler l'événement RB0
    }

    if (INTCON.RBIF == 1) { // Vérifie si une interruption sur RB4 à RB7 a été déclenchée
        INTCON.RBIF = 0;    // Réinitialise le drapeau d'interruption sur changement
        flag_RBx_interrupt = 1; // Active un drapeau pour signaler l'événement RBx
        if(Bouton_Buzzer == 0){
               alert_active = 1;
               timer0_counter = 0;
        }
    }
    // Gestion du Timer0
    if (INTCON.TMR0IF == 1) {
        INTCON.TMR0IF = 0; // Réinitialisation du drapeau d'interruption
        TMR0 = 60;         // Recharge la valeur initiale du Timer0

        if (alert_active == 1) {
            timer0_counter++; // Incrémentation du compteur
            if (timer0_counter >= 120) {
                alert_active = 0; // Désactive l'alerte
            }
        }
    }
}