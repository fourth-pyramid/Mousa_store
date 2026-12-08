Act as a Principal Flutter Architect and Performance Engineer. **Do not modify any files yet and do not ask me for context.** Autonomously scan and inspect this entire Flutter workspace using your search and file-reading tools to trace the complete app startup lifecycle—from `main()` execution to the first interactive frame—and propose a tailored, clean architecture solution based strictly on my actual codebase.

### Phase 1: Autonomous Codebase Discovery
Search the repository on your own to identify and read:
1. `pubspec.yaml` to detect the exact state management, routing, DI, local storage, and native splash packages used in this project.
2. `lib/main.dart` and any environment/flavor entry points.
3. Dependency Injection registration files, Routing/Navigation guards, and Auth/Session initialization logic.
4. Native splash configurations (`android/app/src/main/...`, `ios/Runner/...`) and the first screen rendered after launch.

### Phase 2: Real-World Startup Scenario Audit
Trace my actual code paths and evaluate how the app currently handles these exact launch scenarios:
- **Cold Start (First Install / Unauthenticated):** Initial storage setup, permissions, and onboarding routing.
- **Cold Start (Returning Authenticated User):** Token validation, cache loading vs. blocking network requests.
- **Expired Session / Unauthorized State:** Redirect behavior and potential race conditions or duplicate navigation pushes.
- **Terminated State via Deep Link or Push Notification:** Whether required services and DI containers are guaranteed to be ready before the target route resolves.
- **Offline / Slow Network at Launch:** Whether any awaited call can freeze the app on the splash screen.

### Phase 3: Tailored Diagnosis & Proposed Solution (No Generic Boilerplate)
Based **only** on the actual files, classes, and packages you discovered in Phase 1, deliver a structured proposal containing:
1. **Current Flow Map & Bottlenecks:** Trace the exact execution order currently happening in my project, pointing out specific files and line numbers where sequential `await` calls, eager singletons, artificial delays, or heavy `initState` calls slow down Time-to-First-Frame (TTFF) or clutter the code.
2. **Scenario Gap Analysis:** A concise table showing how my current code behaves in each of the 5 startup scenarios above, highlighting any bugs, white flashes, or race conditions.
3. **Proposed Clean Architecture Plan:** Recommend the cleanest, fastest startup design tailored to my existing stack (e.g., how to restructure my current `main.dart`, DI, and router), explaining *why* each proposed change improves speed and maintainability—and wait for my approval before applying changes.