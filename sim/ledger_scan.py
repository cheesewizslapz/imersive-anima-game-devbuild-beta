"""Lists every hand-set number in sim code. Usage: python3 ledger_scan.py files... > ledger.csv
Skips 0, 1, -1, 2 (counting/identity). Tag column starts UNTAGGED; fill with SOURCED/ESTIMATE/ASSUMPTION + source."""
import ast, sys, csv
out = csv.writer(sys.stdout)
out.writerow(["file","line","value","code_context","tag","source_or_note"])
for fn in sys.argv[1:]:
    src = open(fn).read(); lines = src.splitlines()
    for n in ast.walk(ast.parse(src)):
        if isinstance(n, ast.Constant) and isinstance(n.value,(int,float)) and not isinstance(n.value,bool):
            if n.value in (0,1,-1,2): continue
            out.writerow([fn,n.lineno,n.value,lines[n.lineno-1].strip()[:110],"UNTAGGED",""])
