-- The latest snapshots the server pushed, and a signal when one changes.

local State = {}

State.mode = "Boot"
State.modeData = {} :: any
State.self = {} :: any
State.night = nil :: any
State.run = nil :: any
State.taksir = nil :: any
State.hide = nil :: any -- { cam, type, model } while hidden
State.settings = { subtitles = true, ripple = true, sensitivity = 1, volume = 1, headbob = true }

local changed = Instance.new("BindableEvent")
State.Changed = changed.Event

function State.set(key: string, value: any)
	(State :: any)[key] = value
	changed:Fire(key, value)
end

function State.inNight(): boolean
	return State.mode == "Night"
end

function State.status(): string
	return State.self and State.self.status or "gudang"
end

return State
