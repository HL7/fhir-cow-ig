Instance:    CowNotificationStatusExample
InstanceOf:  COWSubscriptionStatus
Usage:       #example
Title:       "COW Notification Status"
Description: "Example of a COW subscription notification status"
* id       = "cow-notification-status-example"
* parameter[subscription].name = "subscription"
* parameter[subscription].valueReference.identifier.value = "77240214"
* parameter[subscription].valueReference.identifier.system = "https://placer.example.org/cow-subscrition/orders"
* parameter[status].name = "status"
* parameter[status].valueCode = #active
* parameter[type].name = "type"
* parameter[type].valueCode = #event-notification
* parameter[notificationEvent].name = "notification-event"
* parameter[notificationEvent].part[eventNumber].name = "event-number"
* parameter[notificationEvent].part[eventNumber].valueString = "3323"
* parameter[notificationEvent].part[eventFocus].valueReference = Reference(COWCoordinationTask)
* parameter[notificationEvent].part[eventTimestamp].valueInstant = "2025-03-28T15:44:18.1882432-05:00"

Instance:    COWCoordinationTask
InstanceOf:  CoordinationTask
Usage:       #example
Title:       "COW Coordination Task"
Description: "Example of a COW 'please fulfill' coordination task"
* id                  = "cow-coordination-task-example"
* identifier.value    = "f085e001-2e55-4ae0-aa1b-f5e17ec42d91"
* identifier.system   = "https://placer.example.org/cpoe"
* status              = #in-progress
* intent              = #order
* code.coding.code    = #fulfill
* code.coding.system  = "http://hl7.org/fhir/CodeSystem/task-code"
* focus               = Reference(COWServiceRequest)


Instance:    COWServiceRequest
InstanceOf:  ServiceRequest
Usage:       #example
Title:       "COW Service Request"
Description: "Example of a COW ServiceRequest for a Glucose lab test designated by https://loinc.org/2345-7"
* id            = "cow-service-request-example"
* identifier.value    = "5f8b4be6-9484-449d-a217-7472a0389899"
* identifier.system   = "https://placer.example.org/ehr"
* status          = #active
* intent          = #order
* code.coding.code = #2345-7
* code.coding.system = "http://loinc.org"
* subject.identifier.value = "553242"
* subject.identifier.type.coding.code = #MR
* subject.identifier.type.coding.system = "http://terminology.hl7.org/CodeSystem/v2-0203"
* subject.identifier.system = "https://placer.example.org/ehr"
* subject.type = #Patient
* subject.display = "Mr. John Doe"

Instance:    COWCancellationTask
InstanceOf:  CancellationRequestTask
Usage:       #example
Title:       "COW Fulfillment Cancellation Task"
Description: "Example of a COW cancellation task created by the Placer in order to indicate to the Fulfiller that their execution of the request needs to be cancelled."
* id                  = "cow-cancellation-task-example"
* identifier.value    = "e5ffec7e-4b00-4a9b-88db-e9c848aed46c"
* identifier.system   = "https://placer.example.org/cpoe"
* status              = #requested
* intent              = #order
* code                = http://hl7.org/fhir/CodeSystem/task-code#abort
* focus               = Reference(COWCoordinationTask)

Instance:    COWAuthorizationCancellationTask
InstanceOf:  OrderChangeRequestTask
Usage:       #example
Title:       "COW Authorization Cancellation Task"
Description: "Example of a COW cancellation task created by the Fulfiller in order to request from the Placer that the authorized service is cancelled."
* id                  = "cow-authorization-cancellation-task-example"
* identifier.value    = "62f22c58-44d5-41ef-858b-f5722866b5cd"
* identifier.system   = "https://filler.example.org/lab"
* status              = #requested
* intent              = #proposal
* code                = http://hl7.org/fhir/CodeSystem/task-code#abort
* focus               = Reference(COWServiceRequest)

Instance:    COWOrderChangeRequestTaskChange
InstanceOf:  OrderChangeRequestTask
Usage:       #example
Title:       "COW Order Change Request Task: change"
Description: "Example of an Order Change Request Task created by the Fulfiller to request from the Placer a change to the content of the Request: the proposed Request, with the requested change, is in Task.input."
* id                  = "cow-order-change-request-task-change-example"
* identifier.value    = "0b6f2d61-8c1e-4f43-9b0c-3a3c9f0e2d7a"
* identifier.system   = "https://filler.example.org/lab"
* status              = #requested
* intent              = #proposal
* code                = http://hl7.org/fhir/CodeSystem/task-code#change
* focus               = Reference(COWServiceRequest)
* input[0].type.text  = "Proposed Request"
* input[0].valueReference = Reference(COWServiceRequestChangeProposal)

Instance:    COWServiceRequestChangeProposal
InstanceOf:  ServiceRequest
Usage:       #example
Title:       "COW Service Request: proposed change"
Description: "Example of a proposed ServiceRequest, used as input of an Order Change Request Task with code change: the same Glucose lab test as the original Request, with a fasting specimen requested."
* id            = "cow-service-request-change-proposal-example"
* status          = #active
* intent          = #proposal
* code.coding.code = #1558-6
* code.coding.system = "http://loinc.org"
* code.coding.display = "Fasting glucose [Mass/volume] in Serum or Plasma"
* subject.identifier.value = "553242"
* subject.identifier.type.coding.code = #MR
* subject.identifier.type.coding.system = "http://terminology.hl7.org/CodeSystem/v2-0203"
* subject.identifier.system = "https://placer.example.org/ehr"
* subject.type = #Patient
* subject.display = "Mr. John Doe"

Instance:    COWOrderChangeRequestTaskReplace
InstanceOf:  OrderChangeRequestTask
Usage:       #example
Title:       "COW Order Change Request Task: replace"
Description: "Example of an Order Change Request Task created by the Fulfiller to request from the Placer that the Request is replaced by an alternative: the proposed alternative Request is in Task.input."
* id                  = "cow-order-change-request-task-replace-example"
* identifier.value    = "7d4a8e2f-51b3-4c6e-a0f9-2e8b6c1d3f45"
* identifier.system   = "https://filler.example.org/lab"
* status              = #requested
* intent              = #proposal
* code                = http://hl7.org/fhir/CodeSystem/task-code#replace
* focus               = Reference(COWServiceRequest)
* input[0].type.text  = "Proposed Request"
* input[0].valueReference = Reference(COWServiceRequestAlternativeProposal)

Instance:    COWServiceRequestAlternativeProposal
InstanceOf:  ServiceRequest
Usage:       #example
Title:       "COW Service Request: proposed alternative"
Description: "Example of a proposed alternative ServiceRequest, used as input of an Order Change Request Task with code replace: a Hemoglobin A1c test instead of the Glucose test of the original Request."
* id            = "cow-service-request-alternative-proposal-example"
* status          = #active
* intent          = #proposal
* code.coding.code = #4548-4
* code.coding.system = "http://loinc.org"
* code.coding.display = "Hemoglobin A1c/Hemoglobin.total in Blood"
* subject.identifier.value = "553242"
* subject.identifier.type.coding.code = #MR
* subject.identifier.type.coding.system = "http://terminology.hl7.org/CodeSystem/v2-0203"
* subject.identifier.system = "https://placer.example.org/ehr"
* subject.type = #Patient
* subject.display = "Mr. John Doe"

Alias: $COWSubStatus = https://example.org/fhir/Subscription/COW/$status

Instance:    COWNotificationExampleStatusOnly
InstanceOf:  COWSubscriptionNotification
Usage:       #example
Title:       "COW Notification: Status with Focus only"
Description: "COW example of a Subscription Notification, where the status only points to the focal Task"
* id        = "cow-notification-status-only-example"
* timestamp = "2025-03-28T19:44:13-05:00"
* entry[0].fullUrl = "urn:uuid:58c593d1-df96-4000-b1c3-d9fdcac876d7"
* entry[0].resource = CowNotificationStatusExample
* entry[0].request.method = #GET
* entry[0].request.url = $COWSubStatus
* entry[0].response.status = "200"

Instance:    COWMessageHeaderExample
InstanceOf:  COWMessageHeader
Usage:       #example
Title:       "COW MessageHeader Example"
Description: "COW example of a message header for an order update"
* id       = "cow-message-header-example"
* eventCoding       = http://hl7.org/fhir/uv/cow/CodeSystem/cow-message-header-event#order-update
* source.endpoint   = "https://placer.example.org/fhir/$processAck"
* focus = Reference(COWCoordinationTask)