----------------------------
-- Author: Elex
-- Date: 2020-12-18 Friday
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
local FreyrShipGetCrownView_ui = class("FreyrShipGetCrownView_ui")

--#ui propertys


--#function
function FreyrShipGetCrownView_ui:create(owner, viewType, paramTable)
	local ret = FreyrShipGetCrownView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("FreyrShipGetCrownView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FreyrShipGetCrownView_ui:initLang()
	LabelSmoker:setText(self.m_descLabel, "683031")
	LabelSmoker:setText(self.m_btnLabel, "681592")
	LabelSmoker:setText(self.m_titleLabel, "670531")
end

function FreyrShipGetCrownView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FreyrShipGetCrownView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FreyrShipGetCrownView_ui:onClickGotoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoBtn", pSender, event)
end

return FreyrShipGetCrownView_ui

