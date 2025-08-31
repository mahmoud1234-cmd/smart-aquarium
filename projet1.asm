
_enregistrerAlerte:

;projet1.c,59 :: 		void enregistrerAlerte(unsigned short c) {
;projet1.c,60 :: 		EEPROM_Write(eeprom_address, c); // Écrire le code dans l'EEPROM
	MOVF       _eeprom_address+0, 0
	MOVWF      FARG_EEPROM_Write_Address+0
	MOVF       FARG_enregistrerAlerte_c+0, 0
	MOVWF      FARG_EEPROM_Write_data_+0
	CALL       _EEPROM_Write+0
;projet1.c,61 :: 		eeprom_address++;                  // Incrémenter l'adresse
	INCF       _eeprom_address+0, 1
;projet1.c,62 :: 		if (eeprom_address >= 256) {       // Si l'adresse dépasse la mémoire EEPROM
	MOVLW      128
	MOVWF      R0+0
	MOVLW      128
	XORLW      1
	SUBWF      R0+0, 0
	BTFSS      STATUS+0, 2
	GOTO       L__enregistrerAlerte35
	MOVLW      0
	SUBWF      _eeprom_address+0, 0
L__enregistrerAlerte35:
	BTFSS      STATUS+0, 0
	GOTO       L_enregistrerAlerte0
;projet1.c,63 :: 		eeprom_address = 0;            // Réinitialiser à 0 (écrasement circulaire)
	CLRF       _eeprom_address+0
;projet1.c,64 :: 		}
L_enregistrerAlerte0:
;projet1.c,65 :: 		}
L_end_enregistrerAlerte:
	RETURN
; end of _enregistrerAlerte

_lireAlertes:

;projet1.c,67 :: 		void lireAlertes() {
;projet1.c,69 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,70 :: 		Lcd_Out(1, 1, "Lecture des Alertes");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr1_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,71 :: 		Delay_ms(2000);
	MOVLW      21
	MOVWF      R11+0
	MOVLW      75
	MOVWF      R12+0
	MOVLW      190
	MOVWF      R13+0
L_lireAlertes1:
	DECFSZ     R13+0, 1
	GOTO       L_lireAlertes1
	DECFSZ     R12+0, 1
	GOTO       L_lireAlertes1
	DECFSZ     R11+0, 1
	GOTO       L_lireAlertes1
	NOP
;projet1.c,73 :: 		for (i = 0; i < 256; i++) {
	CLRF       lireAlertes_i_L0+0
L_lireAlertes2:
	MOVLW      128
	MOVWF      R0+0
	MOVLW      128
	XORLW      1
	SUBWF      R0+0, 0
	BTFSS      STATUS+0, 2
	GOTO       L__lireAlertes37
	MOVLW      0
	SUBWF      lireAlertes_i_L0+0, 0
L__lireAlertes37:
	BTFSC      STATUS+0, 0
	GOTO       L_lireAlertes3
;projet1.c,74 :: 		c = EEPROM_Read(i); // Lire le code à l'adresse i
	MOVF       lireAlertes_i_L0+0, 0
	MOVWF      FARG_EEPROM_Read_Address+0
	CALL       _EEPROM_Read+0
	MOVF       R0+0, 0
	MOVWF      lireAlertes_c_L0+0
;projet1.c,75 :: 		EEPROM_Write(i, 0xFF);
	MOVF       lireAlertes_i_L0+0, 0
	MOVWF      FARG_EEPROM_Write_Address+0
	MOVLW      255
	MOVWF      FARG_EEPROM_Write_data_+0
	CALL       _EEPROM_Write+0
;projet1.c,76 :: 		if (c == 0xFF) {    // Fin de données (EEPROM effacée par défaut)
	MOVF       lireAlertes_c_L0+0, 0
	XORLW      255
	BTFSS      STATUS+0, 2
	GOTO       L_lireAlertes5
;projet1.c,77 :: 		break;
	GOTO       L_lireAlertes3
;projet1.c,78 :: 		}
L_lireAlertes5:
;projet1.c,81 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,82 :: 		Lcd_Out(1, 1, "Alerte:");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr2_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,83 :: 		if (c == 1) {
	MOVF       lireAlertes_c_L0+0, 0
	XORLW      1
	BTFSS      STATUS+0, 2
	GOTO       L_lireAlertes6
;projet1.c,84 :: 		Lcd_Out(2, 1, "Temperature");
	MOVLW      2
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr3_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,86 :: 		} else if (c == 2) {
	GOTO       L_lireAlertes7
L_lireAlertes6:
	MOVF       lireAlertes_c_L0+0, 0
	XORLW      2
	BTFSS      STATUS+0, 2
	GOTO       L_lireAlertes8
;projet1.c,87 :: 		Lcd_Out(2, 1, "Qualite Eau");
	MOVLW      2
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr4_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,88 :: 		} else if (c == 3) {
	GOTO       L_lireAlertes9
L_lireAlertes8:
	MOVF       lireAlertes_c_L0+0, 0
	XORLW      3
	BTFSS      STATUS+0, 2
	GOTO       L_lireAlertes10
;projet1.c,89 :: 		Lcd_Out(2, 1, "Niveau Eau Bas");
	MOVLW      2
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr5_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,90 :: 		}
L_lireAlertes10:
L_lireAlertes9:
L_lireAlertes7:
;projet1.c,91 :: 		Delay_ms(2000);
	MOVLW      21
	MOVWF      R11+0
	MOVLW      75
	MOVWF      R12+0
	MOVLW      190
	MOVWF      R13+0
L_lireAlertes11:
	DECFSZ     R13+0, 1
	GOTO       L_lireAlertes11
	DECFSZ     R12+0, 1
	GOTO       L_lireAlertes11
	DECFSZ     R11+0, 1
	GOTO       L_lireAlertes11
	NOP
;projet1.c,73 :: 		for (i = 0; i < 256; i++) {
	INCF       lireAlertes_i_L0+0, 1
;projet1.c,92 :: 		}
	GOTO       L_lireAlertes2
L_lireAlertes3:
;projet1.c,93 :: 		eeprom_address = 0;
	CLRF       _eeprom_address+0
;projet1.c,94 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,95 :: 		Lcd_Out(1, 1, "Fin Lecture");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr6_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,96 :: 		}
L_end_lireAlertes:
	RETURN
; end of _lireAlertes

_main2:

;projet1.c,101 :: 		void main2() {
;projet1.c,103 :: 		TRISA = 0xFF; // Entrées analogiques (capteurs)
	MOVLW      255
	MOVWF      TRISA+0
;projet1.c,104 :: 		TRISB = 0xFF; // Port B en entrée
	MOVLW      255
	MOVWF      TRISB+0
;projet1.c,105 :: 		TRISC = 0x00; // Port C en sortie (LEDs et lampes)
	CLRF       TRISC+0
;projet1.c,106 :: 		TRISD = 0x00; // Port D en sortie (LCD)
	CLRF       TRISD+0
;projet1.c,109 :: 		PORTA = 0x00;
	CLRF       PORTA+0
;projet1.c,110 :: 		PORTB = 0x00;
	CLRF       PORTB+0
;projet1.c,111 :: 		PORTC = 0x00;
	CLRF       PORTC+0
;projet1.c,112 :: 		PORTD = 0x00;
	CLRF       PORTD+0
;projet1.c,115 :: 		ADC_Init();      // Initialisation de l'ADC
	CALL       _ADC_Init+0
;projet1.c,116 :: 		Lcd_Init();      // Initialisation du LCD
	CALL       _Lcd_Init+0
;projet1.c,117 :: 		Delay_ms(100);   // Délai pour stabilisation
	MOVLW      2
	MOVWF      R11+0
	MOVLW      4
	MOVWF      R12+0
	MOVLW      186
	MOVWF      R13+0
L_main212:
	DECFSZ     R13+0, 1
	GOTO       L_main212
	DECFSZ     R12+0, 1
	GOTO       L_main212
	DECFSZ     R11+0, 1
	GOTO       L_main212
	NOP
;projet1.c,118 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,119 :: 		Lcd_Cmd(_LCD_CURSOR_OFF);
	MOVLW      12
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,122 :: 		INTCON.GIE = 1;        // Active les interruptions globales
	BSF        INTCON+0, 7
;projet1.c,123 :: 		INTCON.PEIE = 1;       // Active les interruptions périphériques
	BSF        INTCON+0, 6
;projet1.c,124 :: 		INTCON.T0IE = 1;       // activation interruptions timer
	BSF        INTCON+0, 5
;projet1.c,125 :: 		INTCON.INTE = 1;       // Active l'interruption externe sur RB0
	BSF        INTCON+0, 4
;projet1.c,126 :: 		INTCON.RBIE = 1;       // Active l'interruption sur changement sur RB4 à RB7
	BSF        INTCON+0, 3
;projet1.c,127 :: 		OPTION_REG.INTEDG = 0; // Détection d'une transition descendante sur RB0
	BCF        OPTION_REG+0, 6
;projet1.c,128 :: 		OPTION_REG.T0CS = 0;   //mode timer
	BCF        OPTION_REG+0, 5
;projet1.c,129 :: 		OPTION_REG.PSA = 0;    //prediviseur utilisé
	BCF        OPTION_REG+0, 3
;projet1.c,130 :: 		OPTION_REG.PS2 = 1;
	BSF        OPTION_REG+0, 2
;projet1.c,131 :: 		OPTION_REG.PS1 = 1;
	BSF        OPTION_REG+0, 1
;projet1.c,132 :: 		OPTION_REG.PS0 = 1;
	BSF        OPTION_REG+0, 0
;projet1.c,133 :: 		TMR0 = 60;
	MOVLW      60
	MOVWF      TMR0+0
;projet1.c,135 :: 		Lcd_Out(1, 1, "E.Normal");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr7_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,136 :: 		Lcd_Out(2, 1, "Jour");
	MOVLW      2
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr8_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,138 :: 		while (1) {
L_main213:
;projet1.c,140 :: 		temp_value = ADC_Read(0); // Lecture du capteur de température (AN0)
	CLRF       FARG_ADC_Read_channel+0
	CALL       _ADC_Read+0
	MOVF       R0+0, 0
	MOVWF      _temp_value+0
	MOVF       R0+1, 0
	MOVWF      _temp_value+1
;projet1.c,141 :: 		temp_value = (temp_value * 500) / 1023; // Conversion en degré Celsius
	MOVLW      244
	MOVWF      R4+0
	MOVLW      1
	MOVWF      R4+1
	CALL       _Mul_16X16_U+0
	MOVLW      255
	MOVWF      R4+0
	MOVLW      3
	MOVWF      R4+1
	CALL       _Div_16X16_U+0
	MOVF       R0+0, 0
	MOVWF      _temp_value+0
	MOVF       R0+1, 0
	MOVWF      _temp_value+1
;projet1.c,143 :: 		water_quality = ADC_Read(1);
	MOVLW      1
	MOVWF      FARG_ADC_Read_channel+0
	CALL       _ADC_Read+0
	MOVF       R0+0, 0
	MOVWF      _water_quality+0
	MOVF       R0+1, 0
	MOVWF      _water_quality+1
;projet1.c,144 :: 		water_quality = (water_quality * 100) / 1023;
	MOVLW      100
	MOVWF      R4+0
	MOVLW      0
	MOVWF      R4+1
	CALL       _Mul_16X16_U+0
	MOVLW      255
	MOVWF      R4+0
	MOVLW      3
	MOVWF      R4+1
	CALL       _Div_16X16_U+0
	MOVF       R0+0, 0
	MOVWF      _water_quality+0
	MOVF       R0+1, 0
	MOVWF      _water_quality+1
;projet1.c,147 :: 		if (temp_value < 20) {
	MOVLW      0
	SUBWF      _temp_value+1, 0
	BTFSS      STATUS+0, 2
	GOTO       L__main239
	MOVLW      20
	SUBWF      _temp_value+0, 0
L__main239:
	BTFSC      STATUS+0, 0
	GOTO       L_main215
;projet1.c,148 :: 		Chauffage = 1;
	BSF        RD6_bit+0, BitPos(RD6_bit+0)
;projet1.c,149 :: 		LEDBleue = 1;
	BSF        RC2_bit+0, BitPos(RC2_bit+0)
;projet1.c,150 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,151 :: 		Lcd_Out(1, 1, "Temp. Critique");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr9_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,152 :: 		Delay_ms(3000);
	MOVLW      31
	MOVWF      R11+0
	MOVLW      113
	MOVWF      R12+0
	MOVLW      30
	MOVWF      R13+0
L_main216:
	DECFSZ     R13+0, 1
	GOTO       L_main216
	DECFSZ     R12+0, 1
	GOTO       L_main216
	DECFSZ     R11+0, 1
	GOTO       L_main216
	NOP
;projet1.c,153 :: 		Chauffage = 0;
	BCF        RD6_bit+0, BitPos(RD6_bit+0)
;projet1.c,154 :: 		LEDBleue = 0;
	BCF        RC2_bit+0, BitPos(RC2_bit+0)
;projet1.c,155 :: 		enregistrerAlerte(1);
	MOVLW      1
	MOVWF      FARG_enregistrerAlerte_c+0
	CALL       _enregistrerAlerte+0
;projet1.c,156 :: 		}
L_main215:
;projet1.c,158 :: 		if (water_quality > 70) {
	MOVF       _water_quality+1, 0
	SUBLW      0
	BTFSS      STATUS+0, 2
	GOTO       L__main240
	MOVF       _water_quality+0, 0
	SUBLW      70
L__main240:
	BTFSC      STATUS+0, 0
	GOTO       L_main217
;projet1.c,159 :: 		Buzzer = 1;
	BSF        RB2_bit+0, BitPos(RB2_bit+0)
;projet1.c,160 :: 		RelaisQualiteEau = 1;
	BSF        RD7_bit+0, BitPos(RD7_bit+0)
;projet1.c,161 :: 		LEDBleue = 1;
	BSF        RC2_bit+0, BitPos(RC2_bit+0)
;projet1.c,162 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,163 :: 		Lcd_Out(1, 1, "Q.Delicate");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr10_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,164 :: 		Delay_ms(4000);
	MOVLW      41
	MOVWF      R11+0
	MOVLW      150
	MOVWF      R12+0
	MOVLW      127
	MOVWF      R13+0
L_main218:
	DECFSZ     R13+0, 1
	GOTO       L_main218
	DECFSZ     R12+0, 1
	GOTO       L_main218
	DECFSZ     R11+0, 1
	GOTO       L_main218
;projet1.c,165 :: 		Buzzer = 0;
	BCF        RB2_bit+0, BitPos(RB2_bit+0)
;projet1.c,166 :: 		RelaisQualiteEau = 0;
	BCF        RD7_bit+0, BitPos(RD7_bit+0)
;projet1.c,167 :: 		LEDBleue = 0;
	BCF        RC2_bit+0, BitPos(RC2_bit+0)
;projet1.c,168 :: 		enregistrerAlerte(2);
	MOVLW      2
	MOVWF      FARG_enregistrerAlerte_c+0
	CALL       _enregistrerAlerte+0
;projet1.c,169 :: 		}
L_main217:
;projet1.c,172 :: 		if (flag_RB0_interrupt == 1) {
	MOVF       _flag_RB0_interrupt+0, 0
	XORLW      1
	BTFSS      STATUS+0, 2
	GOTO       L_main219
;projet1.c,173 :: 		flag_RB0_interrupt = 0; // Réinitialisation du drapeau
	CLRF       _flag_RB0_interrupt+0
;projet1.c,175 :: 		LEDRed = 1;
	BSF        RC0_bit+0, BitPos(RC0_bit+0)
;projet1.c,176 :: 		LEDGreen = 1;
	BSF        RC1_bit+0, BitPos(RC1_bit+0)
;projet1.c,177 :: 		LEDBleue = 1;
	BSF        RC2_bit+0, BitPos(RC2_bit+0)
;projet1.c,178 :: 		Lamp1 = 0;
	BCF        RC3_bit+0, BitPos(RC3_bit+0)
;projet1.c,179 :: 		Lamp2 = 0;
	BCF        RC4_bit+0, BitPos(RC4_bit+0)
;projet1.c,180 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,181 :: 		Lcd_Out(1, 1, "Dist...");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr11_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,182 :: 		Delay_ms(4000);
	MOVLW      41
	MOVWF      R11+0
	MOVLW      150
	MOVWF      R12+0
	MOVLW      127
	MOVWF      R13+0
L_main220:
	DECFSZ     R13+0, 1
	GOTO       L_main220
	DECFSZ     R12+0, 1
	GOTO       L_main220
	DECFSZ     R11+0, 1
	GOTO       L_main220
;projet1.c,183 :: 		LEDRed = 0;
	BCF        RC0_bit+0, BitPos(RC0_bit+0)
;projet1.c,184 :: 		LEDGreen = 0;
	BCF        RC1_bit+0, BitPos(RC1_bit+0)
;projet1.c,185 :: 		LEDBleue = 0;
	BCF        RC2_bit+0, BitPos(RC2_bit+0)
;projet1.c,186 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,187 :: 		Lcd_Out(1, 1, "E.Normal");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr12_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,188 :: 		Lcd_Out(2, 1, "Jour");
	MOVLW      2
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr13_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,189 :: 		}
L_main219:
;projet1.c,191 :: 		if (flag_RBx_interrupt == 1) {
	MOVF       _flag_RBx_interrupt+0, 0
	XORLW      1
	BTFSS      STATUS+0, 2
	GOTO       L_main221
;projet1.c,192 :: 		flag_RBx_interrupt = 0; // Réinitialisation du drapeau
	CLRF       _flag_RBx_interrupt+0
;projet1.c,194 :: 		if (Bouton_Lampe == 0) { // Bouton RB6 pressé
	BTFSC      RB6_bit+0, BitPos(RB6_bit+0)
	GOTO       L_main222
;projet1.c,195 :: 		Lamp1 = 1;
	BSF        RC3_bit+0, BitPos(RC3_bit+0)
;projet1.c,196 :: 		Lamp2 = 1;
	BSF        RC4_bit+0, BitPos(RC4_bit+0)
;projet1.c,197 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,198 :: 		Lcd_Out(1, 1, "Lampe Allumee");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr14_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,199 :: 		enregistrerAlerte(3);
	MOVLW      3
	MOVWF      FARG_enregistrerAlerte_c+0
	CALL       _enregistrerAlerte+0
;projet1.c,200 :: 		Delay_ms(3000);
	MOVLW      31
	MOVWF      R11+0
	MOVLW      113
	MOVWF      R12+0
	MOVLW      30
	MOVWF      R13+0
L_main223:
	DECFSZ     R13+0, 1
	GOTO       L_main223
	DECFSZ     R12+0, 1
	GOTO       L_main223
	DECFSZ     R11+0, 1
	GOTO       L_main223
	NOP
;projet1.c,201 :: 		Lamp1 = 0;
	BCF        RC3_bit+0, BitPos(RC3_bit+0)
;projet1.c,202 :: 		Lamp2 = 0;
	BCF        RC4_bit+0, BitPos(RC4_bit+0)
;projet1.c,203 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,204 :: 		Lcd_Out(1, 1, "E.Normal");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr15_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,205 :: 		Lcd_Out(2, 1, "Jour");
	MOVLW      2
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr16_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,206 :: 		}
L_main222:
;projet1.c,207 :: 		}
L_main221:
;projet1.c,209 :: 		if (alert_active) { // Bouton RB7 pressé
	MOVF       _alert_active+0, 0
	IORWF      _alert_active+1, 0
	BTFSC      STATUS+0, 2
	GOTO       L_main224
;projet1.c,211 :: 		Buzzer = 1;
	BSF        RB2_bit+0, BitPos(RB2_bit+0)
;projet1.c,212 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,213 :: 		Lcd_Out(1, 1, "Buzzer Actif");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr17_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,215 :: 		}else{
	GOTO       L_main225
L_main224:
;projet1.c,216 :: 		Buzzer = 0;
	BCF        RB2_bit+0, BitPos(RB2_bit+0)
;projet1.c,217 :: 		Lcd_Cmd(_LCD_CLEAR);
	MOVLW      1
	MOVWF      FARG_Lcd_Cmd_out_char+0
	CALL       _Lcd_Cmd+0
;projet1.c,218 :: 		Lcd_Out(1, 1, "E.Normal");
	MOVLW      1
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr18_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,219 :: 		Lcd_Out(2, 1, "Jour");
	MOVLW      2
	MOVWF      FARG_Lcd_Out_row+0
	MOVLW      1
	MOVWF      FARG_Lcd_Out_column+0
	MOVLW      ?lstr19_projet1+0
	MOVWF      FARG_Lcd_Out_text+0
	CALL       _Lcd_Out+0
;projet1.c,220 :: 		}
L_main225:
;projet1.c,221 :: 		if(consulter == 1){
	BTFSS      RB7_bit+0, BitPos(RB7_bit+0)
	GOTO       L_main226
;projet1.c,222 :: 		lireAlertes();
	CALL       _lireAlertes+0
;projet1.c,223 :: 		}
L_main226:
;projet1.c,224 :: 		Delay_ms(500); // Pause pour stabilisation
	MOVLW      6
	MOVWF      R11+0
	MOVLW      19
	MOVWF      R12+0
	MOVLW      173
	MOVWF      R13+0
L_main227:
	DECFSZ     R13+0, 1
	GOTO       L_main227
	DECFSZ     R12+0, 1
	GOTO       L_main227
	DECFSZ     R11+0, 1
	GOTO       L_main227
	NOP
	NOP
;projet1.c,225 :: 		}
	GOTO       L_main213
;projet1.c,226 :: 		}
L_end_main2:
	RETURN
; end of _main2

_interrupt:
	MOVWF      R15+0
	SWAPF      STATUS+0, 0
	CLRF       STATUS+0
	MOVWF      ___saveSTATUS+0
	MOVF       PCLATH+0, 0
	MOVWF      ___savePCLATH+0
	CLRF       PCLATH+0

;projet1.c,229 :: 		void interrupt() {
;projet1.c,230 :: 		if (INTCON.INTF == 1) { // Vérifie si l'interruption sur RB0 a été déclenchée
	BTFSS      INTCON+0, 1
	GOTO       L_interrupt28
;projet1.c,231 :: 		INTCON.INTF = 0;    // Réinitialise le drapeau d'interruption sur RB0
	BCF        INTCON+0, 1
;projet1.c,232 :: 		flag_RB0_interrupt = 1; // Active un drapeau pour signaler l'événement RB0
	MOVLW      1
	MOVWF      _flag_RB0_interrupt+0
;projet1.c,233 :: 		}
L_interrupt28:
;projet1.c,235 :: 		if (INTCON.RBIF == 1) { // Vérifie si une interruption sur RB4 à RB7 a été déclenchée
	BTFSS      INTCON+0, 0
	GOTO       L_interrupt29
;projet1.c,236 :: 		INTCON.RBIF = 0;    // Réinitialise le drapeau d'interruption sur changement
	BCF        INTCON+0, 0
;projet1.c,237 :: 		flag_RBx_interrupt = 1; // Active un drapeau pour signaler l'événement RBx
	MOVLW      1
	MOVWF      _flag_RBx_interrupt+0
;projet1.c,238 :: 		if(Bouton_Buzzer == 0){
	BTFSC      RB5_bit+0, BitPos(RB5_bit+0)
	GOTO       L_interrupt30
;projet1.c,239 :: 		alert_active = 1;
	MOVLW      1
	MOVWF      _alert_active+0
	MOVLW      0
	MOVWF      _alert_active+1
;projet1.c,240 :: 		timer0_counter = 0;
	CLRF       _timer0_counter+0
	CLRF       _timer0_counter+1
;projet1.c,241 :: 		}
L_interrupt30:
;projet1.c,242 :: 		}
L_interrupt29:
;projet1.c,244 :: 		if (INTCON.TMR0IF == 1) {
	BTFSS      INTCON+0, 2
	GOTO       L_interrupt31
;projet1.c,245 :: 		INTCON.TMR0IF = 0; // Réinitialisation du drapeau d'interruption
	BCF        INTCON+0, 2
;projet1.c,246 :: 		TMR0 = 60;         // Recharge la valeur initiale du Timer0
	MOVLW      60
	MOVWF      TMR0+0
;projet1.c,248 :: 		if (alert_active == 1) {
	MOVLW      0
	XORWF      _alert_active+1, 0
	BTFSS      STATUS+0, 2
	GOTO       L__interrupt43
	MOVLW      1
	XORWF      _alert_active+0, 0
L__interrupt43:
	BTFSS      STATUS+0, 2
	GOTO       L_interrupt32
;projet1.c,249 :: 		timer0_counter++; // Incrémentation du compteur
	MOVF       _timer0_counter+0, 0
	ADDLW      1
	MOVWF      R0+0
	MOVLW      0
	BTFSC      STATUS+0, 0
	ADDLW      1
	ADDWF      _timer0_counter+1, 0
	MOVWF      R0+1
	MOVF       R0+0, 0
	MOVWF      _timer0_counter+0
	MOVF       R0+1, 0
	MOVWF      _timer0_counter+1
;projet1.c,250 :: 		if (timer0_counter >= 120) {
	MOVLW      0
	SUBWF      _timer0_counter+1, 0
	BTFSS      STATUS+0, 2
	GOTO       L__interrupt44
	MOVLW      120
	SUBWF      _timer0_counter+0, 0
L__interrupt44:
	BTFSS      STATUS+0, 0
	GOTO       L_interrupt33
;projet1.c,251 :: 		alert_active = 0; // Désactive l'alerte
	CLRF       _alert_active+0
	CLRF       _alert_active+1
;projet1.c,252 :: 		}
L_interrupt33:
;projet1.c,253 :: 		}
L_interrupt32:
;projet1.c,254 :: 		}
L_interrupt31:
;projet1.c,255 :: 		}
L_end_interrupt:
L__interrupt42:
	MOVF       ___savePCLATH+0, 0
	MOVWF      PCLATH+0
	SWAPF      ___saveSTATUS+0, 0
	MOVWF      STATUS+0
	SWAPF      R15+0, 1
	SWAPF      R15+0, 0
	RETFIE
; end of _interrupt

projet1____?ag:

L_end_projet1___?ag:
	RETURN
; end of projet1____?ag
