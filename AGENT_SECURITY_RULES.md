# AI Security Instructions (OpenSSF Compliant)

## 1. General Principles
- **You are the Developer:** Always critically evaluate code. Do not use hallucinated packages.
- **Input Validation:** Validate all user inputs. Use strong typing in Dart.
- **Secrets:** NEVER hardcode API keys or tokens. Use `flutter_dotenv` or environment variables.
- **Logging:** Do not log sensitive PII or secrets. Avoid `print()`, use a logger package.

## 2. Flutter/Dart Specifics
- **Storage:** Use `flutter_secure_storage` for sensitive data. NEVER use `SharedPreferences` for tokens.
- **Networking:** When using Dio/Http, validate SSL certificates.
- **Dependencies:** In `pubspec.yaml`, use pinned versions (e.g., `1.2.3`) not dynamic ranges (`^1.2.3`) for critical packages.

## 3. Workflow
- When I ask for a code review, reference these rules.
- Before applying changes, propose a plan.
