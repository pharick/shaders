#!/bin/sh

mkdir -p build
odin build src --out:build/shaders -vet -strict-style -warnings-as-errors -debug -sanitize:address
