# Localização Global de Robô com Filtro de Partículas

Implementação em MATLAB de componentes de um filtro de partículas para localizar globalmente um robô usando movimento simulado e leituras de um sensor laser.

## Experimento

O robô percorre uma trajetória retangular no mapa `icex_4.pgm`. O filtro inicia com partículas distribuídas pelo espaço navegável e compara três estimadores de pose: partícula de maior peso, média e mediana das partículas mais prováveis. O script também permite selecionar reamostragem de baixa variância ou sistemática.

## Como executar

Abra esta pasta no MATLAB e execute:

```matlab
particle_filter_atividade4
```

No início do script, ajuste `resampler`, `Np`, `seed`, `make_video` e `show_plots`. O mapa usado pelo experimento, `icex_4.pgm`, está incluído. São necessários MATLAB e funções de visualização disponíveis na instalação utilizada.

## Arquivos principais

- `particle_filter_atividade4.m`: experimento principal.
- `motionModel.m`, `measurementModel.m` e `measurement_pdf.m`: modelos de movimento e medição.
- `low_variance_sampler.m` e `systematic_resampling.m`: reamostradores.
- `pose_estimates.m`: estimadores de pose.
- `binarize_map.m`, `show_map.m`, `generateParticles.m` e `rejection_sampling.m`: funções auxiliares.
- Mapas `.pgm`, figuras `.png`, `res_low_variance_Np800.mat` e o relatório `.docx`.

## Resultado resumido

Na execução descrita no relatório (`Np = 800`, semente 1), o filtro converge ao final da trajetória. Os erros finais reportados são pequenos; os RMSEs totais são maiores por causa do período inicial de localização global, antes da convergência.

Não foi definida uma licença de redistribuição para este repositório.
