----------------------------
-- Author: Elex
-- Date: 2020-06-04 Thursday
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
local FailNode_ui = class("FailNode_ui")

--#ui propertys


--#function
function FailNode_ui:create(owner, viewType, paramTable)
	local ret = FailNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftFailNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FailNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF66, "45000278")
	LabelSmoker:setText(self.m_rankText, "45000278")
	LabelSmoker:setText(self.m_pLabelTTF69, "45000340")
	ButtonSmoker:setText(self.m_guessBtn, "45000251")
end

function FailNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FailNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FailNode_ui:onClickGuess(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGuess", pSender, event)
end

return FailNode_ui

