----------------------------
-- Author: Elex
-- Date: 2020-12-30 Wednesday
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
local TenKingdomsLordRankNode_ui = class("TenKingdomsLordRankNode_ui")

--#ui propertys


--#function
function TenKingdomsLordRankNode_ui:create(owner, viewType, paramTable)
	local ret = TenKingdomsLordRankNode_ui.new()
	CustomUtility:LoadUi("TenKingdomsLordRankNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TenKingdomsLordRankNode_ui:initLang()
	ButtonSmoker:setText(self.m_btn2, "52095537")
	ButtonSmoker:setText(self.m_btn1, "52095536")
end

function TenKingdomsLordRankNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TenKingdomsLordRankNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TenKingdomsLordRankNode_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function TenKingdomsLordRankNode_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return TenKingdomsLordRankNode_ui

