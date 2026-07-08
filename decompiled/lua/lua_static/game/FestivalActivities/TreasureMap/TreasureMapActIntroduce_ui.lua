----------------------------
-- Author: Elex
-- Date: 2020-05-29 Friday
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
local TreasureMapActIntroduce_ui = class("TreasureMapActIntroduce_ui")

--#ui propertys


--#function
function TreasureMapActIntroduce_ui:create(owner, viewType, paramTable)
	local ret = TreasureMapActIntroduce_ui.new()
	CustomUtility:LoadUi("TreasureMapActIntroduce.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureMapActIntroduce_ui:initLang()
	ButtonSmoker:setText(self.m_JoinBtn, "101274")
end

function TreasureMapActIntroduce_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureMapActIntroduce_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureMapActIntroduce_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TreasureMapActIntroduce_ui:onClickOKBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOKBtn", pSender, event)
end

return TreasureMapActIntroduce_ui

