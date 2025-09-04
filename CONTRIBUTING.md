# Contributing to IntelliJ IDEA Crostini Setup

Thank you for considering contributing to the IntelliJ IDEA Crostini Setup project! We welcome contributions from everyone, regardless of experience level.

## How to Contribute

### Reporting Issues

If you encounter any issues with the setup instructions or scripts, please:

1. Check the [existing issues](https://github.com/yourusername/intellij-crostini-setup/issues) to see if the issue has already been reported
2. If not, create a new issue with:
   - A clear title and description
   - Steps to reproduce the issue
   - Expected vs. actual behavior
   - Any error messages or screenshots
   - Your system information (ChromeOS version, Linux version, etc.)

### Suggesting Enhancements

We welcome suggestions for improvements to the setup process or documentation. Please:

1. Check if a similar enhancement has already been suggested
2. Create a new issue describing:
   - The enhancement you'd like to see
   - Why it would be valuable
   - Any potential implementation ideas (optional)

### Submitting Pull Requests

1. Fork the repository
2. Create a new branch for your changes
3. Make your changes, following the coding style and conventions
4. Add or update tests if applicable
5. Update the documentation as needed
6. Submit a pull request with a clear description of your changes

## Development Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/intellij-crostini-setup.git
   cd intellij-crostini-setup
   ```

2. Make your changes

3. Test your changes on a clean ChromeOS Crostini environment

4. Ensure all scripts pass shellcheck:
   ```bash
   shellcheck *.sh
   ```

## Code Style

- Use shell scripting best practices
- Follow the [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
- Use 2-space indentation
- Quote all variables
- Use `[[` for tests in bash scripts
- Include comments explaining complex logic

## License

By contributing to this project, you agree that your contributions will be licensed under the [MIT License](LICENSE).

## Code of Conduct

Please note that this project is released with a [Contributor Code of Conduct](CODE_OF_CONDUCT.md). By participating in this project you agree to abide by its terms.

## Getting Help

If you have questions about contributing, please open an issue or reach out to the maintainers.
