FROM gcc:latest

RUN useradd -m -u 1000 appuser

WORKDIR /opt

RUN apt update && \
    apt install wget git build-essential texinfo gnuplot doxygen -y && \
    rm -rf /var/lib/apt/lists/*

RUN wget https://gmplib.org/download/gmp/gmp-6.3.0.tar.xz && \
    tar -xJf gmp-6.3.0.tar.xz && \
    rm gmp-6.3.0.tar.xz

RUN git clone --depth 1 https://gitlab.inria.fr/mpfr/mpfr.git

RUN git clone --depth 1 https://github.com/flintlib/flint.git

WORKDIR /opt/gmp-6.3.0

RUN ./configure CFLAGS="-std=gnu17" && \
    make -j$(nproc) && \
    make install && \
    rm -rf /opt/gmp-6.3.0

WORKDIR /opt/mpfr

RUN ./autogen.sh && \
    ./configure CFLAGS="-std=gnu17" && \
    make -j$(nproc) && \
    make install && \
    rm -rf /opt/mpfr

WORKDIR /opt/flint

RUN ./bootstrap.sh && \
    ./configure CFLAGS="-std=gnu17" && \
    make -j$(nproc) && \
    make install && \
    rm -rf /opt/flint

RUN ldconfig

WORKDIR /home/appuser

USER appuser

COPY --chown=appuser:appuser . .
