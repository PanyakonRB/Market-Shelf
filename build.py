"""Rebuild the GitHub Pages copy from the claude.ai page source.
Usage: python3 build.py <source index.html>"""
import sys
src = open(sys.argv[1]).read()
head = '''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="color-scheme" content="light dark">
<title>Research &amp; Market Information · Shelf Survey 2026</title>
<meta name="description" content="Personal-care shelf survey 2026: catalog of about 300 products, competitor trends, project board and event survey results.">
<meta property="og:type" content="website">
<meta property="og:site_name" content="Research &amp; Market Information">
<meta property="og:title" content="Research &amp; Market Information · Shelf Survey 2026">
<meta property="og:description" content="Personal-care shelf survey 2026: catalog of about 300 products, competitor trends, project board and event survey results.">
<meta property="og:url" content="https://panyakonrb.github.io/Market-Shelf/">
<meta property="og:image" content="https://panyakonrb.github.io/Market-Shelf/og-image.png">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta property="og:image:alt" content="Research &amp; Market Information home: Explore products and competitor trends, search bar, and the Snake Brand Choose Your Cool film">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:image" content="https://panyakonrb.github.io/Market-Shelf/og-image.png">
<link rel="icon" type="image/png" href="img/logo-snake.png">
<link rel="apple-touch-icon" href="img/logo-snake.png">
<style>:root{padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px)}body{margin:0;font:14px system-ui,sans-serif}img{max-width:100%}[hidden]{display:none!important}</style>
<script src="config.js"></script>
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.49.4/dist/umd/supabase.min.js"></script>
</head>
<body>
'''
open('index.html', 'w').write(head + src + '\n</body>\n</html>\n')
print('built index.html')
