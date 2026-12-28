ValueSet: OrderChangeRequestCodes
Id: order-change-request-code
Title: "Order Change Request Codes"
Description: "Codes for `Task.code` in an Order Change Request Task: the change that is requested for a Request resource - a change of its status, a change of its content (`change`), or its replacement by an alternative Request (`replace`)."
* ^extension.url = "http://hl7.org/fhir/StructureDefinition/structuredefinition-wg"
* ^extension.valueCode = #oo
* ^status = #active
* ^experimental = false
* http://hl7.org/fhir/CodeSystem/task-code#abort
* http://hl7.org/fhir/CodeSystem/task-code#resume
* http://hl7.org/fhir/CodeSystem/task-code#suspend
* COWTaskCodeCS#mark-complete
* http://hl7.org/fhir/CodeSystem/task-code#change
* http://hl7.org/fhir/CodeSystem/task-code#replace
