# GIRAF Foodplanner

GIRAF Foodplanner is a Flutter-based application designed to streamline meal planning and meal time preparation for both teachers and parent. The app integrates seamlessly into the GIRAF Core ecosystem via the ASP.NET backend which hosts both Foodplanner and GIRAF Core related data.

## Features

- **User Roles**: Unique role based authentication and access system, such that teachers and parents have their own pages all within the same system.
- **Meal Planning**: Create, edit, and manage daily meal plans.
- **Automatic PDF Creation**: Easily create PDF's of pictograms for meal time. 
- **Backend Integration**: Powered by an ASP.NET backend connected and working in tandem with the GIRAF Core ecosystem

## Technologies Used

- **Frontend**: Flutter
- **Backend**: ASP.NET Version 10
- **Database**: PostgreSQL
- **Build Tools**: Xcode (for iOS development)

## Project Structure

```plaintext
lib/
├── api/          	 # Auto generated Endpoints
├── auth/          	 # Authentication components
├── components/          # Reusable UI components
├── config/              # Default design variables including colors and Text formats.
├── models/              # Data models and domain entities
├── pages/               # Application screens (pages)
├── routes/              # Route handling by GoRouter
└── services/            # API and database interaction
```

## Getting Started

### Prerequisites

Ensure you have the following installed:
- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Xcode](https://developer.apple.com/xcode/) (for iOS development)
- [ASP.NET Core SDK](https://dotnet.microsoft.com/en-us/download)
- [PostgreSQL](https://www.postgresql.org/download/)


### Setting Up the Backend
To generate API endpoints, the backend needs to have been started, to provide the OpenAPI spec.
Follow the setup information in the ASP.NET backend repository: [foodplanner-api](https://github.com/aau-giraf/foodplanner-api).

### Setup the project

1.	Clone the repository:
```bash
git clone https://github.com/aau-giraf/foodplanner.git
```
2. Navigate to the project directory:
```bash
cd foodplanner/foodplanner
```
3. Install dependencies
```bash
dart pub get
```
4. Generate API endpoints
(This step requires a locally running foodplanner-api to serve the OpenAPI spec)
```bash
dart run build_runner build --delete-conflicting-outputs
```

### Running the App for the First Time
1.  Connect your iOS device, start an iOS simulator, or run it in Chrome.
2.  Configure the API base URL in the ```lib/services/api_service.dart``` file to point to your running backend.
3.  Configure the image API hardcoded URL in the ```lib/components/image.dart``` file to point to your Minio instance (as described in foodplanner-api).
4.  Run the app using Flutter:
```bash
flutter run
```
To run the app in Chrome
```bash
flutter run -d chrome --web-port=8081
```

#### Troubleshooting
- <b>Missing Dependencies:</b> Ensure you’ve run ```flutter pub get```.
- <b>Backend Not Connecting:</b> Verify the API URL and ensure the backend service is running.
- <b>iOS Build Issues:</b> Open the project in Xcode and ensure signing and team credentials are correctly configured.

### Running tests
Tests are found under the test folder. You can run them in vscode by right clicking a folder with tests in it and clicking 'Run Tests' in vscode.
Or use your terminal.

To run **all** tests, run this command
`flutter test test`
To run **page_tests**
`flutter test test/page_tests`
To run **service_tests** run
`flutter test test/service_tests`

# Style Guide
Please make sure all additions follow the style guide:
- Files: camalCase (Example: ```landingPage.dart```)
- Classes: PascalCase (Example: ```TeacherLandingPage```)
- Methods: camalCase (Example: ```createState()```)
- Variables: camalCase (Example: ```selectedStudents```)

# Contributing
Contributions are welcome! Follow these steps:
1. Make sure you are on `staging` and it is up to date.
```bash
git switch staging
git pull
```

2. Create a branch for your feature or bugfix:
```bash
git switch -c feat/group-name/feature-name
git switch -c bugfix/group-name/bug-name
```

3. Commit your changes:
```bash
git commit
# Write commit message in opened editor, save and exit editor
```

4. Push local branch to remote:
```bash
git push origin feature-name
```
5. Open a pull request to the staging branch, test it, and then create a new pull request for main.
