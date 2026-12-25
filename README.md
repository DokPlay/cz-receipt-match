[Русская версия](README.ru.md)

# Marked Goods Receipt Check

Compare serialized shipment units with warehouse scans and report shortages, extras, repeats and manifest errors in 1C:Enterprise.

```mermaid
flowchart TD
    A["Manifest and scans"] --> B["Compare unique units"]
    B --> C{"Exact nonempty match?"}
    C -->|Yes| D["Complete receipt"]
    C -->|No| E["List discrepancies"]
    classDef source fill:#e0f2fe,stroke:#0284c7,color:#0c4a6e
    classDef decision fill:#fef3c7,stroke:#d97706,color:#78350f
    classDef outcome fill:#dcfce7,stroke:#16a34a,color:#14532d
    class A,B source
    class C decision
    class D,E outcome
```

## Server-side example

Supply two arrays of normalized, nonblank unit identifiers. The first occurrence of a scan is matched or flagged as unexpected. Each later occurrence goes to `Repeated`. Blank scans increment `BlankScans`. Blank or repeated manifest entries go to `ManifestErrors`. A receipt is complete only if the manifest is nonempty and every unit matches exactly once without errors.

```bsl
Manifest = StrSplit("A1,B2", ",");
Scans = StrSplit("B2,B2,X3", ",");
Report = CZReceiptMatch.MatchReceipt(Manifest, Scans);
```

**Expected result** — `Complete = False`, `Matched = ["B2"]`, `Missing = ["A1"]`, `Repeated = ["B2"]`, `Unexpected = ["X3"]`.

## Run in 1C:Enterprise 8.3.27.1989

1. Create an empty sandbox infobase without a standard configuration. In Designer, add a common module named `CZReceiptMatch`.
2. Enable **Server** and, for the client test entry point, **Server call**. Disable **Global**, client contexts, **External connection**, **Privileged** and return value reuse.
3. Paste [the module source](src/Module.bsl) into the common module. In the managed application module, create the startup event handler (`OnStart`) and insert the following line in its body.

```bsl
Message(String(CZReceiptMatch.RunTests()));
```

4. Update the database configuration and start 1C:Enterprise. A successful run displays **7**. The first failed check raises an exception.

The client entry point is only for this test setup. Disable **Server call** for server-only use.

## Scope

This standalone Chestny ZNAK workflow demo uses fictional data. It makes no external requests or database writes. Short identifiers stand in for units. The function neither parses raw scans nor posts receipt documents.

[MIT License](LICENSE)
