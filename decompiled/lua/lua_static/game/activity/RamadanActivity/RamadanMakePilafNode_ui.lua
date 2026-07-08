----------------------------
-- Author: Elex
-- Date: 2019-04-18 Thursday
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
local RamadanMakePilafNode_ui = class("RamadanMakePilafNode_ui")

--#ui propertys


--#function
function RamadanMakePilafNode_ui:create(owner, viewType, paramTable)
	local ret = RamadanMakePilafNode_ui.new()
	CustomUtility:LoadUi("RamadanMakePilafNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanMakePilafNode_ui:initLang()
	LabelSmoker:setText(self.m_tipsLbl, "650057")
	LabelSmoker:setText(self.m_tipsLbl2, "650058")
end

function RamadanMakePilafNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMakePilafNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanMakePilafNode_ui:onBtnStoreClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnStoreClick", pSender, event)
end

function RamadanMakePilafNode_ui:onGetTool1BtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetTool1BtnClick", pSender, event)
end

function RamadanMakePilafNode_ui:onGetTool2BtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetTool2BtnClick", pSender, event)
end

function RamadanMakePilafNode_ui:onGetTool3BtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetTool3BtnClick", pSender, event)
end

function RamadanMakePilafNode_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function RamadanMakePilafNode_ui:onBtnRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRankClick", pSender, event)
end

return RamadanMakePilafNode_ui

