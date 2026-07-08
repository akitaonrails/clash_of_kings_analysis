----------------------------
-- Author: Elex
-- Date: 2024-01-24 Wednesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local FactionWeatureView_ui = class("FactionWeatureView_ui")

--#ui propertys


--#function
function FactionWeatureView_ui:create(owner, viewType, paramTable)
	local ret = FactionWeatureView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionWeatureView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionWeatureView_ui:initLang()
end

function FactionWeatureView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionWeatureView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionWeatureView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

return FactionWeatureView_ui

