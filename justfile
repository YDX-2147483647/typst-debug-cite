export TYPST_FEATURES := 'html'

# List available recipes
@default:
    just --list

# Format files
fmt:
    typstyle --inplace --line-width 120 src/ tests/
    deno fmt README.md --prose-wrap preserve  

# Run tests
test:
    typst compile tests/example.typ --format html --root .
    git diff --no-index tests/example{,.ref}.html
