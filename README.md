# ZigPay DBT

Esse projeto utiliza o [DBT](https://github.com/dbt-labs/dbt) que é uma ferramenta para auxiliar na construção de dados para análise.

# Comandos

Para desenvolver localmente, só é necessário um docker instalado e um banco de dados para auxiliar no desenvolvimento.

## Criando a imagem

```
docker build . --tag=dbt
```

Ou

```
npm run docker:build
```

## Utilizando a imagem "dbt"

Para somente executar o comando default que foi criado com a imagem, basta:

```
docker run --rm dbt
```

Ou

```
npm run docker:run
```

Se for necessário para ter uma fluidez melhor no desenvolvimento pode utilizar o comando abaixo:

```
docker container run -it --rm -v $(pwd)/src:/dbt dbt bash
```

Ou

```
npm run docker:run:bash
```

Com ele é possível fazer alterações e refletir diretamente no container que estará em execução e executar qualquer comando `dbt [options]` pelo bash do container.
