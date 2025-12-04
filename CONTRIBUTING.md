# Contributing to AWS EC2 Terraform Module

Thank you for your interest in contributing! This document provides guidelines and information about contributing to this project.

## Code of Conduct

Please be respectful and considerate in all interactions.

## How to Contribute

### Reporting Bugs

1. Check existing issues to avoid duplicates
2. Use the bug report template
3. Include Terraform and provider versions
4. Provide minimal reproduction steps

### Suggesting Features

1. Check existing issues and roadmap
2. Use the feature request template
3. Explain the use case clearly

### Submitting Changes

1. Fork the repository
2. Create a feature branch from `main`
3. Make your changes
4. Ensure all CI checks pass
5. Submit a pull request

## Development Guidelines

### Commit Messages

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
type(scope): description

[optional body]
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation only
- `refactor`: Code change that neither fixes a bug nor adds a feature
- `test`: Adding or updating tests
- `ci`: CI/CD changes
- `deps`: Dependency updates

Examples:
```
feat(ec2): add spot instance support
fix(key-pair): correct key generation
docs(readme): update usage examples
```

### Testing

Before submitting:

```bash
# Format
terraform fmt -recursive

# Validate
terraform init -backend=false
terraform validate

# Lint
tflint --init
tflint

# Security
tfsec .
```

## License

By contributing, you agree that your contributions will be licensed under the MIT License.
