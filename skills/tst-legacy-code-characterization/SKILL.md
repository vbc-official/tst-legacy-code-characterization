---
name: tst-legacy-code-characterization
description: >-
  Use when: Modifying critical legacy modules that have little or no test coverage and unclear documentation. Safely wraps untested legacy code in characterization tests (golden-master / approval tests) to lock down actual current behavior before refactoring or extracting seams. Produces: Characterization test suite capturing actual current outputs across branches. | Kích hoạt khi cần: Viết Characterization Test trước khi tái cấu trúc mã kế thừa - Bao bọc an toàn mã nguồn cũ chưa có test bằng characterization test (golden-master/approval) để khóa hành vi hiện tại trước khi tái cấu trúc hoặc tách seam..
---

# Writing Characterization Tests Before Refactoring Legacy Systems (Viết Characterization Test trước khi tái cấu trúc mã kế thừa)

> **Language Rule / Quy tắc ngôn ngữ:** Respond in the user's language (English or Vietnamese) or bilingually when requested.
> **Category / Danh mục:** Testing, Debugging & Quality | **Repository:** `vbc-official/tst-legacy-code-characterization`
> **VI Summary:** Bao bọc an toàn mã nguồn cũ chưa có test bằng characterization test (golden-master/approval) để khóa hành vi hiện tại trước khi tái cấu trúc hoặc tách seam.

## 1. When to Use / Khi nào kích hoạt
- Modifying critical legacy modules that have little or no test coverage and unclear documentation.
- Preparing to refactor a monolithic function, God class, or complex conditional tree.
- Ensuring a performance optimization or dependency upgrade preserves exact existing outputs.

## 2. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn
- Characterization tests document what the code actually does today, not what you wish it did.
- Never fix or alter legacy behavior during the characterization phase; record quirks explicitly.
- Introduce minimal, safe seams (dependency injection, parameterize method, extract-and-override) only where needed to run tests.
- Use approval/golden-master testing on combinations of inputs to achieve high behavioral coverage quickly.

## 3. Required Inputs / Dữ liệu đầu vào
| Input Field | Requirement & Format |
| :--- | :--- |
| **Legacy Target** | File path, function/class name, and call sites of the legacy component. |
| **Input Matrix** | Representative real-world inputs, feature flags, and boundary combinations. |
| **Side-Effect Seams** | Global singletons, static DB calls, clocks, or file writes that block in-process testing. |
| **Known Quirks** | Suspected bugs or edge behaviors that callers may currently depend on. |

## 4. Step-by-Step Workflow / Quy trình thực hiện
### Step 1: Map Inputs, Outputs, and Hidden Side Effects
  - Inspect the legacy code and its callers to list all inputs, global reads, DB/network calls, and return/mutation outputs.
  - Identify the minimal seam needed to invoke the unit in a test harness without altering logic.

### Step 2: Create a Probe Test to Observe Actual Behavior
  - Write a test calling the legacy code with representative inputs and assert a dummy sentinel value or log the output.
  - Record the actual observed output (including exceptions and side effects) as the golden-master expectation.

### Step 3: Expand to a Combinatorial Input Matrix
  - Cover all branches, null/empty cases, legacy flags, and boundary values across a parameterized matrix.
  - Verify with line/branch coverage that every critical path in the legacy block is exercised.

### Step 4: Flag Accidental Quirks Separately
  - Add clear comments on tests that lock in surprising or buggy legacy behavior (`// Characterization: current prod returns 0 here`).
  - Confirm with stakeholders before changing any characterized behavior in a later PR.

### Step 5: Refactor Safely Behind the Safety Net
  - Perform incremental refactors while keeping all characterization tests green.
  - Replace coarse golden-master tests with focused unit tests once the new modular boundaries are stable.

## 5. Rules, Formulas & Guardrails / Quy tắc kiểm soát
- Preserve-First Rule: Separate 'characterize + refactor' commits from 'behavior change' commits.
- Minimal-Seam Rule: Use automated IDE/AST-safe extractions (Extract Method, Parameterize) when breaking dependencies.
- Coverage Gate: Aim for high branch coverage on the target legacy block before starting structural edits.

## 6. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu
### Common Pitfalls to Avoid
- [!] Assuming legacy behavior is a bug and 'fixing' it mid-refactor, silently breaking downstream callers that depended on it.
- [!] Rewriting a legacy module from scratch without characterization tests, missing dozens of undocumented edge cases.
- [!] Over-mocking global state in a way that skips executing the real legacy branching logic.

### Verification Checklist
- [ ] Characterization test suite capturing actual current outputs across branches.
- [ ] Documented list of any surprising legacy behaviors observed.
- [ ] Branch coverage report confirming the target legacy code is covered.
- [ ] Safe refactoring completed with all characterization tests passing.
