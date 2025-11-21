# Wordpress customisations plug-in

## API docs:

### Recover password:

#### Requet change password
```bash
curl --location --request POST 'https://staging2.jetlagcrew.com/wp-json/custom/v1/account/forgot-password/?email={}'
```

#### Change password
```bash
curl --location 'https://staging2.jetlagcrew.com/wp-json/custom/v1/account/change-password' \
--header 'Content-Type: application/json' \
--data '{
    "login": "{}",
    "key": "{}",
    "password": "{}"
}'
```

#### Validate account reset password key
```bash
curl --location 'https://staging2.jetlagcrew.com/wp-json/custom/v1/account/validate-key/?login={}&key={}'
```