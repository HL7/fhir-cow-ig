This section describes how an order may be cancelled or modified after creation. In this section, the term "Request Resource" refers to one of the request resources that follow the [Request](https://www.hl7.org/fhir/workflow.html#request) pattern. 

Usually only the Placer can modify the Request; others (the Fulfiller, or another stakeholder such as the patient) should ask the Placer, using an [Order Change Request Task](StructureDefinition-order-change-request-task.html). Such a Task can ask for:
* a change of the status of the Request: `Task.code` is `abort`, `suspend`, `resume` or `mark-complete`;
* a change of the content of the Request: `Task.code` is `change`, and `Task.input` holds the proposed Request;
* the replacement of the Request by an alternative: `Task.code` is `replace`, and `Task.input` holds the proposed alternative Request.

This guide requires that in circumstances where FHIR servers are prevalent and where resources are discoverable, the Request resource that serves as the source-of-truth for the exchange SHALL be hosted on a FHIR server under the authority of the system from which it originated. Each party involved in an order, referral, or Transfer workflow may of course have their own internal representation as well. Actors SHOULD indicate if their own representation of a resource is not ‘primary’, however. 

A Request resource SHALL only ever be directly modified by the party which instantiated that resource. 

In such circumstances, the shared Fulfillment Task used by both the Placer and Fulfiller may be hosted on either the Placer’s FHIR server or the Fulfiller's FHIR server as the circumstances demand. Trading partners must decide as part of their pre-coordinated activity where the shared status-tracking Task will be hosted.
 
As general guidance, this guide recommends that [Request resource].replaces be used when one Request replaces another and use of Request resources and Tasks  with an intent of “Proposal” when one actor would like to suggest that the other authorize an action.

<a name="fulfCancel"></a>
### Placer Initiated Cancellations

This is equivalent to the normal flow through the step that an intended performer has been selected. In this flow, a Placer sends a cancellation request to the Fulfiller via a [Fulfillment Cancellation Request Task](StructureDefinition-cancellation-request-task.html) - having a status of “Requested” and a code of “Abort”. This satisfies a requirement of the FHIR Task State Machine that a task may not move from in-progress to cancelled. 


Usually, until the Fulfiller begins work (indicated by updating the Fulfillment Task to a status of in-progress), the Placer may cancel that request by directly updating the Fulfillment `Task.status` to cancelled. In some cases the Placer may be allowed to directly update the Fulfillment `Task.status` to cancelled even after the work has started; this is valid from a FHIR Workflow perspective. Parties MAY determine by business agreement when there should be agreement or other coordination involved in cancelling the fulfillment of a request. This can be managed using a Fulfillment Cancellation Request Task, with `.code` set to `abort`, a `.status` of `requested`, and the original Fulfillment Task in focus.

Downstream specification authors are expected to determine what mechanism, if any, will be used to communicate a request to cancel fulfillment, or whether there is a workflow inflection point past which a Fulfillment Cancellation Request Task should be used.

If the Placer and the Fulfiller attempt to update `Task.status` at nearly the same time, this can be handled via HTTP status codes and OperationOutcomes that indicate to a party that their attempt to update the Task (via HTTP PUT) was unsuccessful.

The filler may accept or reject that Cancellation by updating the Fulfillment Cancellation Request Task.status to Accepted or Rejected, and they MAY update the status of the Fulfillment Task as well.   

<figure>
{%include cancelation-when-in-progress-example-task-at-fulfiller.svg%}
</figure>

```
Request Resource
    * id: Request1
    * Status: revoked

1..* Fulfillment Task:
    * id: task1
    * Status: cancelled
    * Code: fulfill
    * Intent: order
    * Focus: Request1
```
Note that this guide makes no requirements around whether a Placer may cancel the ServiceRequest. This guide does not require that the Placer first check the status of the Fulfillment Task before cancelling the Request. Such requirements may be imposed via business agreements. Placers SHALL create or update a Fulfillment Task to indicate cancellation, in  addition to updating the ServiceRequest.status. 
 
Also note that even once a Fulfillment Task is in-progress, Fillers may choose to immediately accept requests for cancellation per business agreements; user input at the Fulfiller is not required.  


Upon receiving the request, the filler accepts or rejects the cancellation by updating the Fulfillment Cancellation Request Task `.status`.  

The filler may accept or reject that Cancellation by updating the Fulfillment Cancellation Request Task.status to Accepted or Rejected, and they MAY update the Fulfillment Task to On Hold.  
 
* Before there is a Fulfillment Task, the Placer MAY simply change the request.status.  
* When there is already a Fulfillment Task, it is necessary to cancel the Fulfillment Task by issuing a Fulfillment Cancellation Request Task or setting Fulfillment Task.status directly to Cancelled.
  

<a name="authCancel"></a>
### Fulfiller request to cancel the Request
In some cases a Fulfiller may determine that the authorization for a service for a particular patient is inappropriate or even dangerous. Since the Request resource that authorizes the service is only modifiable by the Placer, the Fulfiller uses an [Order Change Request Task](StructureDefinition-order-change-request-task.html) with a code of `abort` to request from the Placer to cancel their request.

```
Request Resource:
    * id: serviceRequest1 
    * status: active
    * intent: order
Fulfillment Task:
    * status: rejected/cancelled/failed
    * focus: serviceRequest1
Order Change Request Task:
    * Status: requested
    * Code: abort
    * focus: serviceRequest1
```

<div markdown="1">
Question for balloters: Currently there are no formal constraints on the Task.focus element in the profiles created in the Implementation Guide. The intent as expressed in the definitions is that Task.focus, for the purposes described in the IG, is to be a reference to a Request resource. Not all resources that implement the [Request pattern](https://hl7.org/fhir/R4/request.html), however, are relevant as *the* Request resource for Clinical Order Workflows. The following are the ones currently considered relevant, and the ones not considered relevant:

* Relevant: CommunicationRequest, DeviceRequest, MedicationRequest, NutritionOrder, ServiceRequest, SupplyRequest, VisionPrescription
* Not relevant: Appointment, AppointmentResponse, CarePlan, Claim, Contract, CoverageEligibilityRequest, EnrollmentRequest, ImmunizationRecommendation, Task (special case)

Please provide a comment with your ballot return.
</div>
{:.stu-note}

### Fulfiller Decline to Perform:

This flow is equivalent to the normal flow up to the point that a Placer first notifies a potential Fulfiller of a service request. In this flow, a Fulfiller declines to perform the service, and may or may not specify a reason. 

```
Request Resource:
    * Status: active
    * Intent: order
1 Task:
    * Status: Rejected
    * Performer: <specified>
    * Code: Fulfill
    * Intent: order
```

If Fulfillers feel that no actor should fulfill a request, they may additionally send a proposal back to the Placer with:

```
OrderChangeRequest Task:
    * Status: Requested
    * Code: Abort
    * Intent: Proposal
    * Focus: Request
```

### Fulfiller Proposal for Particular or Alternative Service

This flow is equivalent to the normal flow through the step that a Placer notifies an intended performer of an available service request. The potential Fulfiller in this flow then notifies the Placer of a proposal for a specific or alternative service. 

This could be expected (such as a bid) or a proposed modification to the original request for which the Fulfiller seeks approval (as in many cases, the Placer need not be aware of the specifics of what the Fulfiller is performing).

```
Request Resource (Original):
    * id: initial-request
    * status: active
    * intent: order
Task:
    * Status: Rejected
    * StatusReason: Alternative Proposal
    * Performer: <specified>
    * Code: Fulfill
    * Focus: initial-request
    * Output (0..*)  
      * Type: Alternative (exact value set TBD)
      * Value: a new Request resource (proposed) – see below

Request Resource (proposed):
    * Status: active
    * Intent: Proposal
```

Instead of declining, the Fulfiller may send an [Order Change Request Task](StructureDefinition-order-change-request-task.html) with a code of `replace` and the proposed Request in `Task.input`, to ask the Placer for a decision without declining:

```
Order Change Request Task:
    * Status: requested
    * Code: replace
    * Focus: initial-request
    * Input: the proposed Request
```

A Placer may accept that proposal by:
1. Optionally – creating a new Request that matches the proposal, updating the status of their original Request to Revoked, and indicating in Request.replaces on the new request that it is a replacement. This Request may include the proposal in Request.basedOn
2. Sending a Task back to the Fulfiller with Task.Focus set to the replacement Request or proposal and an intent of Order.

### Fulfiller Selection of a More Specific Service (Under Original Authority)

Fulfillers, as specialists, may elect to perform a more specific service than what was originally requested by a Placer. For example, a protocolling radiologist may determine that a request for imaging should be performed as a specific procedure. The more specific service may or may not be of interest to the Placer. If the Fulfiller needs to surface the Request corresponding to the more specific service they will perform, they may create a new Request with Request.basedOn referencing the Placer’s Request. 

Any output generated from this new service may still be linked in the Task.output of the shared Fulfillment Task. Additionally, the output may be linked back to the original Request by following the chain of references.

Such a scenario may also occur in the case that a procedure could not be completed as originally ordered. For example, if a request is created that a patient undergo a Nuclear Medicine rest/stress test, in some circumstances a patient may only be able to perform the rest portion. 

### Fulfiller Unable to Perform:
In some scenarios, a Fulfiller who initially accepted a request finds that they can no longer perform the requested service. Examples include when a specimen is dropped or if a bed in a long term care facility didn’t become available when expected. 

Such scenarios may be represented like the below. The Fulfiller may update their shared Fulfillment Task to indicate that the attempt failed. A Placer may then decide whether to cancel the request, to initiate Tasks to others to fulfill the request, etc.
```
Request Resource:
    *  Status: active
    *  Intent: order
1 Task:
    * Status: Failed
    *  Performer: <specified>
    *  Code: Fulfill
    *  Intent: order
```

### Cancellation and rejection states

The following states support the patterns described on this page, where a Request is cancelled by the Placer, or declined, not performed, or replaced by a proposal from the Fulfiller.

These are possible states, not a sequence of states nor an exhaustive list. For example, cancellation may be initiated by the Placer, and then accepted or not by the Fulfiller.

| Workflow State to Represent | Request resource representation |Task resource representation | Event resources representation | Descriptions |
| ----------------------------- | -----------------------------| -----------------------------| -----------------------------| -----------------------------| 
| Placer cancelled the Fulfillment Task | Request:<br>- Status: revoked<br>- Intent: order | Fulfillment Task:<br>- Status: cancelled<br>- Code: fulfill<br>- Intent: order<br>- Focus: [the Request] | *Not relevant* | This state represents the situation when the Placer no longer wants the Request to be fulfilled and cancels the Fulfillment Task directly – usually until the Fulfiller begins work (Fulfillment Task status in-progress); after that, as determined by business agreement or downstream guidance. |
| Placer requested cancellation | Request:<br>- Status: revoked<br>- Intent: order | Fulfillment Task:<br>- Status: in-progress (MAY be on-hold)<br><br>Fulfillment Cancellation Request Task:<br>- Status: requested<br>- Code: abort<br>- Focus: [the Fulfillment Task] | *Not relevant* | This state represents the situation when the Placer no longer wants the Request to be fulfilled and asks the Fulfiller to cancel the fulfillment, using a Fulfillment Cancellation Request Task with the Fulfillment Task in `Task.focus`. The Fulfiller may accept or reject it. |
| Fulfiller declined | Request:<br>- Status: active<br>- Intent: order | Task:<br>- Status: rejected<br>- Performer: [specified]<br>- Code: fulfill<br>- Intent: order | *Not relevant* | This state represents the situation when a potential Fulfiller declines to perform the Request, and may or may not specify a reason. |
| Fulfiller unable to perform | Request:<br>- Status: active<br>- Intent: order | Task:<br>- Status: failed<br>- Performer: [specified]<br>- Code: fulfill<br>- Intent: order | *Not relevant* | This state represents the situation when a Fulfiller who accepted the Request can no longer perform it – for example, when a specimen is dropped. The Placer may then cancel the Request, ask another Fulfiller, etc. |
| Fulfiller requested cancellation of the Request | Request:<br>- Status: active<br>- Intent: order | Fulfillment Task:<br>- Status: rejected / cancelled / failed<br><br>Order Change Request Task:<br>- Status: requested<br>- Code: abort<br>- Focus: [the Request] | *Not relevant* | This state represents the situation when the Fulfiller determines that the Request should not be performed – for example, because it is inappropriate or unsafe – and asks the Placer, who alone can modify the Request, to cancel it, using an Order Change Request Task with a code of `abort` and the Request in `Task.focus`. |
| Fulfiller declined with a proposed alternative | Original Request:<br>- Status: active<br>- Intent: order<br><br>Proposed Request:<br>- Status: active<br>- Intent: proposal | Task:<br>- Status: rejected<br>- StatusReason: alternative proposal<br>- Focus: [the original Request]<br>- 0..* Output: [the proposed Request] | *Not relevant* | This state represents the situation when the Fulfiller does not perform the Request as placed and proposes a specific or alternative service: the Task is rejected with a `Task.statusReason` of alternative proposal, and the proposed Request (intent proposal) is in `Task.output`. Instead of declining, the Fulfiller may ask the Placer with an Order Change Request Task with a code of `replace`. |
| Placer accepted the proposal | Original Request:<br>- Status: revoked (if replaced)<br><br>New Request (optional):<br>- Status: active<br>- Intent: order<br>- Replaces: [the original Request]<br>- BasedOn: [the proposed Request] | Task:<br>- Status: requested<br>- Focus: [the new Request, or the proposed Request]<br>- Code: fulfill<br>- Intent: order | *Not relevant* | This state represents the situation when the Placer accepts the Fulfiller's proposal and sends a Task to the Fulfiller with the new Request or the proposed Request in `Task.focus` and an intent of order. Optionally, the Placer first creates a new Request that replaces the original (`Request.replaces`, with the proposed Request in `Request.basedOn`) and revokes the original Request. |
{: .grid .table-striped}
