# Acuidade Visual

Tabela de Snellen para iPhone, iPad e Android que **mede a distância do
paciente pela câmera frontal** e ajusta o tamanho das letras em tempo real.
Assim, o próprio aparelho substitui o projetor ou o monitor.

> Ferramenta de triagem. Não substitui o exame oftalmológico completo.

## Como funciona

**1. Tamanho da letra.** A letra 20/20 ocupa 5 minutos de arco:

```
altura_mm = 2 × distância × tan(5′ × (x/20) / 2)   (linha 20/x)
altura_px = altura_mm × pixels_por_mm_da_tela
```

| Distância | 20/20 | 20/200 |
|---|---|---|
| 40 cm | 0,58 mm | 5,8 mm |
| 3 m | 4,4 mm | 44 mm |
| 6 m | 8,7 mm | 87 mm |

**2. Pixels por mm da tela.** No iPhone e no iPad, o valor vem de uma tabela
por modelo (`lib/src/screen_density.dart`). No Android, ou para conferir,
existe a calibração com cartão de crédito (85,60 mm).

**3. Distância pela câmera.** O ML Kit detecta o rosto e o contorno dos olhos.
A distância entre os olhos em pixels é convertida em distância real pelo
modelo pinhole:

```
distância = focal_px × DP_mm / DP_px
```

- **DP_mm**: distância pupilar do paciente. O padrão é 63 mm; digite a real
  se souber.
- **focal_px**: vem da calibração da câmera, feita uma vez por aparelho: uma
  pessoa com DP conhecida fica a uma distância medida com trena. Sem
  calibrar, o app usa uma estimativa genérica (FOV de 70°).
- O app usa a mediana dos últimos 9 quadros, corrige a rotação da cabeça
  (yaw) e só redimensiona as letras quando a distância muda mais de 2 %.

## Uso na tela da tabela

| Gesto | Ação |
|---|---|
| Toque na metade de cima | Linha maior |
| Toque na metade de baixo | Linha menor |
| Arrastar para o lado | Sorteia outras letras |
| Toque longo | Mostra/oculta informações |

Optótipos disponíveis: letras Sloan (C D H K N O V Z, desenhadas em grade
5×5) e E direcional. Há um modo espelho para teste com espelho.

## Versão para notebook (navegador + passador de slides)

Arquivo único em [`docs/index.html`](docs/index.html). Roda no Chrome, Edge,
Firefox ou Safari, no Windows, Mac ou Linux, sem instalar nada.

**Abrir:** baixe o arquivo e dê dois cliques. Ou publique pelo GitHub Pages
(Settings → Pages → *Deploy from a branch* → `main` / `/docs`) e acesse
`https://arthureldo.github.io/Acuidade-visual/`.

**Configurar** (tecla `C`):
1. **Tela:** informe a diagonal em polegadas (ex.: 15,6) ou calibre com um
   cartão. Confira com uma régua a barra de 100 mm. Use a tela onde a tabela
   vai aparecer: se for monitor externo ou TV, configure nela.
2. **Distância:** digite em metros ou meça com a câmera. Com espelho,
   informe o percurso total; as letras saem invertidas.
3. **Câmera (opcional):**
   - *Calibrar a câmera* (uma vez por notebook): sente-se a 60 cm medidos
     com régua. A íris (~11,7 mm) dá a escala da webcam.
   - *Medir DP de perto*: o paciente olha para a tela a 50–80 cm. A DP é
     calculada pela razão entre a distância dos olhos e o tamanho da íris,
     sem depender da distância.
   - *Medir distância*: com o paciente no lugar do exame,
     distância = focal × DP / DP_em_pixels.
   - Rostos pequenos (3–6 m) são encontrados com recortes ampliados da
     imagem e depois acompanhados quadro a quadro.
   - **Com refrator (Greens):** a câmera não vê o rosto. Use o **alvo no
     celular** ([`docs/alvo.html`](docs/alvo.html), com QR code no painel):
     dois pontos verdes sobre fundo preto, com o celular encostado no
     refrator na altura dos olhos. A distância entre os centros é medida uma
     vez com régua. Em teste simulado com webcam 720p, o erro ficou abaixo
     de 0,5 % até 6 m. Também dá para guardar a distância em **salas salvas**.

**Passador de slides:**

| Tecla | Ação |
|---|---|
| PgDn / → / ↓ / Espaço | Linha menor |
| PgUp / ← / ↑ | Linha maior |
| **Segurar** avançar (→/PgDn) ~0,6 s | Sortear letras (passadores de 2 botões, ex.: Logitech Spotlight) |
| **Segurar** voltar (←/PgUp) ~0,6 s | Trocar o modo de visualização |
| B ou `.` (botão de tela preta) | Sortear letras |
| F5 (botão de apresentação) | Modo: tabela / coluna / linha / optótipo |
| O ou clique duplo na tabela | Trocar o optótipo |
| V ou 3 cliques na tabela | Ligar/desligar a coluna única (vertical) |
| 1–9, 0 | Ir para uma linha |
| M / D / I / L | Espelho / duocromo / branco sobre preto / isolar linha |
| H / F / C | Informações / tela cheia / configurações |

**Opções da tabela:**
- **Optótipos:** letras Sloan, números, HOTV, figuras infantis (casa, coração,
  quadrado, círculo), figuras (praia e animais: guarda-chuva, bola, peixe, golfinho, balde, tridente, castelo de areia, cavalo, coelho, elefante, girafa, gato), E direcional e C de Landolt (8 direções).
- **Modos de visualização:** tabela completa, coluna única, linha única e
  optótipo único.
- **Notações:** Snellen em 20/x ou 6/x, com decimal, logMAR e Jaeger
  (equivalência aproximada) opcionais.
- **Outras:** linhas abaixo de 20/20, branco sobre preto, isolamento de
  linha, duocromo, distância em metros ou pés.
- **Mouse:** rolar troca a linha; clicar numa linha a marca.

A detecção usa o MediaPipe Face Landmarker e precisa de internet na
primeira vez, para baixar o modelo. Todo o processamento acontece no
computador; nenhuma imagem é enviada. A tabela em si funciona offline.

Precisão observada em teste com imagem sintética numa câmera 720p: ~1 % a
4 m e ~9 % a 6 m (a DP cai para ~9 px). Uma webcam 1080p melhora o alcance.

## Rodando o projeto (app Flutter)

Pré-requisitos: Flutter 3.27 ou mais novo. Para iOS, um Mac com Xcode.

```bash
git clone <este repositório>
cd acuidade-visual
./scripts/setup_platforms.sh br.com.seunome   # gera ios/ e android/ (uma vez)
flutter test
flutter run --release                          # com o aparelho conectado
```

> O ML Kit **não roda no simulador do iOS** em Macs Apple Silicon. Teste num
> aparelho físico.

## Limitações conhecidas / próximos passos

- [ ] Precisão a 3 m: a DP ocupa só ~29 px numa câmera 1080p. Medir em
      aparelhos reais e comparar com trena.
- [ ] Medir a DP do paciente pelo diâmetro da íris (~11,7 mm) a 40 cm usando
      o MediaPipe Face Landmarker, para dispensar a DP digitada.
- [ ] ARKit (TrueDepth) no iPhone e no iPad com Face ID, para distâncias de
      até ~1,5 m.
- [ ] Controle remoto por um segundo celular.
- [ ] Figuras para crianças (LEA), tabela de perto e contraste.
- [ ] O "Zoom de Tela" do iOS altera a escala: conferir com a calibração do
      cartão.
- [ ] Regulatório: avaliar o enquadramento como SaMD na ANVISA
      (RDC 657/2022).
