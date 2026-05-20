FROM docker.io/mambaorg/micromamba:2.3.2

USER root
SHELL ["/bin/bash", "-lc"]

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/*

RUN micromamba install -n base -y -c conda-forge -c bioconda \
    python=3.11 \
    pandas \
    numpy \
    plotly=5.24.1 \
    python-kaleido=0.2.1 \
    r-base=4.2 \
    r-optparse \
    r-complexupset \
    gffread \
    && micromamba clean --all --yes

WORKDIR /opt/isoseql
RUN git clone --depth 1 --branch v1.0.0 https://github.com/christine-liu/isoSeQL.git .

RUN printf '%s\n' '#!/bin/sh' 'exec python /opt/isoseql/isoSeQL_run.py "$@"' > /usr/local/bin/isoseql-run \
    && printf '%s\n' '#!/bin/sh' 'exec python /opt/isoseql/isoSeQL_query.py "$@"' > /usr/local/bin/isoseql-query \
    && printf '%s\n' '#!/bin/sh' 'exec python /opt/isoseql/isoSeQL_SCquery.py "$@"' > /usr/local/bin/isoseql-scquery \
    && chmod +x /usr/local/bin/isoseql-run /usr/local/bin/isoseql-query /usr/local/bin/isoseql-scquery

ENV PATH=/opt/conda/bin:$PATH

ENTRYPOINT ["isoseql-query"]
CMD ["--help"]
