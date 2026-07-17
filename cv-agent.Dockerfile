FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PATH=/opt/venv/bin:$PATH

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        biber \
        git \
        latexmk \
        texlive-fonts-extra \
        texlive-fonts-recommended \
        texlive-lang-french \
        texlive-latex-base \
        texlive-latex-extra \
        texlive-pictures \
    && rm -rf /var/lib/apt/lists/*

RUN python -m venv /opt/venv \
    && pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir \
        "google-genai>=1.0" \
        "openai>=2.0" \
        "pydantic>=2.8" \
        "pytest>=8.0" \
        "python-dotenv>=1.0" \
        "streamlit>=1.35" \
        "PyYAML>=6.0"

WORKDIR /app
EXPOSE 8501

CMD ["streamlit", "run", "scripts/run_cv_agent.py", "--server.address=0.0.0.0", "--server.port=8501", "--browser.gatherUsageStats=false"]
