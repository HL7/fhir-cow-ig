This guide is based on FHIR R4. Its workflow patterns – Requests, Tasks, the states they go through and the ways they are exchanged – are independent of the FHIR version. This page lists the differences between FHIR R4 and R5 that affect the resources used in this guide, and their impact for implementers.

### Differences between R4 and R5

| Topic | R4 (this guide) | R5 | Impact for this guide |
|---|---|---|---|
| Grouping of requests | `RequestGroup` | Renamed `RequestOrchestration` | Same role; R5 implementations use the R5 name. |
| Subscriptions | [Subscriptions R5 Backport](https://hl7.org/fhir/uv/subscriptions-backport/) (this guide depends on it) | Topic-based subscriptions are native (`SubscriptionTopic`, `Subscription.topic`) | The notification patterns are the same; in R5 the backport is not needed. |
| Task performer and reason | `Task.performerType`, `Task.owner`; `Task.reasonCode` / `Task.reasonReference` | `Task.requestedPerformer`, `Task.performer` (function, actor), `Task.owner`; `Task.reason` (CodeableReference) | Element names differ when mapping the Task profiles of this guide to R5. |
| MessageHeader event | `MessageHeader.eventCoding` / `MessageHeader.eventUri` | `MessageHeader.eventCoding` / `MessageHeader.eventCanonical` | How the event is conveyed in messaging. |
{:.grid}

The search parameters and code systems defined by this guide are defined for R4.

### Future versions

Later versions of FHIR may change the resources used in this guide further. The workflow patterns described in this guide are expected to remain applicable; implementers using a later version should map the elements used here to the corresponding elements of that version.
