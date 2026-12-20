# Contributing to Sifonet

Thank you for your interest in contributing to Sifonet!

Sifonet is an open-source e-commerce application built with Flutter, PHP, and MySQL. Contributions that improve its functionality, usability, reliability, documentation, and code quality are welcome.

## 1. Before You Start

Before contributing:

- Read the project's [README](README.md).
- Review the development and setup instructions in `docs/`.
- Check existing issues and pull requests to avoid duplicate work.
- For major changes, open an issue first to discuss the proposed solution.

## 2. Development Environment

The project uses the following technologies:

- Flutter and Dart for the mobile application.
- PHP for the backend API.
- MySQL for database management.
- Git and GitHub for version control.

Follow the setup instructions in the project documentation before making changes.

## 3. How to Contribute

### Step 1: Fork the Repository

Fork the repository to your GitHub account:

https://github.com/abidisaif/Sifonet

### Step 2: Clone Your Fork

```bash
git clone https://github.com/YOUR_USERNAME/Sifonet.git
cd Sifonet
```

### Step 3: Create a Branch

Create a separate branch for your contribution:

```bash
git checkout -b feature/your-feature-name
```

Use descriptive branch names, such as:

- `feature/user-profile`
- `fix/cart-calculation`
- `docs/update-installation-guide`

### Step 4: Make Your Changes

- Keep changes focused and consistent with the existing project structure.
- Follow the existing coding conventions.
- Avoid unrelated modifications.
- Update documentation when necessary.
- Do not commit passwords, API keys, private configuration files, or personal data.

### Step 5: Test Your Changes

Before submitting your contribution:

- Run `flutter analyze` for Flutter code.
- Run relevant tests when available.
- Test affected functionality.
- Check that your changes do not introduce obvious regressions.

For backend changes, verify the affected PHP endpoints and database operations in your local development environment.

### Step 6: Commit Your Changes

Use clear and descriptive commit messages.

```bash
git add .
git commit -m "Add descriptive change message"
```

### Step 7: Push Your Branch

```bash
git push origin feature/your-feature-name
```

### Step 8: Open a Pull Request

Open a pull request against the `main` branch of the original repository.

Your pull request should include:

- A clear description of the changes.
- The reason for the contribution.
- Related issue numbers, if applicable.
- Screenshots or recordings for UI changes, when useful.
- Testing performed.

## 4. Reporting Bugs

When reporting a bug, please include:

- A clear and descriptive title.
- Steps to reproduce the problem.
- Expected behavior.
- Actual behavior.
- Relevant screenshots or error messages.
- Environment details, such as Flutter version and operating system.

Please do not include passwords, private keys, tokens, or personal information in bug reports.

## 5. Suggesting New Features

Feature suggestions are welcome.

Please explain:

- The problem the feature aims to solve.
- The proposed solution.
- Its expected benefits for users.
- Any relevant examples or references.

For substantial changes, discuss the idea through an issue before starting implementation.

## 6. Code and Documentation Guidelines

- Write readable and maintainable code.
- Use meaningful names for variables, functions, and classes.
- Keep the existing project architecture in mind.
- Avoid unnecessary dependencies.
- Keep documentation accurate and up to date.
- Preserve existing functionality unless a change is intentional and documented.

## 7. Security

Do not publish security vulnerabilities in public issues.

For sensitive security concerns, contact the repository maintainer privately through GitHub.

Never commit credentials, production database dumps, private Firebase configuration, or other sensitive information.

## 8. License

By contributing to this project, you agree that your contributions will be licensed under the [MIT License](LICENSE), which applies to the project.

## 9. Questions

If you have questions or need clarification, open a GitHub issue.

Thank you for helping improve Sifonet!
