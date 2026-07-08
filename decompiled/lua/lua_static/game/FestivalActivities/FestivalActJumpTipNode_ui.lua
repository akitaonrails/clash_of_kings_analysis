----------------------------
-- Author: Elex
-- Date: 2021-01-20 Wednesday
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
local FestivalActJumpTipNode_ui = class("FestivalActJumpTipNode_ui")

--#ui propertys


--#function
function FestivalActJumpTipNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActJumpTipNode_ui.new()
	CustomUtility:LoadUi("FestivalActJumpTipNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActJumpTipNode_ui:initLang()
	ButtonSmoker:setText(self.m_btn2, "138113")
	ButtonSmoker:setText(self.m_btn2, "138113")
end

function FestivalActJumpTipNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActJumpTipNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActJumpTipNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function FestivalActJumpTipNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActJumpTipNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

return FestivalActJumpTipNode_ui

