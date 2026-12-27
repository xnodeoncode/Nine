# Nine. - Application Message Policy

## Purpose

Use one consistent rule for surfacing outcomes throughout Nine. The message
channel must match how long the user needs the information and whether the user
must make a decision.

## Message Channels

| Situation                                                 | Channel                    |
| --------------------------------------------------------- | -------------------------- |
| Short-lived confirmation that an operation succeeded      | Toast                      |
| Non-critical warning that does not block continued use    | Toast                      |
| Error that must remain visible for recovery or a decision | Persistent page alert      |
| Validation or instructions local to a form                | Inline alert in the form   |
| Destructive or irreversible action confirmation           | Modal (ActionConfirmModal) |
| Application/database cannot continue safely               | Dedicated state or page    |
| Durable event that may require action during a later visit | In-app notification        |

## Toasts

`ToastService` belongs to Shared.UI and is registered with scoped lifetime by
the host application. Components publish through its typed methods:

```csharp
ToastService.ShowSuccess("Changes saved.");
ToastService.ShowError("The operation failed.");
ToastService.ShowWarning("A follow-up action is recommended.");
ToastService.ShowInfo("A new status is available.");
```

Do not use JavaScript alerts for toast feedback. Toasts are transient and are
appropriate only when missing the message does not prevent the user from
completing a later decision.

`ToastContainer` remains a host-level presentation component and subscribes to
the scoped service for the active Blazor circuit.

## Persistent Page Alerts

Use `PageAlert` from `Nine.Shared.UI.Components.Common` for page-level feedback
that must remain visible until dismissed or replaced:

```razor
<PageAlert Variant="PageAlertVariant.Success"
           Message="@successMessage"
           OnDismiss="() => successMessage = null" />

<PageAlert Variant="PageAlertVariant.Error"
           Message="@errorMessage"
           OnDismiss="() => errorMessage = null" />
```

The page owns the message state and dismiss action. `PageAlert` owns consistent
markup, styling, iconography, accessibility, and dismissal behavior.

## Inline Form Feedback

Use inline alerts when validation or instructions belong to one form, field
group, or modal:

- Required field/validation errors
- File-upload restrictions
- Password requirements
- Workflow fields that must be corrected before submission

Do not replace detailed inline validation with a toast.

## Confirmations

Use Shared.UI modal components for confirmations:

- `Modal` for custom confirmation content
- `ActionConfirmModal` for destructive or operational confirmation

Avoid browser-native `window.confirm`, `window.alert`, and `window.prompt`.
Browser dialogs are inconsistent across Electron/Chromium, are difficult to
style, and may interact poorly with Blazor Server user activation.

## In-App Notifications

The notification center is part of the messaging system, but it serves a
different purpose from a toast or persistent page alert.

Use an in-app notification for events that:

- originate outside the user's current page or action;
- are produced by scheduled tasks, workflows, or another user's action;
- may need to remain visible across sessions;
- have read/unread, acknowledgement, dismissal, or action state;
- can be reviewed later from the notification center.

Examples include:

- A lease expiring soon
- An overdue invoice
- A workflow requiring approval
- An important background-task failure
- A maintenance or inspection event requiring follow-up

Do not use the notification center for ordinary immediate feedback such as
“saved successfully” or “invalid file type.” Use a toast, page alert, or inline
alert for those cases.

Do not automatically create both a toast and a persisted notification for every
event. Publish the persisted notification, then let the active UI decide whether
to also show a short-lived toast when the event occurs in the current user's
session.

## Layer Boundaries

Application services, workflow services, background services, and scheduled
tasks must not call `ToastService`.

They should:

- return structured results;
- throw typed/domain errors where appropriate;
- log operational failures;
- or create persistent application notifications.

Razor components choose how to surface the returned outcome. This keeps the
Application layer independent from the UI.

## Logging and User Messages

Logging and user messaging serve different purposes:

- Log the full exception and structured context with `ILogger<T>`.
- Show the user a concise, actionable message.
- Do not put secrets, encryption keys, tokens, connection strings, or full
  sensitive records in user messages or logs.
- If a Toast is not actionable enough, use `PageAlert` instead of extending
  the toast lifetime.

## Selection Examples

| Example                                 | Recommended                       |
| --------------------------------------- | --------------------------------- |
| Record saved                            | Toast                             |
| PDF generated and ready                 | Toast                             |
| Backup upload failed                    | PageAlert + error log             |
| Database encryption will delete/restart | Modal + persistent progress alert |
| Invalid password/form field             | Inline alert                      |
| Database is locked/unsupported          | Dedicated state/page              |
| Background scheduled task failed        | Log + persistent notification     |
| Lease expires soon                      | In-app notification               |
| Invoice becomes overdue                 | In-app notification               |
