from .base import *
import os
import dj_database_url

DEBUG = True

# Analytics settings

ALLOWED_HOSTS = ['166.88.4.117', 'localhost', '127.0.0.1']

CACHES['default']['BACKEND'] = 'django.core.cache.backends.dummy.DummyCache'
CACHES['eregs_longterm_cache']['BACKEND'] = 'django.core.cache.backends.dummy.DummyCache'
CACHES['api_cache']['TIMEOUT'] = 5  # roughly per request

# Database configuration from environment variable
# Use SQLite for local development if DATABASE_URL is not set
if 'DATABASE_URL' not in os.environ:
    DATABASES = {
        'default': {
            'ENGINE': 'django.db.backends.sqlite3',
            'NAME': os.path.join(BASE_DIR, 'db.sqlite3'),
        }
    }
else:
    DATABASES['default'] = dj_database_url.config(conn_max_age=600)

SEARCH_HANDLER = 'fec_eregs.views.dummy_search_view'

FEC_API_URL = os.environ.get('FEC_API_URL', 'http://localhost:5000')
FEC_CMS_URL = os.environ.get('FEC_CMS_URL', 'http://localhost:8000')
FEC_WEB_URL = os.environ.get('FEC_WEB_URL', 'http://localhost:3000')

try:
    from local_settings import *
except ImportError:
    pass
