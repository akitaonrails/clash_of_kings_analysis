----------------------------
-- Author: Elex
-- Date: 2019-10-17 Thursday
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
local AllianceDuelGarrisonView_ui = class("AllianceDuelGarrisonView_ui")

--#ui propertys


--#function
function AllianceDuelGarrisonView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelGarrisonView_ui.new()
	CustomUtility:LoadUi("AllianceDuelGarrisonView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelGarrisonView_ui:initLang()
end

function AllianceDuelGarrisonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelGarrisonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelGarrisonView_ui:onClickGarrison(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGarrison", pSender, event)
end

return AllianceDuelGarrisonView_ui

