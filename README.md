# Writing Characterization Tests Before Refactoring Legacy Systems (Viết Characterization Test trước khi tái cấu trúc mã kế thừa)

> **Category / Danh mục:** Testing, Debugging & Quality | **Repository:** `vbc-official/tst-legacy-code-characterization` | **License:** MIT

- **EN:** Safely wraps untested legacy code in characterization tests (golden-master / approval tests) to lock down actual current behavior before refactoring or extracting seams.
- **VI:** **Viết Characterization Test trước khi tái cấu trúc mã kế thừa** - Bao bọc an toàn mã nguồn cũ chưa có test bằng characterization test (golden-master/approval) để khóa hành vi hiện tại trước khi tái cấu trúc hoặc tách seam.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Writing Characterization Tests Before Refactoring Legacy Systems** (**Viết Characterization Test trước khi tái cấu trúc mã kế thừa**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Modifying critical legacy modules that have little or no test coverage and unclear documentation.
- Preparing to refactor a monolithic function, God class, or complex conditional tree.
- Ensuring a performance optimization or dependency upgrade preserves exact existing outputs.

**Sample Prompts (EN / VI):**
- *"Use `tst-legacy-code-characterization` to execute Writing Characterization Tests Before Refactoring Legacy Systems for my current project."*
- *"Áp dụng skill `tst-legacy-code-characterization` (Viết Characterization Test trước khi tái cấu trúc mã kế thừa) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Writing Characterization Tests Before Refactoring Legacy Systems."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Characterization tests document what the code actually does today, not what you wish it did.
- Never fix or alter legacy behavior during the characterization phase; record quirks explicitly.
- Introduce minimal, safe seams (dependency injection, parameterize method, extract-and-override) only where needed to run tests.
- Use approval/golden-master testing on combinations of inputs to achieve high behavioral coverage quickly.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Legacy Target** | File path, function/class name, and call sites of the legacy component. |
| **Input Matrix** | Representative real-world inputs, feature flags, and boundary combinations. |
| **Side-Effect Seams** | Global singletons, static DB calls, clocks, or file writes that block in-process testing. |
| **Known Quirks** | Suspected bugs or edge behaviors that callers may currently depend on. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Legacy Target": "<File path, function/class name, and call sites o>",
  "Input Matrix": "<Representative real-world inputs, feature flags,>",
  "Side-Effect Seams": "<Global singletons, static DB calls, clocks, or f>",
  "Known Quirks": "<Suspected bugs or edge behaviors that callers ma>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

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

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Preserve-First Rule: Separate 'characterize + refactor' commits from 'behavior change' commits.
- Minimal-Seam Rule: Use automated IDE/AST-safe extractions (Extract Method, Parameterize) when breaking dependencies.
- Coverage Gate: Aim for high branch coverage on the target legacy block before starting structural edits.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Assuming legacy behavior is a bug and 'fixing' it mid-refactor, silently breaking downstream callers that depended on it.
- [!] Rewriting a legacy module from scratch without characterization tests, missing dozens of undocumented edge cases.
- [!] Over-mocking global state in a way that skips executing the real legacy branching logic.

### Verification Checklist
- [ ] Characterization test suite capturing actual current outputs across branches.
- [ ] Documented list of any surprising legacy behaviors observed.
- [ ] Branch coverage report confirming the target legacy code is covered.
- [ ] Safe refactoring completed with all characterization tests passing.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/tst-legacy-code-characterization.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\tst-legacy-code-characterization` (Windows) or `~/.gemini/config/plugins/tst-legacy-code-characterization` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/tst-legacy-code-characterization/` into `.agents/skills/tst-legacy-code-characterization` or `.claude/skills/tst-legacy-code-characterization`.

### Repository Layout / Cấu trúc tệp
```text
tst-legacy-code-characterization/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/tst-legacy-code-characterization/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
