# Use the official GCC 14.2.0 image as the base
FROM gcc:15.2.0

# Ensure package lists are updated and upgrade any outdated packages
RUN apt-get update && apt-get upgrade -y

# Add the LLVM repository for Clang 19
# Install required tools and add LLVM repo for Clang 21
RUN apt-get update && \
    apt-get install -y wget lsb-release gnupg ca-certificates && \
    wget -O /usr/share/keyrings/llvm.asc https://apt.llvm.org/llvm-snapshot.gpg.key && \
    echo "deb [signed-by=/usr/share/keyrings/llvm.asc] http://apt.llvm.org/$(lsb_release -cs)/ llvm-toolchain-$(lsb_release -cs)-21 main" > /etc/apt/sources.list.d/llvm.list && \
    apt-get update

# Install Clang tools, including clang-scan-deps-19 and other common dependencies
RUN apt-get update && \
    apt-get install -y \
    clang-tools-21 \
    clangd-21 \
    clang-format-21 \
    clang-tidy-21 \
    lldb-21 \
    wget \
    git \
    curl \
    gdb \
    unzip \
    zip \
    tar \
    ninja-build \
    libssl-dev \
    pkg-config \
    build-essential \
    libgmp-dev \
    libmpfr-dev \
    libmpc-dev \
    libisl-dev \
    zlib1g-dev

RUN apt-get update && \
    apt-get install -y \ 
    libx11-dev \
    libxi-dev \
    libxrandr-dev \
    libxcursor-dev \
    libxi-dev \
    libudev-dev \
    libgl1-mesa-dev


RUN apt-get update && \ 
    apt-get install -y python3-venv

ENV TERM=xterm-256color


# Set Clang 19 as the default compiler and tools
RUN update-alternatives --install /usr/bin/clang clang /usr/bin/clang-21 100 && \
    update-alternatives --install /usr/bin/clang++ clang++ /usr/bin/clang++-21 100 && \
    update-alternatives --install /usr/bin/cc cc /usr/bin/clang 100 && \
    update-alternatives --install /usr/bin/c++ c++ /usr/bin/clang++ 100

# Install latest CMake (3.31.6)
RUN wget https://github.com/Kitware/CMake/releases/download/v4.0.0/cmake-4.0.0-linux-aarch64.sh -O /tmp/cmake.sh && \
    chmod +x /tmp/cmake.sh && \
    /tmp/cmake.sh --skip-license --prefix=/usr/local && \
    rm /tmp/cmake.sh

# Install Ninja v1.12.1
RUN wget https://github.com/ninja-build/ninja/releases/download/v1.13.1/ninja-linux-aarch64.zip -O /tmp/ninja-linux.zip && \
    unzip /tmp/ninja-linux.zip -d /usr/local/bin/ && \
    rm /tmp/ninja-linux.zip

# Install vcpkg
RUN git clone https://github.com/microsoft/vcpkg.git /opt/vcpkg && \
    /opt/vcpkg/bootstrap-vcpkg.sh

# Set up the VCPKG_ROOT environment variable
ENV VCPKG_ROOT=/opt/vcpkg

RUN useradd -m linuxbrew
USER linuxbrew
WORKDIR /home/linuxbrew
RUN /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
ENV PATH="/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/.linuxbrew/sbin:${PATH}"
RUN brew install neovim
USER root

# Install Starship prompt
RUN curl -sS https://starship.rs/install.sh | sh -s -- -y

# Install fonts-powerline (for prompt themes; works with most terminals)
RUN apt-get update && apt-get install -y fonts-powerline

# Add Starship init and aliases to .bashrc for root
RUN echo 'eval "$(starship init bash)"' >> /root/.bashrc && \
    echo "alias ls='ls --color=auto'" >> /root/.bashrc && \
    echo "alias grep='grep --color=auto'" >> /root/.bashrc && \
    echo "alias ll='ls -lah'" >> /root/.bashrc && \
    echo "export TERM=xterm-256color" >> /root/.bashrc && \
    echo "alias ninja='ninja -C build'" >> /root/.bashrc

# Optionally, copy to /etc/skel/.bashrc for future users
RUN echo 'eval "$(starship init bash)"' >> /etc/skel/.bashrc && \
    echo "alias ls='ls --color=auto'" >> /etc/skel/.bashrc && \
    echo "alias grep='grep --color=auto'" >> /etc/skel/.bashrc && \
    echo "alias ll='ls -lah'" >> /etc/skel/.bashrc && \
    echo "export TERM=xterm-256color" >> /etc/skel/.bashrc && \
    echo "alias ninja='ninja -C build'" >> /etc/skel/.bashrc

RUN mkdir -p /root/.config && \
    mkdir -p /root/.config/nvim
COPY nvim /root/.config/nvim

RUN nvim --headless "+Lazy! sync" +qa


# Clean up unnecessary files
RUN apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Set entry point
CMD ["/bin/bash"]

