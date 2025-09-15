FROM python:3.10-bullseye

# Set environment variables
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PYTHONPATH=/app/vendor/regulations-core/regcore:/app/vendor/regulations-core:/app/vendor/regulations-site:/app/vendor/regulations-parser:$PYTHONPATH

WORKDIR /app

# --- APT and Node.js Setup --- 
# 1. Create a clean sources.list (using a known good mirror)
RUN echo "deb http://deb.debian.org/debian bullseye main contrib non-free" > /etc/apt/sources.list && \
    echo "deb http://deb.debian.org/debian bullseye-updates main contrib non-free" >> /etc/apt/sources.list && \
    echo "deb http://deb.debian.org/debian-security bullseye-security main contrib non-free" >> /etc/apt/sources.list

# 2. Configure APT, install essential tools, Node.js, and global npm packages in a single step
RUN echo 'APT::Get::AllowUnauthenticated "true";' > /etc/apt/apt.conf.d/99allow-unauthenticated && \
    echo 'Acquire::AllowInsecureRepositories "true";' >> /etc/apt/apt.conf.d/99allow-unauthenticated && \
    apt-get update && \
    apt-get install -y --no-install-recommends wget ca-certificates curl gnupg git debian-archive-keyring dirmngr && \
    mkdir -p /etc/apt/keyrings && \
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg && \
    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_18.x nodistro main" | tee /etc/apt/sources.list.d/nodesource.list && \
    apt-get update && \
    apt-get install -y nodejs && \
    npm install -g npm@9.6.7 grunt-cli && npm cache clean --force && \
    apt-get clean && rm -rf /var/lib/apt/lists/* && \
    rm /etc/apt/apt.conf.d/99allow-unauthenticated

# --- Application Specific Setup --- 
# Clone dependent repositories for editable installs
RUN git clone https://github.com/fecgov/regulations-core.git /app/vendor/regulations-core
RUN pip install -e /app/vendor/regulations-core
RUN git clone https://github.com/fecgov/regulations-site.git /app/vendor/regulations-site
RUN pip install -e /app/vendor/regulations-site
RUN git clone https://github.com/fecgov/regulations-parser.git /app/vendor/regulations-parser
RUN pip install -e /app/vendor/regulations-parser

# Install Python dependencies
RUN pip install --upgrade pip setuptools
COPY requirements.txt .
COPY eregs_extensions eregs_extensions/
RUN pip install --no-cache-dir -r requirements.txt

# Install Node.js dependencies and build frontend
COPY package.json package-lock.json ./
RUN npm ci --include=dev

# Copy the rest of the application code
COPY . .

# Build frontend and compile static files
# The `compile_frontend` Django management command handles both `npm run build` and its internal `npm install`
# and copying of static assets.
# The explicit `npm run build` is removed here to avoid redundant or conflicting build steps.
RUN python manage.py compile_frontend

# Expose port
EXPOSE 8000

# Run migrations and start the Django server
CMD ["/bin/bash", "-c", "python manage.py migrate && python manage.py runserver 0.0.0.0:8000"]
