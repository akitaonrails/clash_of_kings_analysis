----------------------------
-- Author: Elex
-- Date: 2020-08-04 Tuesday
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
local LocalSelectNode_ui = class("LocalSelectNode_ui")

--#ui propertys


--#function
function LocalSelectNode_ui:create(owner, viewType, paramTable)
	local ret = LocalSelectNode_ui.new()
	CustomUtility:LoadUi("WorldCraftLocalSelectNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LocalSelectNode_ui:initLang()
	LabelSmoker:setText(self.m_titleText, "45000256")
	ButtonSmoker:setText(self.m_okBtn, "4249951")
end

function LocalSelectNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LocalSelectNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LocalSelectNode_ui:onClickZone1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickZone1", pSender, event)
end

function LocalSelectNode_ui:onClickZone2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickZone2", pSender, event)
end

function LocalSelectNode_ui:onClickZone3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickZone3", pSender, event)
end

function LocalSelectNode_ui:onClickZone4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickZone4", pSender, event)
end

function LocalSelectNode_ui:onClickOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOk", pSender, event)
end

function LocalSelectNode_ui:onClickRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwd", pSender, event)
end

return LocalSelectNode_ui

