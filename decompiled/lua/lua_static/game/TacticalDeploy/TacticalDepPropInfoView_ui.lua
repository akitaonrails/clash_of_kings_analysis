----------------------------
-- Author: Elex
-- Date: 2019-03-19 Tuesday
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
local TacticalDepPropInfoView_ui = class("TacticalDepPropInfoView_ui")

--#ui propertys


--#function
function TacticalDepPropInfoView_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepPropInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TacticalDepPropInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TacticalDepPropInfoView_ui:initLang()
end

function TacticalDepPropInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepPropInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepPropInfoView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return TacticalDepPropInfoView_ui

