----------------------------
-- Author: Elex
-- Date: 2021-04-28 Wednesday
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
local FestivalActHitDesignerNode_ui = class("FestivalActHitDesignerNode_ui")

--#ui propertys


--#function
function FestivalActHitDesignerNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHitDesignerNode_ui.new()
	CustomUtility:LoadUi("FestivalActHitDesignerNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActHitDesignerNode_ui:initLang()
	LabelSmoker:setText(self.m_lbText1, "681506")
	LabelSmoker:setText(self.m_lbProTitle, "45005655")
	ButtonSmoker:setText(self.m_btnGo, "138113")
end

function FestivalActHitDesignerNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHitDesignerNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActHitDesignerNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActHitDesignerNode_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

return FestivalActHitDesignerNode_ui

