#Region Public

// Compares unique unit IDs in a shipment manifest and a sequence of physical scans.
//
// Parameters:
//  Manifest - Array - expected unit identifiers.
//  Scans - Array - observed unit identifiers in scan order.
//
// Returns:
//  Structure - discrepancy lists and completion flag.
Function MatchReceipt(Manifest, Scans) Export

	Result = New Structure;
	Result.Insert("Matched", New Array);
	Result.Insert("Missing", New Array);
	Result.Insert("Unexpected", New Array);
	Result.Insert("Repeated", New Array);
	Result.Insert("ManifestErrors", New Array);
	Result.Insert("BlankScans", 0);

	Expected = IndexManifest(Manifest, Result);
	Seen = IndexScans(Scans, Expected, Result);
	For Each UnitKey In Manifest Do
		If Expected.Get(UnitKey) <> Undefined And Seen.Get(UnitKey) = Undefined Then
			Result.Missing.Add(UnitKey);
			Expected.Delete(UnitKey);
		EndIf;
	EndDo;
	Result.Insert("Complete", Result.Matched.Count() > 0 And Result.Missing.Count() = 0
		And Result.Unexpected.Count() = 0 And Result.Repeated.Count() = 0
		And Result.ManifestErrors.Count() = 0 And Result.BlankScans = 0);
	Return Result;

EndFunction

// Returns the number of successful checks. Raises on the first failure.
//
// Returns:
//  Number - count of passed checks.
Function RunTests() Export

	Manifest = StrSplit("A1,B2", ",");
	Report = MatchReceipt(Manifest, StrSplit("B2,A1", ","));
	CheckResult(Report.Complete And Report.Matched.Count() = 2, "Order must not matter");
	Report = MatchReceipt(Manifest, StrSplit("B2,B2,X3", ","));
	CheckResult(Not Report.Complete And Report.Missing[0] = "A1", "Expected missing unit");
	CheckResult(Report.Repeated[0] = "B2" And Report.Matched.Count() = 1, "Duplicate counted twice");
	CheckResult(Report.Unexpected[0] = "X3", "Extra unit must be listed");
	Report = MatchReceipt(StrSplit("A1,A1", ","), New Array);
	CheckResult(Report.ManifestErrors.Count() = 1 And Report.Missing.Count() = 1, "Duplicate manifest");
	Scans = StrSplit("A1,B2", ",");
	Scans.Add("");
	Report = MatchReceipt(Manifest, Scans);
	CheckResult(Not Report.Complete And Report.BlankScans = 1, "Blank scan must block completion");
	CheckResult(Not MatchReceipt(New Array, New Array).Complete, "Empty receipt must be incomplete");
	Return 7;

EndFunction

#EndRegion

#Region Private

Function IndexScans(Scans, Expected, Result)

	Seen = New Map;
	For Each UnitKey In Scans Do
		If IsBlankString(UnitKey) Then
			Result.BlankScans = Result.BlankScans + 1;
			Continue;
		EndIf;
		If Seen.Get(UnitKey) <> Undefined Then
			Result.Repeated.Add(UnitKey);
			Continue;
		EndIf;
		Seen.Insert(UnitKey, True);
		If Expected.Get(UnitKey) = Undefined Then
			Result.Unexpected.Add(UnitKey);
		Else
			Result.Matched.Add(UnitKey);
		EndIf;
	EndDo;
	Return Seen;

EndFunction

Function IndexManifest(Manifest, Result)

	Expected = New Map;
	For Each UnitKey In Manifest Do
		If IsBlankString(UnitKey) Or Expected.Get(UnitKey) <> Undefined Then
			Result.ManifestErrors.Add(UnitKey);
		Else
			Expected.Insert(UnitKey, True);
		EndIf;
	EndDo;
	Return Expected;

EndFunction

Procedure CheckResult(Condition, FailureMessage)

	If Not Condition Then
		Raise FailureMessage;
	EndIf;

EndProcedure

#EndRegion
