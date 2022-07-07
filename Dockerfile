FROM python:3.8.5

RUN apt-get update -y && \
  apt-get install --no-install-recommends -y -q \
  git libpq-dev python2.7-dev && \
  apt-get clean && \
  rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

RUN pip install -U pip
RUN pip install dbt-core
RUN pip install dbt-redshift

ENV DBT_DIR /dbt

WORKDIR $DBT_DIR

COPY src /dbt

CMD ["dbt", "test", "--profiles-dir", "profile"]
