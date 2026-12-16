### Sharing inputs at time of ordering

When placing a clinical order, the Placer may need to share relevant clinical information as inputs to the order. These inputs provide context that the Fulfiller needs to carry out the requested service. For example, when prescribing nursing care, a Placer may share the patient's current medication list so that the nursing care provider has the information needed to safely administer and monitor medications.

There are two major use cases when there is a RESTful exchange established between the Placer and Filler: `Task` at the Placer or `Task` at the Fulfiller.

When the `Task` is at the Fulfiller the expectation is that the Fulfiller will do a search on the Placer's FHIR Server to obtain the necessary information about the clinical order. This allows the Fulfiller to access the information that is relevant to the order, subject to the appropriate access control rules.

When the `Task` is at the Placer there is an implicit (or explicit) subscription of the Fulfiller to the Placer for the `Task`. In this case the Placer can provide the necessary information within the subscription notification `Bundle`. This allows the placing of the order and the necessary information in a single exchange, where the Placer determines what the initially provided information is.

In summary, when the Placer wants to provide information in a single exchange at the time of order, they should use the following bundle types:

* Subscription Notification Bundle for a RESTful exchange when `Task` is at Placer
* Message Bundle for a messaging exchange.

Other bundling mechanisms are out of scope of this IG.

### Sharing additional information about a clinical order

#### Provided by placer unsolicited

Placers may provide supporting information alongside a request or its coordination task. As a guide, if the supporting information relates to why the request was authorized or what is authorized, it is associated with the Request resource (via `Request.supportingInfo`). Conversely, if the supporting information relates to how the request should be fulfilled, it is supplied with the Task (via `Task.input`).

For example, a Placer may wish to indicate that they received confirmation from a Payer that they would pay for a given service, and this may have impacted their choice of treatment — this context relates to the authorization itself. If a Placer has collected a Specimen that they expect a Fulfiller will use to perform a Lab Test, this relates to how the request is fulfilled and would be supplied with the Task.

Fulfiller systems may also update the Coordination Task's inputs with details of how they are fulfilling the request. For example, a Fulfiller may ask that a patient complete a Questionnaire and then track that this was used as input for their fulfillment of the related Request.

#### Request for additional information by fulfiller

In some cases, a Fulfiller may determine that they need additional information from the Placer before they can proceed with fulfilling a request. See the [Fulfillers requesting additional information](fulfiller-need-for-additional-info.html) pattern for details on how this is handled.

### Surfacing supporting information

Surfacing supporting information is the ability for a third party, the Placer, or the Fulfiller to access the supporting information that was used for the authorization and/or the fulfillment of the request. This is used, for example, when information that is relevant for the execution of an order arrives late – such as in response to a [request for additional information by the Fulfiller](#request-for-additional-information-by-fulfiller) – and needs to be persisted.

There are several ways to do this:
* The Order Placer updates the existing Request (see [Cancelling and Modifying Orders](cancelling-and-modifying-requests.html)).
* The Task with all its `.input` is persisted (see [Task inputs and outputs](#task-inputs-and-outputs)).
* The information is persisted independently in the clinical repository (e.g., QuestionnaireResponse) and referenced or retrieved dynamically via searches.
* The supplementary information is referenced directly within the outcome, such as a DiagnosticReport (`DiagnosticReport.supportingInfo`, an R5 element; in R4 this would need an extension).
* The Filler creates a secondary Request (e.g., filler-order) to carry the late-arriving context in `.supportingInfo`, referencing the original Placer order via `Request.basedOn`.

Which of these mechanisms are used, and how, is defined in derived IGs.

### Sharing outcomes of clinical orders

Many types of referrals and orders will involve the creation of output resources, either as a final product or as part of an intermediate workflow step. This could include a results report, individual observations, a proposed plan of care, a consult note, etc. 

This section provides basic guidance for how these outputs may be communicated between the Fulfiller and the Placer. 

Generally, the creator of an output  will make a resource representing that output available on their FHIR server and provide a reference in the shared Coordination Task's Task.output, wherever that coordinating Task is hosted.

Placers may choose to create their own local representation of that content, and additionally, to host their own copy of that content on their own FHIR server so that its information is discoverable for others involved in a patient's care. Provenance FHIR resources MAY be used to indicate that the originator of the latest version of the Output is the owner, though note that many Event resources will already implicitly indicate their source (such as in DiagnosticReport.performer and .resultsInterpreter).


#### Preliminary or Intermediate Results, Addenda, and Updates with FHIR Servers

In some contexts, a partial result may be shared from one system to another, or a later actor in the chain of care may decide to modify an earlier result. When this occurs, the actor may do so by updating their local representation of the earlier output, updating their FHIR resources for that content, and updating the Provenance, if recorded, to indicate that they are now the 'source of truth'. The actor may notify others in the chain of the update based on their business agreements and using mechanisms described in this guide. 

For example - that update may be communicated with a Message that's been pre-defined to indicate a correction or update, or the originator of the Output document may receive a SubscriptionStatus notification that a copy of their document has been modified and should now be seen as the source of Truth. In that case, they SHOULD update their local copy and any provenance as
needed.

The same directives for distributing outputs to CC recipients described under [Final Results/Outcomes](#final-resultsoutcomes) apply to intermediate and preliminary results as well.


#### Final Results/Outcomes

Providers often wish to ensure that other members of the patient's care team are made aware of outputs beyond the direct placer-fulfiller relationship. For example, a patient's Oncologist may order a lab test and wish to ensure that the patient's Primary Care Provider is given a copy of the result.

These intended CC recipients may be communicated via [CommunicationRequest resources](https://hl7.org/fhir/communicationrequest.html). When Placers wish to ensure that an Output is communicated to a specific destination for a CC provider, Placers SHOULD use a PractitionerRole resource in `CommunicationRequest.recipient`. Multiple CommunicationRequest resources can correspond to a single Workflow Request resource; for example, the Placer may indicate that there are specific providers they intend to notify of a result themselves via a CommunicationRequest resource with `.informationProvider` set to the Placer. This can serve a helpful function of informing the Fulfiller that they do not need to notify those recipients of the Output.

### Task inputs and outputs

Outcomes of an execution can be referenced in the execution results (e.g. DiagnosticReport), or in the Task. The outputs that fulfill a request, such as a DiagnosticReport or a Procedure, should be in the Coordination `Task.output`.

Many services will require the generation of intermediate records. A sub-task that generates some records (e.g. filling a form, capturing Consent) should include that as their `Task.output`. These sub-tasks may link back to the original Coordination Task. Such outcomes MAY be included in the Coordination Task.

The core principles for using `Task.input` and `Task.output` are the following:
* **`Task.input`:** Existing record or prerequisite data required to execute a specific task belongs in `Task.input`.
  * If a resource listed in `Task.input` (such as a specimen) is modified or updated during execution, it remains in `Task.input`.
* **`Task.output`:** New data, record, or deliverable created directly through the execution of a specific task belongs in `Task.output`.
* If information is available when a Request is made and is pertinent to the authorization, it should be in `Request.supportingInfo`.

This also applies across different levels of Tasks:
* When an intermediate sub-task executes (e.g., collecting a specimen, gathering patient consent, completing a screening form), the resulting artifact is recorded as `Task.output` on that sub-task.
* At the coordination (parent) Task level, that same artifact functions as a prerequisite. Therefore, it can optionally be referenced in the parent Task's `Task.input` as a matter of workflow convention and convenience, preventing systems from having to traverse the entire `Task.partOf` hierarchy to find critical information.

Examples:
* **MRI:** a ServiceRequest for an MRI, and a Coordination Task "Get me a result for MRI". A sub-task "Check MRI safe" has the completed MRI screening form as its `Task.output`. The Coordination Task's `Task.output` is the DiagnosticReport and ImagingStudy. Optionally, the screening form is also in the Coordination Task's `Task.input`, so it can be found without traversing the Task hierarchy.
* **Surgery:** a ServiceRequest for surgery, and a Coordination Task "Perform surgery". A sub-task "Collect consent" has the collected consent as its `Task.output`. The Coordination Task's `Task.output` is the Procedure and the procedure note. Optionally, the consent is also in the Coordination Task's `Task.input`, so it can be found without traversing the full Task hierarchy. The Placer is only expected to need to look at the top-level Tasks.
* **Hemolyzed specimen:** if a specimen is an input, it is always an input to the execution. The Observation that says "specimen is hemolyzed" is an output.

### Effect of intermediaries


### Access Controls 

Actors in a RESTful exchange often wish to limit the set of resources that another actor may access (or the interactions they may initiate), with more granularity than what is provided with traditional OAuth 2.0 scopes. For example, a Placer may want a Fulfiller to access only the information related to the Requests that were sent to that Fulfiller.

Ways to accomplish this include:
* **Authorization hint:** senders of a notification may include an [authorization hint](https://build.fhir.org/ig/HL7/fhir-subscription-backport-ig/StructureDefinition-notification-authorization-hint.html), defined in the Subscriptions R5 Backport, that the recipient may redeem while requesting an access token. Its creator may use it to tailor the set of resources that the actor presenting it may access. For example, this can be used to limit a Service Provider to only obtaining information on patients for whom an authorization hint has been sent to them as part of a referral notification.
* **SMART permission tickets:** a [SMART permission ticket](https://joshuamandel.com/smart-permission-tickets-wip/) is an authorization grant, signed by its issuer, that a client presents to obtain an access token limited to what the ticket allows. This specification is a work in progress.

This guide does not require any specific mechanism.

<figure>
{%include share-outputs.svg%}
</figure>
<br clear="all"/>




