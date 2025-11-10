# Contributing to TripTailor

Thank you for your interest in contributing to TripTailor! This document provides guidelines for contributing to the project.

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers and encourage diverse perspectives
- Focus on constructive feedback
- Respect differing viewpoints and experiences

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in Issues
2. If not, create a new issue with:
   - Clear, descriptive title
   - Steps to reproduce
   - Expected vs actual behavior
   - Screenshots if applicable
   - Device and iOS version

### Suggesting Enhancements

1. Check existing issues for similar suggestions
2. Create a new issue with:
   - Clear description of the enhancement
   - Why it would be useful
   - Possible implementation approach

### Pull Requests

1. **Fork the repository**
   ```bash
   git clone https://github.com/omursnckdev/TripTailor.git
   cd TripTailor
   ```

2. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

3. **Make your changes**
   - Follow the existing code style
   - Write clear commit messages
   - Add tests if applicable
   - Update documentation

4. **Test your changes**
   - Ensure the app builds successfully
   - Test on multiple device sizes
   - Check for memory leaks
   - Run existing tests

5. **Commit your changes**
   ```bash
   git add .
   git commit -m "feat: add amazing feature"
   ```

   Commit message format:
   - `feat:` New feature
   - `fix:` Bug fix
   - `docs:` Documentation changes
   - `style:` Code style changes (formatting)
   - `refactor:` Code refactoring
   - `test:` Adding tests
   - `chore:` Maintenance tasks

6. **Push to your fork**
   ```bash
   git push origin feature/your-feature-name
   ```

7. **Create a Pull Request**
   - Provide a clear description
   - Reference related issues
   - Include screenshots for UI changes
   - Wait for review

## Development Setup

1. Install Xcode 15.0+
2. Clone the repository
3. Set up Firebase (see README.md)
4. Configure API keys
5. Open project in Xcode
6. Build and run

## Code Style

### Swift Style Guide

Follow [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)

#### Naming
- Use descriptive names
- Use camelCase for variables and functions
- Use PascalCase for types and protocols
- Prefix boolean variables with `is`, `has`, `should`

```swift
// Good
var isUserLoggedIn = false
func fetchUserData() { }

// Bad
var loggedIn = false
func getUserData() { }
```

#### Formatting
- Indent with 4 spaces
- Maximum line length: 120 characters
- Add spaces around operators
- Use trailing commas in multi-line arrays/dictionaries

```swift
// Good
let cities = [
    "Paris",
    "London",
    "Tokyo",
]

// Bad
let cities = ["Paris","London","Tokyo"]
```

#### Architecture
- Follow MVVM pattern
- Keep ViewModels testable
- Use dependency injection
- Separate concerns

```swift
// ViewModel
class TripViewModel: ObservableObject {
    @Published var trips: [Trip] = []
    private let service: FirebaseService

    init(service: FirebaseService = .shared) {
        self.service = service
    }
}
```

### SwiftUI Best Practices

- Break down complex views into smaller components
- Use @State for view-local state
- Use @StateObject for view-owned ViewModels
- Use @ObservedObject for passed-in ViewModels
- Use @EnvironmentObject for app-wide state

```swift
// Good
struct TripCard: View {
    let trip: Trip

    var body: some View {
        VStack {
            TripHeader(trip: trip)
            TripDetails(trip: trip)
        }
    }
}

// Bad - too much in one view
struct TripCard: View {
    let trip: Trip

    var body: some View {
        VStack {
            // 200 lines of code
        }
    }
}
```

## Testing

### Unit Tests
- Test ViewModels and business logic
- Mock external dependencies
- Aim for high code coverage

```swift
class TripViewModelTests: XCTestCase {
    func testTripCreation() {
        let mockService = MockFirebaseService()
        let viewModel = TripViewModel(service: mockService)

        // Test logic
    }
}
```

### UI Tests
- Test critical user flows
- Test on different device sizes
- Test accessibility

## Documentation

- Add comments for complex logic
- Update README for new features
- Document public APIs
- Add code examples

## Review Process

1. Automated checks run on PR
2. Code review by maintainers
3. Address feedback
4. Approval and merge

## Questions?

- Open an issue for questions
- Tag with "question" label
- Maintainers will respond ASAP

## Recognition

Contributors will be added to:
- README.md contributors section
- Release notes
- About screen in the app

Thank you for contributing to TripTailor! 🎉
