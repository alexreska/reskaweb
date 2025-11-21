# Security Policy

## Supported Versions

We release patches for security vulnerabilities in the following versions:

| Version | Supported          |
| ------- | ------------------ |
| 1.5.x   | :white_check_mark: |
| < 1.5   | :x:                |

## Reporting a Vulnerability

The JetLag Crew team takes security bugs seriously. We appreciate your efforts to responsibly disclose your findings.

### How to Report

**Please do not report security vulnerabilities through public GitHub issues.**

Instead, please report them via one of the following methods:

1. **GitHub Security Advisories** (Preferred)
   - Go to the [Security tab](https://github.com/jetlagcrew/mobile/security/advisories/new)
   - Click "Report a vulnerability"
   - Fill in the details

2. **Email**
   - Send details to: security@jetlagcrew.com
   - Include "[SECURITY]" in the subject line

### What to Include

Please include the following information:

- Type of vulnerability (e.g., SQL injection, XSS, authentication bypass)
- Full paths of source files related to the vulnerability
- Location of the affected source code (tag/branch/commit or direct URL)
- Step-by-step instructions to reproduce the issue
- Proof-of-concept or exploit code (if possible)
- Impact of the issue, including how an attacker might exploit it

### Response Timeline

- **Initial Response**: Within 48 hours
- **Status Update**: Within 5 business days
- **Fix Timeline**: Depends on severity
  - Critical: Within 7 days
  - High: Within 14 days
  - Medium: Within 30 days
  - Low: Within 60 days

### Disclosure Policy

- We will coordinate with you on the disclosure timeline
- We prefer to fix the vulnerability before public disclosure
- We will credit you in the security advisory (unless you prefer to remain anonymous)

## Security Measures

Our application implements:

- ✅ Automated dependency scanning (Dependabot)
- ✅ OSSF Scorecard security assessment
- ✅ CodeQL static analysis
- ✅ Secrets scanning
- ✅ Code review requirements
- ✅ Secure CI/CD pipeline with signing
- ✅ Regular security updates

## Security Updates

Security updates are released as patch versions (e.g., 1.5.x). Users should always use the latest version.

Subscribe to our [security advisories](https://github.com/jetlagcrew/mobile/security/advisories) to stay informed.

## Bug Bounty Program

We currently do not have a bug bounty program, but we acknowledge and credit security researchers who responsibly disclose vulnerabilities.

## Contact

For general security questions: security@jetlagcrew.com

---

Thank you for helping keep JetLag Crew and our users safe! 🛡️
