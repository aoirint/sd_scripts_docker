# Markdown List Boundaries

## Source

[CommonMark 0.31.2, Lists](https://spec.commonmark.org/0.31.2/#lists) distinguishes
a list boundary from spacing inside a list. [Example 306](https://spec.commonmark.org/0.31.2/#example-306)
shows that even multiple blank lines between items with the same marker yield
one loose list. [Example 308](https://spec.commonmark.org/0.31.2/#example-308)
shows the lists becoming separate when a block intervenes. In prose, use a
meaningful heading or paragraph for that boundary.

## Recheck

Render each input separately. The first should yield one unordered list,
not two. The second should yield two unordered lists with a heading between
them. Check the block structure or HTML, not just the visual spacing.

```markdown
- Lint the files

- Publish the package
```

```markdown
- Lint the files

## Release

- Publish the package
```

Ordinary prose paragraphs still use a blank line between them. For a renderer
with Markdown extensions, verify its actual output separately.
