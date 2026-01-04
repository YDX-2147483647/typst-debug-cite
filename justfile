export TYPST_FEATURES := 'html'

# List available recipes
@default:
    just --list

# Format files
fmt:
    typstyle --inplace --line-width 120 src/
    deno fmt README.md --prose-wrap preserve  
