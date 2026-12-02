"""Rebuild the GitHub Pages copy from the claude.ai page source.
Usage: python3 build.py <source index.html>"""
import sys
src = open(sys.argv[1]).read()
head = '''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="description" content="Thai personal care shelf survey database: catalog, market overview, project board and event survey results.">
<style>:root{padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)}body{margin:0;font:14px system-ui,sans-serif}img{max-width:100%}[hidden]{display:none!important}</style>
<script src="config.js"></script>
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.49.4/dist/umd/supabase.min.js"></script>
</head>
<body>
'''
open('index.html', 'w').write(head + src + '\n</body>\n</html>\n')
print('built index.html')
