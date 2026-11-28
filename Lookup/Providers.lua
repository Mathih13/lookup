local _, ns = ...

local MAX_ENTRIES = 500
local SLOW_MS = 5
local MAX_FAILURES = 3

local providers = {}
local providersByEvent = {}
local eventWatcher

local function markStale(_, event)
	for _, p in ipairs(providersByEvent[event] or {}) do p.stale = true end
end

local function watch(p, event)
	if not C_EventUtils.IsEventValid(event) then
		ns.log("provider", p.id, "unknown event", event, "- rebuilds on every open")
		p.events = nil
		return
	end
	if not eventWatcher then
		eventWatcher = CreateFrame("Frame")
		eventWatcher:SetScript("OnEvent", markStale)
	end
	if not providersByEvent[event] then
		providersByEvent[event] = {}
		eventWatcher:RegisterEvent(event)
	end
	table.insert(providersByEvent[event], p)
end

---@param id string for log lines and counts
---@param rank number category order: lower ranks first among equal matches
---@param build fun(add: fun(entry: table))
---@param events string[]? keep the entries between opens until one of these fires; {} builds once. Nil rebuilds on every open
function ns.provide(id, rank, build, events)
	local p = { id = id, rank = rank, build = build, failures = 0, events = events, stale = true }
	providers[#providers + 1] = p
	for _, event in ipairs(events or {}) do
		if p.events then watch(p, event) end
	end
end

local function reuse(p, out)
	for _, e in ipairs(p.cached) do out[#out + 1] = e end
	return #p.cached
end

---@return table[] entries
---@return table<string, number> counts entries per provider id
---@return string[] built "<id> <ms>" for each provider that ran its build
function ns.collect()
	local out, counts, built = {}, {}, {}
	for _, p in ipairs(providers) do
		if p.failures < MAX_FAILURES and p.cached and not p.stale then
			counts[p.id] = reuse(p, out)
		elseif p.failures < MAX_FAILURES then
			local first = #out + 1
			local n, dropped, cut = 0, 0, false
			local function add(e)
				if type(e) ~= "table" or type(e.name) ~= "string" or issecretvalue(e.name) then return end
				local kind, err = ns.actionKind(e)
				if not kind then
					dropped = dropped + 1
					if dropped == 1 then ns.log("provider", p.id, "dropped", e.name, err) end
				elseif n >= MAX_ENTRIES then
					cut = true
				else
					n = n + 1
					e.rank = p.rank
					out[#out + 1] = e
				end
			end
			local start = debugprofilestop()
			local ok, err = pcall(p.build, add)
			local ms = debugprofilestop() - start
			built[#built + 1] = p.id .. " " .. math.floor(ms)
			if ms > SLOW_MS then ns.log("provider", p.id, "slow:", math.floor(ms), "ms") end
			if cut then ns.log("provider", p.id, "cut at", MAX_ENTRIES, "entries") end
			if not ok then ns.log("provider", p.id, "failed:", err) end
			if not ok or dropped > 0 then
				p.failures = p.failures + 1
				if p.failures >= MAX_FAILURES then ns.log("provider", p.id, "off for this session") end
				p.cached = nil
			elseif p.events then
				p.cached = { unpack(out, first) }
				p.stale = false
			end
			counts[p.id] = n
		end
	end
	return out, counts, built
end
