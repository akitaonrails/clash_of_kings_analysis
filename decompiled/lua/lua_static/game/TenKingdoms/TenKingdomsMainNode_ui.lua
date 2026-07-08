----------------------------
-- Author: Elex
-- Date: 2021-01-15 Friday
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
local TenKingdomsMainNode_ui = class("TenKingdomsMainNode_ui")

--#ui propertys


--#function
function TenKingdomsMainNode_ui:create(owner, viewType, paramTable)
	local ret = TenKingdomsMainNode_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TenKingdomsMainNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TenKingdomsMainNode_ui:initLang()
	LabelSmoker:setText(self.m_text5, "52095514")
	LabelSmoker:setText(self.m_text6, "52095513")
	ButtonSmoker:setText(self.m_flowerBtn, "52095515")
end

function TenKingdomsMainNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TenKingdomsMainNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TenKingdomsMainNode_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function TenKingdomsMainNode_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function TenKingdomsMainNode_ui:onClickNo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNo", pSender, event)
end

function TenKingdomsMainNode_ui:onClickNo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNo", pSender, event)
end

function TenKingdomsMainNode_ui:onClickNo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNo", pSender, event)
end

function TenKingdomsMainNode_ui:onClickSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSend", pSender, event)
end

function TenKingdomsMainNode_ui:onClickBook(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBook", pSender, event)
end

return TenKingdomsMainNode_ui

