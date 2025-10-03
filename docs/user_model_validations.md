# User Model Validations

This document describes the model-level validations added to the User model as part of the Rails 8 authentication implementation.

## Overview

Model-level validations have been added to provide immediate user feedback and defense in depth beyond the existing database-level constraints.

## Implemented Validations

### Email Address Validations

1. **Presence**: Email address is required
2. **Uniqueness**: Email addresses must be unique (case-insensitive)
3. **Format**: Email must match a valid email pattern using `URI::MailTo::EMAIL_REGEXP`

### Password Validations

1. **Length constraints**:
   - Minimum: 8 characters
   - Maximum: 72 characters (BCrypt limitation)
2. **Conditional validation**: Only validates on create or when password is changed

## Implementation Details

### User Model (`app/models/user.rb`)

```ruby
validates :email_address, presence: true,
                         uniqueness: { case_sensitive: false },
                         format: { 
                           with: URI::MailTo::EMAIL_REGEXP,
                           message: "must be a valid email address"
                         }

validates :password, length: { 
  minimum: 8, 
  maximum: 72,
  too_short: "must be at least %{count} characters",
  too_long: "must be at most %{count} characters"
}, if: :password_digest_changed?
```

### Error Display

1. **Shared Error Partial** (`app/views/shared/_error_messages.html.erb`): 
   - Displays all validation errors in a styled alert box
   - Reusable across different forms

2. **Field-specific Error Helpers** (`app/helpers/application_helper.rb`):
   - `field_class`: Adds error styling to form fields with errors
   - `field_error_message`: Displays individual field error messages

3. **Updated Registration Form** (`app/views/registrations/new.html.erb`):
   - Added labels to form fields
   - Integrated error display using the shared partial and helpers
   - Added helpful placeholder text

### Localization

Custom error messages are defined in `config/locales/en.yml` for better user experience.

## Testing

Comprehensive RSpec tests have been added:
- `spec/models/user_spec.rb`: Unit tests for all validations
- `spec/requests/registrations_with_validations_spec.rb`: Integration tests for registration flow

## Benefits

1. **Better UX**: Users receive immediate, clear feedback about validation errors
2. **Defense in Depth**: Validations at both model and database levels
3. **Consistency**: Reusable error display components
4. **Maintainability**: Centralized validation logic and error messages