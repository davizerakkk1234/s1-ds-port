#include <nds.h>
#include <fat.h>
#include <stdio.h>
#include <stdint.h>

// Descomente e ajuste para o cabeçalho principal que está na sua pasta include/
// Exemplo: #include "sonic.h" ou #include "ram.h"

// Mapeamento de bits do controle padrão de 3 botões do Mega Drive
#define MD_UP     (1 << 0)
#define MD_DOWN   (1 << 1)
#define MD_LEFT   (1 << 2)
#define MD_RIGHT  (1 << 3)
#define MD_B      (1 << 4)
#define MD_C      (1 << 5)
#define MD_A      (1 << 6)
#define MD_START  (1 << 7)

// Converte os botões do Nintendo DS para o padrão do Mega Drive
uint16_t ler_controles_ds(void) {
    scanKeys();
    uint32_t keys = keysHeld();
    uint16_t md_pad = 0;

    if (keys & KEY_UP)    md_pad |= MD_UP;
    if (keys & KEY_DOWN)  md_pad |= MD_DOWN;
    if (keys & KEY_LEFT)  md_pad |= MD_LEFT;
    if (keys & KEY_RIGHT) md_pad |= MD_RIGHT;

    // Botões de ação (B, A, Y do DS mapeados para A, B, C do Mega Drive)
    if (keys & KEY_Y)     md_pad |= MD_A;
    if (keys & KEY_B)     md_pad |= MD_B;
    if (keys & KEY_A)     md_pad |= MD_C;
    if (keys & KEY_START) md_pad |= MD_START;

    return md_pad;
}

int main(void) {
    // 1. Inicializa o console de texto na tela inferior do DS para debug
    consoleDemoInit();

    // 2. Configura a tela superior para modo gráfico 2D (onde o Sonic será desenhado)
    videoSetMode(MODE_5_2D);
    vramSetBankA(VRAM_A_MAIN_BG);

    iprintf("================================\n");
    iprintf("   SONIC 1 PORT - NINTENDO DS   \n");
    iprintf("================================\n\n");

    // 3. Inicializa o sistema de arquivos (cartão SD / emulador)
    if (fatInitDefault()// Buffer na RAM do DS para guardar a ROM do Sonic 1 (512 KB)
uint8_t *sonic1_rom = NULL;

FILE *rom_file = fopen("fat:/sonic1.bin", "rb");
if (rom_file != NULL) {
    fseek(rom_file, 0, SEEK_END);
    long rom_size = ftell(rom_file);
    rewind(rom_file);

    sonic1_rom = (uint8_t *)malloc(rom_size);
    if (sonic1_rom != NULL) {
        fread(sonic1_rom, 1, rom_size, rom_file);
        iprintf("[OK] ROM carregada (%ld bytes)!\n", rom_size);
    } else {
        iprintf("[ERRO] Memoria RAM insuficiente!\n");
    }
    fclose(rom_file);
} else {
    iprintf("[ERRO] sonic1.bin nao encontrado na raiz do SD!\n");
}
) {
        iprintf("[OK] Sistema de arquivos pronto.\n");
    } else {
        iprintf("[AVISO] Falha ao iniciar FAT.\n");
    }

    // -----------------------------------------------------------------
    // TODO: Chamar aqui a função de inicialização do s1-port
    // Exemplo: Sonic_Init();
    // -----------------------------------------------------------------
    iprintf("[OK] Motor inicializado.\n");
    iprintf("\nPressione START para testar...\n");

    // 4. Loop principal do jogo (60 quadros por segundo)
    while (pmMainLoop()) {
        // Espera o V-Blank da tela do DS (sincroniza em ~60Hz)
        swiWaitForVBlank();

        // Lê os botões do DS convertidos para Mega Drive
        uint16_t controle = ler_controles_ds();

        // Teste visual de botões na tela inferior
        if (controle & MD_START) {
            iprintf("\x1b[12;0HBotao START pressionado!   ");
        } else {
            iprintf("\x1b[12;0HAguardando entrada...      ");
        }

        // -------------------------------------------------------------
        // TODO: Chamar aqui o frame de lógica e renderização do Sonic 1
        // Exemplo: Sonic_Frame(controle);
        // -------------------------------------------------------------
    }

    return 0;
}
