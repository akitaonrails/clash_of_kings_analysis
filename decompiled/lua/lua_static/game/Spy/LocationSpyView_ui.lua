----------------------------
-- Author: Elex
-- Date: 2017-08-21 Monday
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
local LocationSpyView_ui = class("LocationSpyView_ui")

--#ui propertys


--#function
function LocationSpyView_ui:create(owner, viewType)
	local ret = LocationSpyView_ui.new()
	CustomUtility:LoadUi("LocationSpyView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LocationSpyView_ui:initLang()
end

function LocationSpyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LocationSpyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LocationSpyView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return LocationSpyView_ui

