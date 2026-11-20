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

## Rodando o projeto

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
