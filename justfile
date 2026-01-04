export TYPST_FEATURES := 'html'

# List available recipes
@default:
    just --list

# Format files
fmt:
    typstyle --inplace --line-width 120 src/ tests/
    deno fmt README.md --prose-wrap preserve  

# Run tests
test: (test-one "example") (test-one "uncertain") (test-one "extra")

[private]
test-one NAME:
    typst compile tests/{{ NAME }}.typ --format html --root .
    git diff --no-index tests/{{ NAME }}{,.ref}.html
    rm tests/{{ NAME }}.html
