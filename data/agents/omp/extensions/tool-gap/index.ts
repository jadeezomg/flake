/**
 * Tool-gap snippets for omp.
 *
 * Calls between two visible messages are folded into one compact block: the
 * latest four steps (batches from one assistant message) stay detailed on the
 * left, and this gap's calls sit in a history window on the right. A short
 * summary row stands in while the gap is settled.
 *
 * The presenter draws the snippet on the last tool call of each gap. Every
 * other call of that gap is hidden. Ctrl+O still expands the original full
 * tool cards for the whole transcript. `Alt+T` toggles finished snippets and
 * `Alt+Shift+T` toggles full history instead of the right-hand window.
 *
 * Built for the transcript-presenter API; it needs
 * `extensionRenderers.transcriptPresenters: true`.
 */

interface Span {
	t: string;
	s?: string;
}

type Row = Span[];

type CallStatus = "pending" | "running" | "done" | "error" | "cancelled";

interface CallRecord {
	id: string;
	toolName: string;
	args: Record<string, unknown>;
	description: string;
	status: CallStatus;
	order: number;
	path?: string;
	startedAt?: number;
	endedAt?: number;
	durationMs?: number;
	preview?: string;
	detail?: string;
	error?: string;
}

interface StepRecord {
	calls: CallRecord[];
}

interface GapRecord {
	steps: StepRecord[];
	open: boolean;
	nextOrder: number;
}

interface CallEntry {
	gap: GapRecord;
	step: StepRecord;
	call: CallRecord;
}

interface ToolGapContext {
	cwd?: string;
	agent?: { kind?: string };
	ui: { refreshTranscript(ids: readonly string[]): void };
	sessionManager?: { getBranch(): readonly unknown[] };
	setInterval?: (callback: () => void, ms?: number) => unknown;
	setTimeout?: (callback: () => void, ms?: number) => unknown;
}

interface TranscriptBlock {
	type: string;
	id?: string;
	toolName?: string;
}

type PresenterResult =
	| "hidden"
	| { compact: { label?: Span[]; rows?: Row[] } }
	| undefined;

interface ToolGapApi {
	on<E>(
		event: string,
		handler: (event: E, ctx: ToolGapContext) => unknown,
	): void;
	registerTranscriptPresenter(
		presenter: (block: TranscriptBlock) => PresenterResult,
	): unknown;
	registerShortcut(
		chord: string,
		options: { description: string; handler: (ctx: ToolGapContext) => unknown },
	): void;
}

interface RightPane {
	heading: Row;
	body: Row[];
	status: Row;
	overflow: boolean;
	scrollFrom: number;
	scrollTo: number;
	thumbRows: number;
}

// ────────────────────────────────────────────────────────── text & spans

function isRecord(value: unknown): value is Record<string, unknown> {
	return typeof value === "object" && value !== null && !Array.isArray(value);
}

function asString(value: unknown): string | undefined {
	return typeof value === "string" ? value : undefined;
}

function asNumber(value: unknown): number | undefined {
	return typeof value === "number" && Number.isFinite(value)
		? value
		: undefined;
}

function firstNonEmpty(value: unknown): string | undefined {
	if (typeof value === "string") {
		const clean = cleanLine(value);
		if (clean) return clean;
	}
	return undefined;
}

function firstNonEmptyLine(text: string): string | undefined {
	for (const line of text.split("\n")) {
		const clean = cleanLine(line);
		if (clean) return clean;
	}
	return undefined;
}

function lastNonEmptyLine(text: string): string | undefined {
	const lines = text.split("\n");
	for (let i = lines.length - 1; i >= 0; i--) {
		const clean = cleanLine(lines[i] ?? "");
		if (clean) return clean;
	}
	return undefined;
}

function cleanLine(text: string): string {
	let out = "";
	let i = 0;
	while (i < text.length) {
		const code = text.charCodeAt(i);
		if (code === 27) {
			const next = text[i + 1];
			if (next === "[") {
				i += 2;
				while (i < text.length) {
					const c = text.charCodeAt(i++);
					if (c >= 0x40 && c <= 0x7e) break;
				}
				continue;
			}
			if (next === "]") {
				i += 2;
				while (i < text.length) {
					const c = text.charCodeAt(i);
					if (c === 7) {
						i++;
						break;
					}
					if (c === 27 && text[i + 1] === "\\") {
						i += 2;
						break;
					}
					i++;
				}
				continue;
			}
			i += 2;
			continue;
		}
		if (code < 0x20 || code === 0x7f) {
			out += " ";
			i++;
			continue;
		}
		out += text[i];
		i++;
	}
	return out.replace(/\s+/g, " ").trim();
}

function clip(text: string, maxWidth: number): string {
	if (maxWidth <= 0) return "";
	if (textWidth(text) <= maxWidth) return text;
	if (maxWidth === 1) return "…";
	let out = "";
	let used = 0;
	for (const ch of text) {
		const w = charWidth(ch.codePointAt(0) ?? 0);
		if (used + w > maxWidth - 1) break;
		out += ch;
		used += w;
	}
	return `${out}…`;
}

function charWidth(cp: number): number {
	if (cp === 0 || cp < 32 || (cp >= 0x7f && cp < 0xa0)) return 0;
	if (cp >= 0x300 && cp <= 0x36f) return 0;
	if (
		(cp >= 0x1100 && cp <= 0x115f) ||
		(cp >= 0x2e80 && cp <= 0xa4cf && cp !== 0x303f) ||
		(cp >= 0xac00 && cp <= 0xd7a3) ||
		(cp >= 0xf900 && cp <= 0xfaff) ||
		(cp >= 0xfe10 && cp <= 0xfe19) ||
		(cp >= 0xfe30 && cp <= 0xfe6f) ||
		(cp >= 0xff00 && cp <= 0xff60) ||
		(cp >= 0xffe0 && cp <= 0xffe6) ||
		(cp >= 0x1f300 && cp <= 0x1f64f) ||
		(cp >= 0x1f900 && cp <= 0x1f9ff) ||
		(cp >= 0x20000 && cp <= 0x3fffd)
	)
		return 2;
	return 1;
}

function textWidth(text: string): number {
	let width = 0;
	for (const ch of text) width += charWidth(ch.codePointAt(0) ?? 0);
	return width;
}

function spansWidth(spans: readonly Span[]): number {
	let width = 0;
	for (const span of spans) width += textWidth(span.t);
	return width;
}

function span(text: string, style?: string): Span {
	return style ? { t: text, s: style } : { t: text };
}

function truncateSpans(spans: readonly Span[], maxWidth: number): Span[] {
	if (maxWidth <= 0) return [];
	if (spansWidth(spans) <= maxWidth) return spans.map((s) => ({ ...s }));
	const out: Span[] = [];
	let used = 0;
	let lastStyle: string | undefined;
	outer: for (const src of spans) {
		let piece = "";
		for (const ch of src.t) {
			const w = charWidth(ch.codePointAt(0) ?? 0);
			if (used + w > maxWidth - 1) {
				if (piece) out.push(span(piece, src.s));
				out.push(span("…", src.s ?? lastStyle));
				break outer;
			}
			piece += ch;
			used += w;
		}
		if (piece) {
			out.push(span(piece, src.s));
			lastStyle = src.s;
		}
	}
	if (!out.length) return [span("…")];
	return out;
}

function fitSpans(
	spans: readonly Span[],
	width: number,
	align: "left" | "right" = "left",
): Span[] {
	if (width <= 0) return [];
	const cut = truncateSpans(spans, width);
	const pad = width - spansWidth(cut);
	if (pad <= 0) return cut;
	const blanks = span(" ".repeat(pad));
	return align === "right" ? [blanks, ...cut] : [...cut, blanks];
}

function withRight(
	left: readonly Span[],
	right: readonly Span[] | undefined,
	width: number,
): Row {
	if (!right?.length) return fitSpans(left, width);
	const rightW = spansWidth(right);
	if (rightW >= width - 1) {
		return fitSpans(right, width, "right");
	}
	const leftW = width - rightW - 1;
	return [...fitSpans(left, leftW), span(" "), ...right];
}

function hairline(width: number): Row {
	return [span("─".repeat(Math.max(0, width)), "dim")];
}

// ────────────────────────────────────────────────────────── formatting

function formatDuration(ms: number | undefined): string | undefined {
	if (ms === undefined || !Number.isFinite(ms)) return undefined;
	const clamped = Math.max(0, ms);
	if (clamped < 100) return "<0.1s";
	if (clamped < 1000) return `${(clamped / 1000).toFixed(1)}s`;
	const seconds = clamped / 1000;
	if (seconds < 10) return `${seconds.toFixed(1)}s`;
	if (seconds < 60) return `${Math.round(seconds)}s`;
	const mins = Math.floor(seconds / 60);
	const secs = Math.round(seconds % 60);
	if (mins < 60) return `${mins}m ${String(secs).padStart(2, "0")}s`;
	const hours = Math.floor(mins / 60);
	return `${hours}h ${String(mins % 60).padStart(2, "0")}m`;
}

function formatElapsed(
	startedAt: number | undefined,
	endedAt: number | undefined,
	active: boolean,
): string | undefined {
	if (startedAt === undefined) return undefined;
	const end = active ? Date.now() : endedAt;
	if (end === undefined) return undefined;
	return formatDuration(end - startedAt);
}

function plural(n: number, word: string): string {
	return `${n} ${word}${n === 1 ? "" : "s"}`;
}

function describeTool(toolName: string): string {
	if (toolName.startsWith("mcp__")) return "mcp";
	const aliases: Record<string, string> = {
		web_search: "web",
		ast_grep: "astg",
		github: "gh",
		apply_patch: "patch",
		context_notes: "note",
		checkpoint: "chk",
	};
	return (
		aliases[toolName] ??
		(toolName.length > 5 ? `${toolName.slice(0, 4)}…` : toolName)
	);
}

const TOOL_COLUMN = 5;
const DETAIL_INDENT = `  ${" ".repeat(1 + 1 + TOOL_COLUMN + 1)}`;

function toolCell(toolName: string): Span {
	return span(describeTool(toolName).padEnd(TOOL_COLUMN), "accent");
}

function statusGlyph(call: CallRecord): Span {
	switch (call.status) {
		case "running":
			return span("●", "warning");
		case "pending":
			return span("○", "muted");
		case "done":
			return span("✓", "success");
		case "error":
			return span("✗", "error");
		default:
			return span("×", "muted");
	}
}

function callDuration(
	call: CallRecord,
): { text: string; style?: string } | undefined {
	if (call.status === "running" || call.status === "pending") {
		const text = formatElapsed(call.startedAt, undefined, true);
		return text
			? { text, style: call.status === "running" ? "warning" : "muted" }
			: undefined;
	}
	const text = formatDuration(call.durationMs);
	if (!text) return undefined;
	return { text, style: call.status === "error" ? "error" : "muted" };
}

function shortPath(path: string | undefined, cwd: string | undefined): string {
	if (!path) return "";
	let value = path;
	if (cwd && value.startsWith(`${cwd}/`)) value = value.slice(cwd.length + 1);
	const home = typeof process !== "undefined" ? process.env.HOME : undefined;
	if (home && value.startsWith(`${home}/`))
		value = `~/${value.slice(home.length + 1)}`;
	return value;
}

function normalizePath(path: string, cwd: string | undefined): string {
	if (!path) return "";
	if (path.startsWith("/")) return path;
	if (cwd) return `${cwd.replace(/\/$/, "")}/${path.replace(/^\.\//, "")}`;
	return path;
}

// ────────────────────────────────────────────────────────── event helpers

function pathFromArgs(args: Record<string, unknown>): string | undefined {
	for (const key of ["path", "file_path", "notebook_path"]) {
		const value = firstNonEmpty(args[key]);
		if (value) return value;
	}
	return undefined;
}

function targetFromArgs(
	toolName: string,
	args: Record<string, unknown>,
): string | undefined {
	for (const key of [
		"command",
		"path",
		"file_path",
		"notebook_path",
		"pattern",
		"query",
		"url",
		"prompt",
	]) {
		const value = firstNonEmpty(args[key]);
		if (value) return value;
	}
	if (toolName === "eval") {
		return firstNonEmpty(args.code);
	}
	return undefined;
}

function findIntent(
	raw: Record<string, unknown>,
	args: Record<string, unknown>,
): string | undefined {
	for (const value of [
		raw.intent,
		args.i,
		args.intent,
		args.description,
		args.title,
	]) {
		const text = firstNonEmpty(value);
		if (text) return text;
	}
	return undefined;
}

function descriptionFor(
	toolName: string,
	intent: string | undefined,
	args: Record<string, unknown>,
): string {
	if (intent) return intent;
	const target = targetFromArgs(toolName, args);
	if (target) return clip(target, 64);
	return toolName;
}

function textFrom(value: unknown): string {
	if (typeof value === "string") return value;
	if (Array.isArray(value)) {
		return value
			.map((part) => {
				if (typeof part === "string") return part;
				if (
					isRecord(part) &&
					part.type === "text" &&
					typeof part.text === "string"
				)
					return part.text;
				return "";
			})
			.join("\n");
	}
	if (isRecord(value)) {
		if (value.type === "text" && typeof value.text === "string")
			return value.text;
		if ("content" in value) return textFrom(value.content);
		if (typeof value.text === "string") return value.text;
	}
	return "";
}

function resultParts(value: unknown): { text: string; details: unknown } {
	if (isRecord(value)) {
		if ("content" in value)
			return { text: textFrom(value.content), details: value.details };
		if ("text" in value)
			return { text: textFrom(value), details: value.details };
	}
	return { text: textFrom(value), details: undefined };
}

function detailsRecord(details: unknown): Record<string, unknown> | undefined {
	return isRecord(details) ? details : undefined;
}

function buildDetail(
	call: CallRecord,
	text: string,
	details: unknown,
	cwd: string | undefined,
): string | undefined {
	const d = detailsRecord(details);
	const tool = call.toolName;
	const args = call.args;
	const rawPath =
		firstNonEmpty(d?.resolvedPath) ??
		firstNonEmpty(d?.path) ??
		firstNonEmpty(args.path) ??
		firstNonEmpty(args.file_path) ??
		firstNonEmpty(args.notebook_path);
	const displayPath = shortPath(rawPath, cwd);

	switch (tool) {
		case "edit":
		case "write":
		case "apply_patch": {
			const parts: string[] = [];
			if (displayPath) parts.push(displayPath);
			const diff = asString(d?.diff) ?? "";
			let added = 0;
			let removed = 0;
			if (diff) {
				for (const line of diff.split("\n")) {
					if (/^\s*\+\s*\d+\|/.test(line)) added++;
					else if (/^\s*-\s*\d+\|/.test(line)) removed++;
				}
			}
			if (added || removed) parts.push(`+${added} −${removed}`);
			else if (tool === "write" && typeof args.content === "string") {
				const lines = args.content.split("\n").length;
				parts.push(`+${lines} line${lines === 1 ? "" : "s"}`);
			}
			if (parts.length) return parts.join(" · ");
			break;
		}
		case "read": {
			const total =
				asNumber(d?.totalLines) ?? (text ? text.split("\n").length : undefined);
			const parts: string[] = [];
			if (displayPath) parts.push(displayPath);
			if (total !== undefined) parts.push(`${plural(total, "line")}`);
			if (parts.length) return parts.join(" · ");
			break;
		}
		case "grep": {
			const matches = asNumber(d?.matchCount);
			const files = asNumber(d?.fileCount);
			if (matches !== undefined) {
				return `${matches} ${matches === 1 ? "match" : "matches"}${files !== undefined ? ` in ${plural(files, "file")}` : ""}`;
			}
			const pattern = firstNonEmpty(args.pattern);
			if (pattern) return clip(pattern, 64);
			break;
		}
		case "glob":
		case "find": {
			const count = asNumber(d?.fileCount) ?? asNumber(d?.matchCount);
			if (count !== undefined) return plural(count, "file");
			const target = firstNonEmpty(args.query) ?? firstNonEmpty(args.pattern);
			if (target) return clip(target, 64);
			break;
		}
		case "bash": {
			const line = firstNonEmptyLine(text);
			if (line) return clip(line, 78);
			break;
		}
		case "eval": {
			const languages = Array.isArray(d?.languages)
				? d.languages.filter((v): v is string => typeof v === "string")
				: [];
			const line = firstNonEmptyLine(text);
			const parts: string[] = [];
			if (languages.length) parts.push(languages.slice(0, 2).join("+"));
			if (line) parts.push(clip(line, 70));
			if (parts.length) return parts.join(" · ");
			break;
		}
		default: {
			const target =
				displayPath ??
				firstNonEmpty(args.pattern) ??
				firstNonEmpty(args.query) ??
				firstNonEmpty(args.url) ??
				firstNonEmptyLine(text);
			if (target) return clip(target, 78);
		}
	}
	return undefined;
}

// ────────────────────────────────────────────────────────── extension

export default function toolGapExtension(pi: ToolGapApi) {
	const gaps: GapRecord[] = [];
	const callIndex = new Map<string, CallEntry>();
	const boundaryHandled = new Set<number>();
	const streamSlots = new Map<number, Map<string, CallEntry>>();
	let current: GapRecord | undefined;
	let currentCwd: string | undefined;

	let snippetsExpanded = false;
	let historyExpanded = false;

	let refreshScheduled = false;
	let refreshCtx: ToolGapContext | undefined;
	const pendingRefresh = new Set<string>();

	function isMain(ctx: ToolGapContext | undefined): boolean {
		const kind = ctx?.agent?.kind;
		return kind === undefined || kind === "main";
	}

	function scheduleRefresh(
		ids: Iterable<string | undefined>,
		ctx: ToolGapContext,
	): void {
		if (!isMain(ctx)) return;
		for (const id of ids) {
			if (id) pendingRefresh.add(id);
		}
		if (!pendingRefresh.size) return;
		refreshCtx = ctx;
		if (refreshScheduled) return;
		refreshScheduled = true;
		const flush = (): void => {
			refreshScheduled = false;
			const idsToRefresh = [...pendingRefresh];
			pendingRefresh.clear();
			const target = refreshCtx;
			if (!target || !idsToRefresh.length) return;
			try {
				target.ui.refreshTranscript(idsToRefresh);
			} catch {
				// A closed session can reject transcript refreshes.
			}
		};
		if (typeof ctx.setTimeout === "function") {
			ctx.setTimeout(flush, 0);
		} else {
			queueMicrotask(flush);
		}
	}

	function allCallCount(gap: GapRecord): number {
		let count = 0;
		for (const step of gap.steps) count += step.calls.length;
		return count;
	}

	function pickRepresentative(gap: GapRecord): string | undefined {
		let fallback: string | undefined;
		for (let si = gap.steps.length - 1; si >= 0; si--) {
			const step = gap.steps[si];
			if (!step) continue;
			for (let ci = step.calls.length - 1; ci >= 0; ci--) {
				const call = step.calls[ci];
				if (!call) continue;
				if (!fallback) fallback = call.id;
				if (call.toolName !== "read") return call.id;
			}
		}
		return fallback;
	}

	function gapRunning(gap: GapRecord): boolean {
		return gap.steps.some((step) =>
			step.calls.some((call) => call.status === "running"),
		);
	}

	function gapActive(gap: GapRecord): boolean {
		return gap.open || gapRunning(gap);
	}

	function startGap(_ts: number): GapRecord {
		const gap: GapRecord = { steps: [], open: true, nextOrder: 0 };
		gaps.push(gap);
		current = gap;
		return gap;
	}

	function closeCurrent(): GapRecord | undefined {
		const closed = current;
		if (!closed) return undefined;
		closed.open = false;
		current = undefined;
		return closed;
	}

	function resetState(): void {
		gaps.length = 0;
		callIndex.clear();
		boundaryHandled.clear();
		streamSlots.clear();
		current = undefined;
		pendingRefresh.clear();
	}

	function createCall(
		id: string,
		toolName: string,
		args: Record<string, unknown>,
		intent: string | undefined,
		startedAt: number | undefined,
	): CallRecord {
		const call: CallRecord = {
			id,
			toolName,
			args,
			description: descriptionFor(toolName, intent, args),
			status: "pending",
			order: 0,
			startedAt,
			path: pathFromArgs(args),
		};
		return call;
	}

	function addCallToGap(
		gap: GapRecord,
		step: StepRecord,
		call: CallRecord,
	): void {
		call.order = ++gap.nextOrder;
		step.calls.push(call);
		callIndex.set(call.id, { gap, step, call });
	}

	function ensureCallFromStart(
		id: string,
		toolName: string,
		args: unknown,
		intent: string | undefined,
		now: number,
	): { entry: CallEntry; oldRep?: string; newRep?: string } {
		const oldRep = current ? pickRepresentative(current) : undefined;
		const existing = callIndex.get(id);
		if (existing) {
			existing.call.toolName = toolName;
			if (isRecord(args)) existing.call.args = args;
			const text =
				firstNonEmpty(intent) ?? findIntent({}, isRecord(args) ? args : {});
			existing.call.description = descriptionFor(
				toolName,
				text,
				existing.call.args,
			);
			existing.call.path =
				existing.call.path ?? pathFromArgs(existing.call.args);
			existing.call.status = "running";
			existing.call.startedAt = now;
			const newRep = pickRepresentative(existing.gap);
			return { entry: existing, oldRep: newRep, newRep };
		}
		const gap = current ?? startGap(now);
		const step: StepRecord = { calls: [] };
		gap.steps.push(step);
		const callArgs = isRecord(args) ? args : {};
		const call = createCall(id, toolName, callArgs, intent, now);
		call.status = "running";
		addCallToGap(gap, step, call);
		const newRep = pickRepresentative(gap);
		return { entry: { gap, step, call }, oldRep, newRep };
	}

	function processAssistantMessage(
		message: Record<string, unknown>,
		ctx: ToolGapContext,
		live: boolean,
		final = false,
	): void {
		const messageKey = asNumber(message.timestamp);
		const ts = messageKey ?? Date.now();
		const content = Array.isArray(message.content) ? message.content : [];
		const refreshIds = new Set<string | undefined>();
		const oldOpenGap = current;
		const oldRep = oldOpenGap ? pickRepresentative(oldOpenGap) : undefined;
		let step: StepRecord | undefined;
		let changed = false;
		let slots: Map<string, CallEntry> | undefined;
		if (live && messageKey !== undefined) {
			slots = streamSlots.get(messageKey);
			if (!slots) {
				slots = new Map();
				streamSlots.set(messageKey, slots);
			}
		}

		for (let index = 0; index < content.length; index++) {
			const raw = content[index];
			if (!isRecord(raw)) continue;
			if (
				raw.type === "text" &&
				typeof raw.text === "string" &&
				raw.text.trim()
			) {
				if (
					!live ||
					messageKey === undefined ||
					!boundaryHandled.has(messageKey)
				) {
					const closed = closeCurrent();
					if (closed) {
						refreshIds.add(pickRepresentative(closed));
						changed = true;
					}
					if (live && messageKey !== undefined) boundaryHandled.add(messageKey);
				}
				step = undefined;
				continue;
			}
			if (raw.type !== "toolCall") continue;
			const id = asString(raw.id);
			if (!id) continue;
			const args = isRecord(raw.arguments) ? raw.arguments : {};
			const toolName = asString(raw.name) ?? "tool";
			const intent = findIntent(raw, args);
			const slotKey = String(index);
			let entry = callIndex.get(id);
			if (!entry && slots) {
				const held = slots.get(slotKey);
				if (held) {
					if (held.call.id !== id) {
						const oldId = held.call.id;
						callIndex.delete(oldId);
						held.call.id = id;
						callIndex.set(id, held);
						refreshIds.add(oldId);
						changed = true;
					}
					entry = held;
				}
			}
			if (entry) {
				step = entry.step;
				if (slots && !slots.has(slotKey)) slots.set(slotKey, entry);
				entry.call.toolName = toolName;
				if (isRecord(raw.arguments)) entry.call.args = args;
				entry.call.path = entry.call.path ?? pathFromArgs(args);
				const description = descriptionFor(toolName, intent, args);
				if (description !== entry.call.description) {
					entry.call.description = description;
					changed = true;
					refreshIds.add(pickRepresentative(entry.gap));
				}
				continue;
			}
			if (!current) startGap(ts);
			if (!step) {
				step = { calls: [] };
				current.steps.push(step);
			}
			const call = createCall(
				id,
				toolName,
				args,
				intent,
				live ? undefined : ts,
			);
			const created: CallEntry = { gap: current, step, call };
			addCallToGap(current, step, call);
			if (slots) slots.set(slotKey, created);
			refreshIds.add(id);
			refreshIds.add(pickRepresentative(current));
			changed = true;
		}

		if (oldRep) refreshIds.add(oldRep);
		if (current) refreshIds.add(pickRepresentative(current));
		if (live && (changed || final) && refreshIds.size)
			scheduleRefresh(refreshIds, ctx);
		if (live && final && messageKey !== undefined) {
			boundaryHandled.delete(messageKey);
			streamSlots.delete(messageKey);
		}
	}

	function applyResult(
		toolCallId: string,
		isError: boolean,
		text: string,
		details: unknown,
		endTime: number,
		forceEnd: boolean,
		ctx: ToolGapContext,
	): CallEntry | undefined {
		const entry = callIndex.get(toolCallId);
		if (!entry) return undefined;
		const call = entry.call;
		call.status = isError ? "error" : "done";
		if (forceEnd || call.endedAt === undefined) {
			call.endedAt = endTime;
			if (call.startedAt !== undefined) {
				call.durationMs = Math.max(0, endTime - call.startedAt);
			}
		}
		if (
			call.durationMs === undefined &&
			call.startedAt !== undefined &&
			call.endedAt !== undefined
		) {
			call.durationMs = Math.max(0, call.endedAt - call.startedAt);
		}
		if (isError) {
			call.error = clip(firstNonEmptyLine(text) ?? "failed", 80);
		}
		call.preview = undefined;
		const detail = buildDetail(call, text, details, currentCwd);
		if (detail) call.detail = detail;
		const d = detailsRecord(details);
		const resultPath = firstNonEmpty(d?.resolvedPath) ?? firstNonEmpty(d?.path);
		if (resultPath) call.path = resultPath;
		const rep = pickRepresentative(entry.gap);
		scheduleRefresh([rep, toolCallId], ctx);
		return entry;
	}

	function processMessage(
		rawMessage: unknown,
		ctx: ToolGapContext,
		live: boolean,
		final = false,
	): void {
		if (!isRecord(rawMessage)) return;
		const role = asString(rawMessage.role);
		if (role === "user") {
			const closed = closeCurrent();
			if (live && closed) scheduleRefresh([pickRepresentative(closed)], ctx);
			return;
		}
		if (role === "assistant") {
			processAssistantMessage(rawMessage, ctx, live, final);
			return;
		}
		if (role === "toolResult") {
			const id = asString(rawMessage.toolCallId);
			if (!id) return;
			const text = textFrom(rawMessage.content);
			const end = asNumber(rawMessage.timestamp) ?? Date.now();
			applyResult(
				id,
				rawMessage.isError === true,
				text,
				rawMessage.details,
				end,
				false,
				ctx,
			);
			return;
		}
		if (
			role === "custom" ||
			role === "hookMessage" ||
			role === "bashExecution" ||
			role === "pythonExecution"
		) {
			if (rawMessage.display === false) return;
			const closed = closeCurrent();
			if (live && closed) scheduleRefresh([pickRepresentative(closed)], ctx);
			return;
		}
	}

	function rebuildFromBranch(ctx: ToolGapContext): void {
		resetState();
		if (ctx.cwd) currentCwd = ctx.cwd;
		const branch = ctx.sessionManager?.getBranch() ?? [];
		for (const rawEntry of branch) {
			if (!isRecord(rawEntry)) continue;
			const type = asString(rawEntry.type);
			if (type === "message" && isRecord(rawEntry.message)) {
				processMessage(rawEntry.message, ctx, false);
				continue;
			}
			if (type === "custom_message") {
				if (rawEntry.display !== false) closeCurrent();
				continue;
			}
			if (type === "compaction" || type === "branch_summary") {
				closeCurrent();
			}
		}
		closeCurrent();
		for (const entry of callIndex.values()) {
			if (entry.call.status === "pending" || entry.call.status === "running") {
				entry.call.status = "cancelled";
			}
		}
		// Stale open flag on every gap: only a live run may keep one open.
		for (const gap of gaps) gap.open = false;
	}

	function refreshAll(ctx: ToolGapContext): void {
		const ids: string[] = [];
		for (const gap of gaps) {
			const rep = pickRepresentative(gap);
			if (rep) ids.push(rep);
		}
		if (!ids.length) return;
		try {
			ctx.ui.refreshTranscript(ids);
		} catch {
			// no interactive transcript
		}
	}

	// A lightweight clock keeps running durations ticking and notices terminal
	// width changes, since presenter answers are keyed by the layout width.
	let clockStarted = false;
	let lastColumns: number | undefined;
	function ensureClock(ctx: ToolGapContext): void {
		if (clockStarted || typeof ctx.setInterval !== "function") return;
		clockStarted = true;
		lastColumns = terminalColumns();
		ctx.setInterval(() => {
			const columns = terminalColumns();
			const widthChanged = lastColumns !== undefined && columns !== lastColumns;
			lastColumns = columns;
			const ids = new Set<string>();
			for (const gap of gaps) {
				if (widthChanged || gapRunning(gap)) {
					const rep = pickRepresentative(gap);
					if (rep) ids.add(rep);
				}
			}
			if (!ids.size || !refreshCtx) return;
			try {
				refreshCtx.ui.refreshTranscript([...ids]);
			} catch {
				// ignore closed transcript
			}
		}, 500);
	}

	pi.on("session_start", (_event, ctx) => {
		if (!isMain(ctx)) return;
		refreshCtx = ctx;
		if (ctx.cwd) currentCwd = ctx.cwd;
		rebuildFromBranch(ctx);
		ensureClock(ctx);
	});

	for (const name of [
		"session_switch",
		"session_branch",
		"session_tree",
		"session_compact",
	]) {
		pi.on(name, (_event, ctx) => {
			if (!isMain(ctx)) return;
			refreshCtx = ctx;
			if (ctx.cwd) currentCwd = ctx.cwd;
			rebuildFromBranch(ctx);
		});
	}

	pi.on("message_update", (event: { message?: unknown }, ctx) => {
		if (!isMain(ctx)) return;
		const message = event.message;
		if (!isRecord(message) || asString(message.role) !== "assistant") return;
		refreshCtx = ctx;
		if (ctx.cwd) currentCwd = ctx.cwd;
		processAssistantMessage(message, ctx, true, false);
	});

	pi.on("message_end", (event: { message?: unknown }, ctx) => {
		if (!isMain(ctx)) return;
		refreshCtx = ctx;
		if (ctx.cwd) currentCwd = ctx.cwd;
		processMessage(event.message, ctx, true, true);
	});

	pi.on(
		"tool_execution_start",
		(
			event: {
				toolCallId?: unknown;
				toolName?: unknown;
				args?: unknown;
				intent?: unknown;
			},
			ctx,
		) => {
			if (!isMain(ctx)) return;
			refreshCtx = ctx;
			const id = asString(event.toolCallId);
			if (!id) return;
			if (ctx.cwd) currentCwd = ctx.cwd;
			const { entry, oldRep, newRep } = ensureCallFromStart(
				id,
				asString(event.toolName) ?? "tool",
				event.args,
				asString(event.intent),
				Date.now(),
			);
			scheduleRefresh(
				[entry.call.id, oldRep, newRep, pickRepresentative(entry.gap)],
				ctx,
			);
			ensureClock(ctx);
		},
	);

	let lastPreviewRefresh = 0;
	pi.on(
		"tool_execution_update",
		(event: { toolCallId?: unknown; partialResult?: unknown }, ctx) => {
			if (!isMain(ctx)) return;
			const id = asString(event.toolCallId);
			if (!id) return;
			const entry = callIndex.get(id);
			if (!entry) return;
			const text = textFrom(event.partialResult);
			const line = lastNonEmptyLine(text);
			if (!line) return;
			const preview = clip(line, 76);
			if (entry.call.preview === preview) return;
			entry.call.preview = preview;
			const now = Date.now();
			if (now - lastPreviewRefresh < 120) return;
			lastPreviewRefresh = now;
			scheduleRefresh([pickRepresentative(entry.gap)], ctx);
		},
	);

	pi.on(
		"tool_execution_end",
		(
			event: { toolCallId?: unknown; result?: unknown; isError?: unknown },
			ctx,
		) => {
			if (!isMain(ctx)) return;
			const id = asString(event.toolCallId);
			if (!id) return;
			const entry = callIndex.get(id);
			if (!entry) return;
			const parts = resultParts(event.result);
			applyResult(
				id,
				event.isError === true,
				parts.text,
				parts.details,
				Date.now(),
				true,
				ctx,
			);
		},
	);

	pi.on("agent_end", (event: { willContinue?: unknown }, ctx) => {
		if (!isMain(ctx)) return;
		if (event.willContinue === true) return;
		const closed = closeCurrent();
		let changed = false;
		for (const gap of gaps) {
			for (const step of gap.steps) {
				for (const call of step.calls) {
					if (call.status === "running" || call.status === "pending") {
						call.status = "cancelled";
						call.preview = undefined;
						call.endedAt = call.endedAt ?? Date.now();
						if (call.startedAt !== undefined) {
							call.durationMs = Math.max(0, call.endedAt - call.startedAt);
						}
						changed = true;
					}
				}
			}
		}
		if (closed || changed) {
			const ids: string[] = [];
			for (const gap of gaps) {
				const rep = pickRepresentative(gap);
				if (rep) ids.push(rep);
			}
			if (ids.length) scheduleRefresh(ids, ctx);
		}
	});

	pi.registerShortcut("alt+t", {
		description: "Toggle expanded tool-gap snippets",
		handler: (ctx: ToolGapContext) => {
			snippetsExpanded = !snippetsExpanded;
			refreshAll(ctx);
		},
	});

	pi.registerShortcut("alt+shift+t", {
		description: "Toggle full history in tool-gap snippets",
		handler: (ctx: ToolGapContext) => {
			historyExpanded = !historyExpanded;
			refreshAll(ctx);
		},
	});

	// ────────────────────────────────────────────────────── presenter

	pi.registerTranscriptPresenter((block: TranscriptBlock): PresenterResult => {
		if (block.type !== "toolCall") return undefined;
		const id = block.id;
		if (!id) return undefined;
		const entry = callIndex.get(id);
		if (!entry) return undefined;
		const gap = entry.gap;
		const rep = pickRepresentative(gap);
		if (rep !== id) return "hidden";
		const expanded = gapActive(gap) || snippetsExpanded;
		const label = summaryLabel(gap, expanded);
		if (!expanded) {
			return { compact: { label } };
		}
		const columns = terminalColumns();
		return { compact: { label, rows: buildSnippetRows(gap, columns) } };
	});

	// ────────────────────────────────────────────────────── drawing

	function summaryLabel(gap: GapRecord, expanded: boolean): Span[] {
		const totalCalls = allCallCount(gap);
		const steps = gap.steps.length;
		const files = writtenFiles(gap).size;
		const errors = errorCount(gap);
		const spans: Span[] = [span(plural(totalCalls, "call"), "strong")];
		spans.push(span(" · ", "dim"), span(plural(steps, "step")));
		const startedAt = gapStart(gap);
		const endedAt = gapEnd(gap);
		const duration = formatElapsed(startedAt, endedAt, gapActive(gap));
		if (duration) spans.push(span(" · ", "dim"), span(duration, "muted"));
		if (files > 0)
			spans.push(span(" · ", "dim"), span(plural(files, "file"), "muted"));
		if (errors > 0)
			spans.push(span(" · ", "dim"), span(plural(errors, "error"), "error"));
		if (!expanded) spans.push(span(" · Alt+T expand", "muted"));
		return spans;
	}

	function gapStart(gap: GapRecord): number | undefined {
		let first: number | undefined;
		for (const step of gap.steps) {
			for (const call of step.calls) {
				if (
					call.startedAt !== undefined &&
					(first === undefined || call.startedAt < first)
				)
					first = call.startedAt;
			}
		}
		return first;
	}

	function gapEnd(gap: GapRecord): number | undefined {
		if (gapRunning(gap)) return Date.now();
		let last: number | undefined;
		for (const step of gap.steps) {
			for (const call of step.calls) {
				if (
					call.endedAt !== undefined &&
					(last === undefined || call.endedAt > last)
				)
					last = call.endedAt;
			}
		}
		return last;
	}

	function errorCount(gap: GapRecord): number {
		let count = 0;
		for (const step of gap.steps) {
			for (const call of step.calls) if (call.status === "error") count++;
		}
		return count;
	}

	function writtenFiles(gap: GapRecord): Set<string> {
		const files = new Set<string>();
		for (const step of gap.steps) {
			for (const call of step.calls) {
				if (
					call.toolName !== "edit" &&
					call.toolName !== "write" &&
					call.toolName !== "apply_patch"
				)
					continue;
				if (call.path) files.add(normalizePath(call.path, currentCwd));
			}
		}
		return files;
	}

	function callDetail(call: CallRecord): string | undefined {
		if (call.status === "error") return call.error ?? call.detail;
		if (call.status === "running" || call.status === "pending") {
			if (call.preview) return call.preview;
			if (call.path) return shortPath(call.path, currentCwd);
			return undefined;
		}
		return call.detail;
	}

	function stepTimes(step: StepRecord): {
		startedAt?: number;
		endedAt?: number;
		active: boolean;
		errors: number;
	} {
		let startedAt: number | undefined;
		let endedAt: number | undefined;
		let active = false;
		let errors = 0;
		for (const call of step.calls) {
			if (call.status === "running" || call.status === "pending") active = true;
			if (call.status === "error") errors++;
			if (
				call.startedAt !== undefined &&
				(startedAt === undefined || call.startedAt < startedAt)
			) {
				startedAt = call.startedAt;
			}
			if (
				call.endedAt !== undefined &&
				(endedAt === undefined || call.endedAt > endedAt)
			)
				endedAt = call.endedAt;
		}
		if (active) endedAt = Date.now();
		return { startedAt, endedAt, active, errors };
	}

	function callRow(call: CallRecord, width: number, indexWidth?: number): Row {
		const rightInfo = callDuration(call);
		const right = rightInfo
			? [span(rightInfo.text, rightInfo.style)]
			: undefined;
		const left: Span[] = [];
		if (indexWidth !== undefined) {
			left.push(
				span(String(call.order).padStart(indexWidth, "0"), "muted"),
				span(" "),
			);
		} else {
			left.push(span("  "));
		}
		left.push(
			statusGlyph(call),
			span(" "),
			toolCell(call.toolName),
			span(" "),
			span(call.description),
		);
		return withRight(left, right, width);
	}

	function detailRow(call: CallRecord, width: number): Row | undefined {
		const detail = callDetail(call);
		if (!detail) return undefined;
		return fitSpans([span(DETAIL_INDENT), span(detail, "muted")], width);
	}

	function buildLeftPane(
		gap: GapRecord,
		width: number,
	): { heading: Row; body: Row[]; end?: Row } {
		const totalSteps = gap.steps.length;
		const shownSteps = Math.min(4, totalSteps);
		const heading = fitSpans(
			[
				span(
					`RECENT · LATEST ${plural(shownSteps, "STEP").toUpperCase()}`,
					"muted",
				),
			],
			width,
		);
		const body: Row[] = [];
		const steps = gap.steps.slice(Math.max(0, totalSteps - 4)).reverse();
		for (const step of steps) {
			const times = stepTimes(step);
			const glyph =
				times.active || step.calls.some((c) => c.status === "pending")
					? span("●", "warning")
					: times.errors > 0
						? span("✗", "error")
						: span("✓", "success");
			const header: Span[] = [
				glyph,
				span(" "),
				span(plural(step.calls.length, "call"), "strong"),
			];
			if (times.active) {
				const elapsed = formatElapsed(times.startedAt, undefined, true);
				if (elapsed) header.push(span(` · running ${elapsed}`, "warning"));
			} else {
				const duration = formatDuration(
					times.startedAt !== undefined && times.endedAt !== undefined
						? Math.max(0, times.endedAt - times.startedAt)
						: undefined,
				);
				if (duration) header.push(span(` · ${duration}`, "muted"));
			}
			body.push(fitSpans(header, width));
			const maxDetailCalls = 4;
			const shownCalls = step.calls.slice(0, maxDetailCalls);
			for (const call of shownCalls) {
				body.push(callRow(call, width));
				const detail = detailRow(call, width);
				if (detail) body.push(detail);
			}
			const hiddenCalls = step.calls.length - shownCalls.length;
			if (hiddenCalls > 0) {
				body.push(
					fitSpans(
						[
							span(DETAIL_INDENT),
							span(`+ ${plural(hiddenCalls, "more call")}`, "muted"),
						],
						width,
					),
				);
			}
		}
		let end: Row | undefined;
		const hiddenSteps = totalSteps - shownSteps;
		if (hiddenSteps > 0) {
			let hiddenCalls = 0;
			for (const step of gap.steps.slice(0, hiddenSteps))
				hiddenCalls += step.calls.length;
			end = fitSpans(
				[
					span("✓ ", "success"),
					span(
						`${plural(hiddenSteps, "earlier step")} · ${plural(hiddenCalls, "call")} in history`,
						"muted",
					),
				],
				width,
			);
		}
		return { heading, body, end };
	}

	const HISTORY_WINDOW = 15;

	function buildRightPane(gap: GapRecord, width: number): RightPane {
		const totalCalls = allCallCount(gap);
		const indexWidth = Math.max(2, String(totalCalls).length);
		const pages = historyExpanded
			? totalCalls
			: Math.min(totalCalls, HISTORY_WINDOW);
		const heading = withRight(
			[span(`THIS GAP · ${plural(totalCalls, "CALL").toUpperCase()}`, "muted")],
			[span("newest first", "muted")],
			width,
		);
		const body: Row[] = [];
		let shown = 0;
		for (let si = gap.steps.length - 1; si >= 0 && shown < pages; si--) {
			const step = gap.steps[si];
			if (!step) continue;
			if (body.length > 0) body.push(hairline(width));
			for (let ci = step.calls.length - 1; ci >= 0 && shown < pages; ci--) {
				const call = step.calls[ci];
				if (!call) continue;
				body.push(callRow(call, width, indexWidth));
				shown++;
			}
		}
		const overflow = totalCalls > shown;
		const scrollFrom = 0;
		const scrollTo = body.length;
		const fraction = totalCalls > 0 ? pages / totalCalls : 1;
		const thumbRows = overflow
			? Math.max(2, Math.round(body.length * fraction))
			: 0;
		const statusSpans: Span[] = [];
		if (overflow)
			statusSpans.push(
				span(`showing ${shown} of ${totalCalls} · Alt+Shift+T all`, "muted"),
			);
		else if (historyExpanded)
			statusSpans.push(
				span(`all ${totalCalls} calls · Alt+Shift+T window`, "muted"),
			);
		else
			statusSpans.push(
				span(`all ${totalCalls} call${totalCalls === 1 ? "" : "s"}`, "muted"),
			);
		return {
			heading,
			body,
			status: fitSpans(statusSpans, width),
			overflow,
			scrollFrom,
			scrollTo,
			thumbRows,
		};
	}

	function terminalColumns(): number {
		let columns: number | undefined;
		if (typeof process !== "undefined" && isRecord(process.stdout)) {
			columns = asNumber(process.stdout.columns);
		}
		if (columns && columns > 0) return columns;
		const env = Number(process.env.COLUMNS);
		if (Number.isFinite(env) && env > 0) return env;
		return 100;
	}

	function scrollCell(index: number, right: RightPane): Span {
		if (!right.overflow) return span(" ");
		if (index < right.scrollFrom || index >= right.scrollTo) return span(" ");
		const offset = index - right.scrollFrom;
		return offset < right.thumbRows ? span("█", "accent") : span("│", "muted");
	}

	function footerHint(): Span[] {
		const panes = snippetsExpanded
			? "Alt+T collapse snippets"
			: "Alt+T expand snippets";
		const history = historyExpanded
			? "Alt+Shift+T window"
			: "Alt+Shift+T all history";
		return [span(`${panes} · ${history} · Ctrl+O full cards`, "muted")];
	}

	function buildSnippetRows(gap: GapRecord, columns: number): Row[] {
		const usable = Math.max(40, columns - 4);
		if (columns < 100) return buildStacked(gap, usable);
		const leftW = Math.max(20, Math.floor((usable - 3) / 2));
		const rightW = Math.max(20, usable - leftW - 3);
		const rightMainW = Math.max(10, rightW - 1);
		const left = buildLeftPane(gap, leftW);
		const right = buildRightPane(gap, rightMainW);
		const out: Row[] = [];
		const fullWidth = leftW + 3 + rightW;
		out.push(hairline(fullWidth));
		const pair = (
			l: Row | undefined,
			r: Row | undefined,
			scrollIndex: number,
		): Row => {
			const leftPart = fitSpans(l ?? [], leftW);
			const rightPart = fitSpans(r ?? [], rightMainW);
			return [
				...leftPart,
				span(" │ ", "dim"),
				...rightPart,
				scrollCell(scrollIndex, right),
			];
		};
		out.push(pair(left.heading, right.heading, -1));
		const bodyLen = Math.max(left.body.length, right.body.length);
		for (let i = 0; i < bodyLen; i++) {
			out.push(pair(left.body[i], right.body[i], i));
		}
		out.push(pair(left.end, right.status, -1));
		out.push(hairline(fullWidth));
		out.push(fitSpans(footerHint(), fullWidth));
		return out;
	}

	function buildStacked(gap: GapRecord, width: number): Row[] {
		const left = buildLeftPane(gap, width);
		const rightW = width - 1;
		const right = buildRightPane(gap, rightW);
		const out: Row[] = [];
		out.push(hairline(width));
		out.push(left.heading);
		out.push(...left.body);
		if (left.end) out.push(left.end);
		out.push(hairline(width));
		out.push(right.heading);
		for (let i = 0; i < right.body.length; i++) {
			const row = right.body[i] ?? [];
			out.push([...fitSpans(row, rightW), scrollCell(i, right)]);
		}
		out.push(right.status);
		out.push(hairline(width));
		out.push(fitSpans(footerHint(), width));
		return out;
	}
}
