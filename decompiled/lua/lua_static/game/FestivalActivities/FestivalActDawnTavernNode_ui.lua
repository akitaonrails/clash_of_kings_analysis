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
local FestivalActDawnTavernNode_ui = class("FestivalActDawnTavernNode_ui")

--#ui propertys


--#function
function FestivalActDawnTavernNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActDawnTavernNode_ui.new()
	CustomUtility:LoadUi("FestivalActDawnTavernNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActDawnTavernNode_ui:initLang()
	LabelSmoker:setText(self.m_lbName2, "671453")
	LabelSmoker:setText(self.m_lbName1, "671452")
	LabelSmoker:setText(self.m_lb1, "671454")
	LabelSmoker:setText(self.m_lb2, "671464")
	ButtonSmoker:setText(self.m_btnTalk, "671455")
end

function FestivalActDawnTavernNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActDawnTavernNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActDawnTavernNode_ui:onClickTalk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTalk", pSender, event)
end

function FestivalActDawnTavernNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

return FestivalActDawnTavernNode_ui

