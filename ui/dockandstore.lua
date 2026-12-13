-- ffi setup
local ffi = require("ffi")
local C = ffi.C

RKN_DockAndStore = {}

local menu = {}

-- Mostly copy of menu_interactmenu.lua menu.orderDock
function RKN_DockAndStore.createOrder(component, target, clear)
    if (not C.IsOrderSelectableFor("DockAndWait", component)) or (not GetComponentData(component, "assignedpilot")) then
		return
	end

	if clear or menu.clearOtherOrders then
		C.RemoveAllOrders2(component, false, menu.clearOtherOrders and menu.priorityOrderMode)
	end

	local params = {
		destination = ConvertStringToLuaID(tostring(target)),
        store = true
	}
	CreateOrder(component, "DockAndWait", params, false, false, menu.priorityOrderMode)
end

-- Mostly copy of menu_interactmenu.lua menu.buttonDock
function RKN_DockAndStore.button(clear)
	local convertedComponent = ConvertStringTo64Bit(tostring(menu.componentSlot.component))
	for _, ship in ipairs(menu.selectedplayerships) do
        local canStore = C.IsComponentClass(ship, "ship_xs") or C.IsComponentClass(ship, "ship_s") or C.IsComponentClass(ship, "ship_m")
		if IsDockingPossible(ship, convertedComponent, nil, nil, false) then
            if canStore then
                DebugError("Docking and storing")
			    RKN_DockAndStore.createOrder(ship, menu.componentSlot.component, clear)
            else
                DebugError("Docking normally")
                menu.orderDock(ship, menu.componentSlot.component, clear, nil, false)
            end
		end
	end

	menu.onCloseElement("close")
end

function RKN_DockAndStore.insertInteractionContent(section, entry)
    RKN_DockAndStore.insertInteractionContentSuper(section, entry)
    if entry.helpOverlayID == "interactmenu_dockat" then
        local active = false
        local container = menu.componentSlot.component
        local mouseOverText = "No available internal space"
        for _, ship in ipairs(menu.selectedplayerships) do
            local canStore = C.IsComponentClass(ship, "ship_xs") or C.IsComponentClass(ship, "ship_s") or C.IsComponentClass(ship, "ship_m")
            -- I would love to use C.CanPutShipIntoStorage(container, ship), but it always returns false if ship is not docked
            if C.HasContainerFreeInternalShipStorage(container, ship) and canStore then
                active = true
                mouseOverText = ReadText(1001, 11107)
                break
            end
        end
        RKN_DockAndStore.insertInteractionContentSuper(section, {
            type = entry.actiontype,
            text = menu.orderIconText("DockAndWait") .. ReadText(181114416, 1),
            helpOverlayID = "interactmenu_dockat",
            helpOverlayText = " ",
            helpOverlayHighlightOnly = true,
            script = function () return RKN_DockAndStore.button(false) end,
            active = entry.active and active,
            mouseOverText = mouseOverText,
            orderid = "DockAndWait",
            prioritysupported = true
        })
    end
end

function RKN_DockAndStore.init()
	DebugError("Dock and Store UI Init")

	menu = Helper.getMenu("InteractMenu")
    RKN_DockAndStore.insertInteractionContentSuper = menu.insertInteractionContent
    menu.insertInteractionContent = RKN_DockAndStore.insertInteractionContent
end

RKN_DockAndStore.init()