-- ffi setup
local ffi = require("ffi")
local C = ffi.C

RKN_DockAndStore = {}

local menu = {}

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

function RKN_DockAndStore.button(clear)
	local convertedComponent = ConvertStringTo64Bit(tostring(menu.componentSlot.component))
	for _, ship in ipairs(menu.selectedplayerships) do
		if IsDockingPossible(ship, convertedComponent, nil, nil, false) then
			RKN_DockAndStore.createOrder(ship, menu.componentSlot.component, clear, nil, false)
		end
	end

	menu.onCloseElement("close")
end

function RKN_DockAndStore.insertInteractionContent(section, entry)
    RKN_DockAndStore.insertInteractionContentSuper(section, entry)
    if entry.helpOverlayID == "interactmenu_dockat" then
        RKN_DockAndStore.insertInteractionContentSuper(section, {
            type = entry.actiontype,
            text = menu.orderIconText("DockAndWait") .. ReadText(181114416, 1),
            helpOverlayID = "interactmenu_dockat",
            helpOverlayText = " ",
            helpOverlayHighlightOnly = true,
            script = function () return RKN_DockAndStore.button(false) end,
            active = entry.active,
            mouseOverText = ReadText(181114416, 2),
            orderid = "DockAndWait",
            prioritysupported = true
        })
    end
end

function RKN_DockAndStore.init()
	DebugError("Dock and Store UI Init")

	menu = Helper.getMenu("InteractMenu")
	--menu.registerCallback("prepareActions_prepare_custom_action", RKN_DockAndStore.addAction, "rkn_dockandstore")
    RKN_DockAndStore.insertInteractionContentSuper = menu.insertInteractionContent
    menu.insertInteractionContent = RKN_DockAndStore.insertInteractionContent
end

RKN_DockAndStore.init()