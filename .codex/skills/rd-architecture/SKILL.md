---
name: ios-screen-rdmodule
description: Use RDModule to create iOS screens, pages, or view controllers, including within larger features. Apply its subview, shared UI component, Interactor, Logic, Proxy, service, Presenter, and Router rules when modifying or reviewing existing RDModule screens.
---

# RDModule screens

## Creating a new screen

1. Use the Xcode template at `~/Library/Developer/Xcode/Templates/File Templates/RDModule.xctemplate`.
2. Generate the module under the app target's `Screens/` directory. In this project the destination is `TestSkillApp/Screens/<ModuleName>/`. Create `Screens/` if missing.
3. Use the template's `___VARIABLE_moduleName___/` directory as the module root. Preserve its file structure, replace `___VARIABLE_moduleName___` in directory names, filenames and Swift code with the module name, and expand `___TEMPLATEFILEHEADER___` following the project's header convention.
4. Implement the screen in the generated files and verify that no template placeholders remain.

## Architecture for new and existing screens

### Screen subviews and shared UI components

When a subview grows large enough to extract into its own file, create `Module/Subviews/` inside the screen and keep all extracted screen-specific subviews there.

If a UI component can be reused across screens or the task asks to move it to Core, place it in the app target's `UICore/` directory (`TestSkillApp/UICore/` here). Give it a general name that describes its purpose without a screen prefix, such as `AmountField`. Reuse the shared implementation wherever needed.

### Interactor

Name every Interactor protocol method as an event using `<source>Did<Event>`, e.g. `doneButtonDidTap()`, `viewDidFirstAppear()`, or `textDidChange(text:)`. Describe what happened in the UI. Keep commands such as `finishPayment()`, `loadData()`, and `openInfo()` out of the protocol. Private Logic helpers may use names such as `fetchData()` or `validate()`.

### Logic

Logic decides which screen to open, when to dismiss, whether to show a snack, its type and text, and the order of these actions. Call the Presenter methods separately. For example, after checking that payment can finish, perform both calls in `PaymentLogic.doneButtonDidTap()`:

```swift
await presenter.present(snack: .success("Всё хорошо!"))
await presenter.presentDismiss()
```

### Proxy and network services

Implement all network requests in separate services. Logic requests data through the screen's Worker protocol. The Proxy implements that protocol and calls the appropriate services to obtain the data. Keep request construction and execution inside the services.

### Data models and mapping

Place each DTO, including nested response types, in its own Swift file named after the type inside the service's `DTO/` subfolder. For example, keep `Services/RatesService/RatesService.swift` and place `ValCursDTO.swift` in `Services/RatesService/DTO/`.

Use distinct structures with the following suffixes at each data boundary.

- Service → Proxy: `<Name>DTO` mirrors the backend response, including nesting and raw values. Typically conform to `Decodable`. Use a format-specific parser when needed, for example for XML.
- Proxy → Interactor: the Proxy maps DTOs to `<Name>Domain` through the Worker protocol. Keep only the fields needed by the screen.
- Interactor → UI: the Interactor implementation (Logic) maps domain data to `<Name>Model` based on what the view displays. Format values here. Pass the model through the Presenter in the screen's `Presentation` state.

### Presenter and Router

Declare each screen-specific navigation method on the Presenter protocol and implement it in the Router. Each method must start with `present` and only open one specific destination. The Router implements the transition chosen by Logic:

```swift
func presentInfo() async {
    fullScreenCover {
        Info.make()
    }
}
```

Keep business decisions and snack construction out of the Router. Never bundle actions into a Presenter or Router method such as `finishPayment()`, even if renamed to `presentFinishPayment()`.

Preserve the existing infrastructure methods of `RDPresenter` and `RDRouter` and the screen state update `present(_ presentation: Presentation)`. These are exempt from the destination-only rule and naming convention.

## Before finishing an implementation or review

Check the affected protocols, implementations, and call sites. Fix violations within the implementation scope or report them during review.

- [ ] Extracted screen-specific subviews are in `Module/Subviews/`.
- [ ] Reusable UI components and UI elements moved to Core are in `UICore/` and have screen-independent names.
- [ ] Every custom Router method starts with `present` and only opens its named screen, apart from the infrastructure and state updates above.
- [ ] Router contains no business decisions.
- [ ] Every Interactor protocol method describes a UI event.
- [ ] Logic chooses destinations, dismissals, snacks, and action order.
- [ ] Proxy obtains remote data through services that build and execute the network requests.
- [ ] Each DTO has its own file at `Services/<ServiceName>/DTO/<Name>DTO.swift`.
- [ ] Proxy maps `DTO` to `Domain`, Logic maps `Domain` to `Model`, and the UI receives only display-ready models.
- [ ] Presenter exposes no combined business workflows.
